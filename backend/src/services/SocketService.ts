import { Server as SocketIOServer, Socket } from 'socket.io';
import { Server as HttpServer } from 'http';
import jwt from 'jsonwebtoken';
import logger from '../config/logger';
import { query } from '../config/database';
import { AuthPayload } from '../types';
import { v4 as uuidv4 } from 'uuid';

interface SocketUser {
  id: string;
  socketId: string;
  isOnline: boolean;
  typingIn: Set<string>; // conversation IDs user is typing in
}

export class SocketService {
  private io: SocketIOServer;
  private connectedUsers: Map<string, SocketUser> = new Map();

  constructor(httpServer: HttpServer) {
    this.io = new SocketIOServer(httpServer, {
      cors: {
        origin: process.env.CORS_ORIGIN || 'http://localhost:3000',
        credentials: true,
      },
      transports: ['websocket', 'polling'],
    });

    this.setupMiddleware();
    this.setupEventHandlers();
  }

  /**
   * Setup Socket.io middleware for authentication
   */
  private setupMiddleware() {
    this.io.use((socket, next) => {
      try {
        const token = socket.handshake.auth.token;

        if (!token) {
          return next(new Error('No token provided'));
        }

        const decoded = jwt.verify(
          token,
          process.env.JWT_SECRET || 'secret'
        ) as AuthPayload;

        socket.data.user = decoded;
        next();
      } catch (error) {
        logger.error('Socket authentication error:', error);
        next(new Error('Authentication failed'));
      }
    });
  }

  /**
   * Setup Socket.io event handlers
   */
  private setupEventHandlers() {
    this.io.on('connection', (socket: Socket) => {
      const userId = socket.data.user?.id;

      if (!userId) {
        socket.disconnect();
        return;
      }

      logger.info(`User ${userId} connected with socket ${socket.id}`);

      // Register user
      this.connectedUsers.set(userId, {
        id: userId,
        socketId: socket.id,
        isOnline: true,
        typingIn: new Set(),
      });

      // Broadcast user is online
      this.broadcastUserStatus(userId, true);

      /**
       * User joins a conversation room
       */
      socket.on('join_conversation', (conversationId: string) => {
        socket.join(`conversation:${conversationId}`);
        logger.info(`User ${userId} joined conversation ${conversationId}`);

        // Notify others in conversation
        this.io.to(`conversation:${conversationId}`).emit('user_joined', {
          userId,
          conversationId,
          timestamp: new Date(),
        });
      });

      /**
       * User leaves a conversation room
       */
      socket.on('leave_conversation', (conversationId: string) => {
        socket.leave(`conversation:${conversationId}`);
        logger.info(`User ${userId} left conversation ${conversationId}`);

        // Notify others in conversation
        this.io.to(`conversation:${conversationId}`).emit('user_left', {
          userId,
          conversationId,
          timestamp: new Date(),
        });
      });

      /**
       * User is typing in a conversation
       */
      socket.on('typing', (conversationId: string) => {
        const user = this.connectedUsers.get(userId);
        if (user) {
          user.typingIn.add(conversationId);
        }

        this.io.to(`conversation:${conversationId}`).emit('user_typing', {
          userId,
          conversationId,
          timestamp: new Date(),
        });
      });

      /**
       * User stopped typing
       */
      socket.on('stop_typing', (conversationId: string) => {
        const user = this.connectedUsers.get(userId);
        if (user) {
          user.typingIn.delete(conversationId);
        }

        this.io.to(`conversation:${conversationId}`).emit('user_stop_typing', {
          userId,
          conversationId,
          timestamp: new Date(),
        });
      });

      /**
       * New message sent
       */
      socket.on('send_message', async (data: any) => {
        try {
          const { conversationId, content } = data;

          // Save message to database (should already be done by API)
          const messageId = uuidv4();
          const now = new Date();

          // Broadcast message to conversation
          this.io.to(`conversation:${conversationId}`).emit('new_message', {
            id: messageId,
            conversationId,
            sender_id: userId,
            content,
            created_at: now,
            is_read: false,
          });

          logger.info(`Message sent in conversation ${conversationId}`);
        } catch (error) {
          logger.error('Error handling send_message:', error);
          socket.emit('error', { message: 'Failed to send message' });
        }
      });

      /**
       * Message read status update
       */
      socket.on('message_read', async (data: any) => {
        try {
          const { messageId, conversationId } = data;

          // Broadcast read status to conversation
          this.io.to(`conversation:${conversationId}`).emit('message_read', {
            messageId,
            readBy: userId,
            timestamp: new Date(),
          });
        } catch (error) {
          logger.error('Error handling message_read:', error);
        }
      });

      /**
       * Conversation marked as read
       */
      socket.on('conversation_read', async (data: any) => {
        try {
          const { conversationId } = data;

          // Broadcast read status
          this.io.to(`conversation:${conversationId}`).emit('conversation_read', {
            conversationId,
            readBy: userId,
            timestamp: new Date(),
          });
        } catch (error) {
          logger.error('Error handling conversation_read:', error);
        }
      });

      /**
       * Swap status update notification
       */
      socket.on('swap_status_update', (data: any) => {
        const { swapId, status, otherUserId } = data;

        // Notify the other user
        const otherUser = this.connectedUsers.get(otherUserId);
        if (otherUser) {
          this.io.to(otherUser.socketId).emit('swap_notification', {
            swapId,
            status,
            timestamp: new Date(),
          });
        }
      });

      /**
       * User disconnects
       */
      socket.on('disconnect', () => {
        this.connectedUsers.delete(userId);
        logger.info(`User ${userId} disconnected`);

        // Broadcast user is offline
        this.broadcastUserStatus(userId, false);
      });
    });
  }

  /**
   * Get Socket.io instance
   */
  getIO(): SocketIOServer {
    return this.io;
  }

  /**
   * Check if user is online
   */
  isUserOnline(userId: string): boolean {
    return this.connectedUsers.has(userId);
  }

  /**
   * Get all online users
   */
  getOnlineUsers(): string[] {
    return Array.from(this.connectedUsers.keys());
  }

  /**
   * Broadcast user status (online/offline)
   */
  private broadcastUserStatus(userId: string, isOnline: boolean) {
    this.io.emit('user_status_changed', {
      userId,
      isOnline,
      timestamp: new Date(),
    });
  }

  /**
   * Send notification to user
   */
  async notifyUser(userId: string, notification: any) {
    const user = this.connectedUsers.get(userId);
    if (user) {
      this.io.to(user.socketId).emit('notification', notification);
    }
  }

  /**
   * Broadcast notification to multiple users
   */
  async notifyUsers(userIds: string[], notification: any) {
    userIds.forEach((userId) => {
      this.notifyUser(userId, notification);
    });
  }

  /**
   * Send message to specific conversation
   */
  broadcastToConversation(conversationId: string, event: string, data: any) {
    this.io.to(`conversation:${conversationId}`).emit(event, data);
  }

  /**
   * Get users in conversation
   */
  getUsersInConversation(conversationId: string): string[] {
    const room = this.io.sockets.adapter.rooms.get(`conversation:${conversationId}`);
    if (!room) return [];

    const usersInRoom: string[] = [];
    room.forEach((socketId) => {
      this.connectedUsers.forEach((user) => {
        if (user.socketId === socketId) {
          usersInRoom.push(user.id);
        }
      });
    });

    return usersInRoom;
  }
}

export default SocketService;

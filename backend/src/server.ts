import dotenv from 'dotenv';
import http from 'http';
import app from './app';
import SocketService from './services/SocketService';
import logger from './config/logger';
import pool from './config/database';

// Load environment variables
dotenv.config();

const PORT = process.env.PORT || 3000;
const NODE_ENV = process.env.NODE_ENV || 'development';

// Create HTTP server and attach Socket.io
const httpServer = http.createServer(app);
const socketService = new SocketService(httpServer);

// Start server
const server = httpServer.listen(PORT, () => {
  logger.info(`
╔═══════════════════════════════════════════╗
║          تهاترکو - TahatrKo              ║
║     Skill Bartering Platform Server      ║
╚═══════════════════════════════════════════╝

Environment: ${NODE_ENV}
Server: http://localhost:${PORT}
API Base: http://localhost:${PORT}/api/v1

Health Check: http://localhost:${PORT}/health
  `);
});

// Graceful shutdown
process.on('SIGTERM', () => {
  logger.info('SIGTERM received, shutting down gracefully...');
  server.close(() => {
    logger.info('Server closed');
    pool.end();
    process.exit(0);
  });
});

process.on('SIGINT', () => {
  logger.info('SIGINT received, shutting down gracefully...');
  server.close(() => {
    logger.info('Server closed');
    pool.end();
    process.exit(0);
  });
});

// Handle uncaught exceptions
process.on('uncaughtException', (error) => {
  logger.error('Uncaught Exception:', error);
  process.exit(1);
});

// Handle unhandled promise rejections
process.on('unhandledRejection', (reason, promise) => {
  logger.error('Unhandled Rejection at:', promise, 'reason:', reason);
  process.exit(1);
});

export default server;

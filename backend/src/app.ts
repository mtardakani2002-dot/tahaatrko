import express, { Express, Request, Response, NextFunction } from 'express';
import cors from 'cors';
// import helmet from 'helmet'; // Temporarily disabled
// import morgan from 'morgan'; // Temporarily disabled
import logger from './config/logger';
import { errorHandler } from './middleware/errorHandler';

// Routes
import authRoutes from './routes/auth';
import userRoutes from './routes/users';
import swapRoutes from './routes/swaps';
import ratingRoutes from './routes/ratings';
import skillRoutes from './routes/skills';
import conversationRoutes from './routes/conversations';
import disputeRoutes from './routes/disputes';
import badgeRoutes from './routes/badges';
import notificationRoutes from './routes/notifications';

const app: Express = express();

// Security middleware
// app.use(helmet()); // Temporarily disabled

// CORS configuration
app.use(cors({
  origin: process.env.CORS_ORIGIN || 'http://localhost:3000',
  credentials: true,
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'PATCH'],
  allowedHeaders: ['Content-Type', 'Authorization'],
}));

// Body parser middleware
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ limit: '10mb', extended: true }));

// Morgan HTTP logger - temporarily disabled
// app.use(morgan('combined', {
//   stream: {
//     write: (message: string) => logger.info(message.trim()),
//   },
// }));

// Health check endpoint
app.get('/health', (req: Request, res: Response) => {
  res.status(200).json({
    success: true,
    message: 'Server is running',
    timestamp: new Date(),
  });
});

// API v1 routes
app.use('/api/v1/auth', authRoutes);
app.use('/api/v1/users', userRoutes);
app.use('/api/v1/swaps', swapRoutes);
app.use('/api/v1/ratings', ratingRoutes);
app.use('/api/v1/skills', skillRoutes);
app.use('/api/v1/conversations', conversationRoutes);
app.use('/api/v1/disputes', disputeRoutes);
app.use('/api/v1/badges', badgeRoutes);
app.use('/api/v1/notifications', notificationRoutes);

// 404 handler
app.use((req: Request, res: Response) => {
  res.status(404).json({
    success: false,
    error: 'Route not found',
    path: req.path,
    timestamp: new Date(),
  });
});

// Error handling middleware (must be last)
app.use(errorHandler);

export default app;

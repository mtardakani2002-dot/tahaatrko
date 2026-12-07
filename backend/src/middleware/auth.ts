import { Request, Response, NextFunction } from 'express';
import jwt from 'jsonwebtoken';
import logger from '../config/logger';
import { AuthPayload } from '../types';

declare global {
  namespace Express {
    interface Request {
      user?: AuthPayload;
    }
  }
}

export const authenticate = (req: Request, res: Response, next: NextFunction) => {
  try {
    const token = req.headers.authorization?.split(' ')[1];

    if (!token) {
      return res.status(401).json({
        success: false,
        error: 'Token not provided',
        timestamp: new Date(),
      });
    }

    const decoded = jwt.verify(token, process.env.JWT_SECRET || 'secret') as AuthPayload;
    req.user = decoded;
    next();
  } catch (error) {
    logger.error('Authentication error:', error);
    res.status(401).json({
      success: false,
      error: 'Invalid token',
      timestamp: new Date(),
    });
  }
};

export const optionalAuth = (req: Request, res: Response, next: NextFunction) => {
  try {
    const token = req.headers.authorization?.split(' ')[1];

    if (token) {
      const decoded = jwt.verify(token, process.env.JWT_SECRET || 'secret') as AuthPayload;
      req.user = decoded;
    }
    next();
  } catch (error) {
    // Optional auth, so we don't fail here
    next();
  }
};

export const checkMinAge = (minAge: number) => {
  return (req: Request, res: Response, next: NextFunction) => {
    try {
      if (!req.user) {
        return res.status(401).json({
          success: false,
          error: 'Unauthorized',
          timestamp: new Date(),
        });
      }

      // This is simplified - in real implementation, fetch user and calculate age
      const ageGroupToAge: Record<string, number> = {
        child: 9,
        teen: 15,
        adult: 25,
        elderly: 70,
      };

      const userAge = ageGroupToAge[req.user.age_group] || 0;

      if (userAge < minAge) {
        return res.status(403).json({
          success: false,
          error: `Minimum age requirement is ${minAge}`,
          timestamp: new Date(),
        });
      }

      next();
    } catch (error) {
      logger.error('Age check error:', error);
      res.status(500).json({
        success: false,
        error: 'Age verification failed',
        timestamp: new Date(),
      });
    }
  };
};

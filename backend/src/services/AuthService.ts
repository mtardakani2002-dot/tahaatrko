import { query } from '../config/database';
import bcrypt from 'bcrypt';
import jwt from 'jsonwebtoken';
import { v4 as uuidv4 } from 'uuid';
import logger from '../config/logger';
import { AppError } from '../middleware/errorHandler';

// In-memory OTP storage (in production, use Redis)
const otpStore: Map<string, { code: string; expiresAt: number }> = new Map();

export class AuthService {
  /**
   * Generate and send OTP
   */
  async generateOTP(mobileNumber: string): Promise<string> {
    const code = Math.floor(100000 + Math.random() * 900000).toString();
    const expiresAt = Date.now() + (parseInt(process.env.OTP_EXPIRY_MINUTES || '5') * 60 * 1000);

    otpStore.set(mobileNumber, { code, expiresAt });

    // In production, send via SMS gateway
    logger.info(`OTP for ${mobileNumber}: ${code}`);

    return code; // For testing only
  }

  /**
   * Verify OTP
   */
  async verifyOTP(mobileNumber: string, code: string): Promise<boolean> {
    const storedOTP = otpStore.get(mobileNumber);

    if (!storedOTP) {
      throw new AppError(400, 'OTP not found or expired');
    }

    if (Date.now() > storedOTP.expiresAt) {
      otpStore.delete(mobileNumber);
      throw new AppError(400, 'OTP expired');
    }

    if (storedOTP.code !== code) {
      throw new AppError(400, 'Invalid OTP');
    }

    otpStore.delete(mobileNumber);
    return true;
  }

  /**
   * Register or update user
   */
  async registerUser(mobileNumber: string, nationalId: string, firstName: string, lastName: string, birthDate: Date) {
    try {
      // Check if user exists
      const result = await query(
        'SELECT id FROM users WHERE mobile_number = $1',
        [mobileNumber]
      );

      if (result.rows.length > 0) {
        throw new AppError(400, 'User already registered');
      }

      // Validate national ID format (Iranian ID)
      if (!/^\d{10}$/.test(nationalId)) {
        throw new AppError(400, 'Invalid national ID format');
      }

      // Calculate age group
      const age = new Date().getFullYear() - new Date(birthDate).getFullYear();
      let ageGroup = 'adult';
      if (age < 13) {
        ageGroup = 'child';
      } else if (age < 18) {
        ageGroup = 'teen';
      } else if (age > 65) {
        ageGroup = 'elderly';
      }

      const userId = uuidv4();
      const initialBalance = 0; // New users start at 0

      await query(
        `INSERT INTO users (
          id, mobile_number, national_id, first_name, last_name, 
          birth_date, age_group, is_verified, password_hash, coin_balance
        ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10)`,
        [
          userId,
          mobileNumber,
          nationalId,
          firstName,
          lastName,
          birthDate,
          ageGroup,
          true, // Set as verified after OTP
          'temp', // Will be set during first login if needed
          initialBalance,
        ]
      );

      logger.info(`New user registered: ${userId}`);

      return {
        id: userId,
        mobileNumber,
        firstName,
        lastName,
        ageGroup,
      };
    } catch (error) {
      if (error instanceof AppError) throw error;
      logger.error('Registration error:', error);
      throw new AppError(500, 'Registration failed');
    }
  }

  /**
   * Login user and generate JWT
   */
  async login(mobileNumber: string): Promise<{ token: string; user: any }> {
    try {
      const result = await query(
        'SELECT id, mobile_number, first_name, last_name, age_group, neighborhood_id, is_active FROM users WHERE mobile_number = $1 AND deleted_at IS NULL',
        [mobileNumber]
      );

      if (result.rows.length === 0) {
        throw new AppError(404, 'User not found');
      }

      const user = result.rows[0];

      if (!user.is_active) {
        throw new AppError(403, 'User account is inactive');
      }

      // Update last login
      await query(
        'UPDATE users SET last_login = NOW() WHERE id = $1',
        [user.id]
      );

      const payload = {
        id: user.id,
        mobile_number: user.mobile_number,
        age_group: user.age_group,
        neighborhood_id: user.neighborhood_id,
      };

      const token = jwt.sign(payload, process.env.JWT_SECRET || 'secret', {
        expiresIn: process.env.JWT_EXPIRY || '7d',
      });

      return {
        token,
        user: {
          id: user.id,
          mobileNumber: user.mobile_number,
          firstName: user.first_name,
          lastName: user.last_name,
          ageGroup: user.age_group,
        },
      };
    } catch (error) {
      if (error instanceof AppError) throw error;
      logger.error('Login error:', error);
      throw new AppError(500, 'Login failed');
    }
  }

  /**
   * Verify national ID document (placeholder)
   */
  async verifyNationalID(userId: string, documentUrl: string): Promise<boolean> {
    try {
      // In production, use OCR service to verify ID
      await query(
        'UPDATE users SET id_verified = true, id_verification_date = NOW(), id_document_url = $1 WHERE id = $2',
        [documentUrl, userId]
      );

      logger.info(`ID verified for user: ${userId}`);
      return true;
    } catch (error) {
      logger.error('ID verification error:', error);
      throw new AppError(500, 'ID verification failed');
    }
  }

  /**
   * Complete user profile after authentication
   */
  async completeProfile(
    userId: string,
    firstName: string,
    lastName: string,
    bio: string,
    gender: string,
    ageGroup: string,
    avatarUrl?: string
  ): Promise<boolean> {
    try {
      await query(
        `UPDATE users SET 
          first_name = $1, 
          last_name = $2, 
          bio = $3, 
          gender = $4, 
          age_group = $5, 
          avatar_url = $6,
          updated_at = NOW()
        WHERE id = $7`,
        [firstName, lastName, bio, gender, ageGroup, avatarUrl || null, userId]
      );

      logger.info(`Profile completed for user: ${userId}`);
      return true;
    } catch (error) {
      logger.error('Profile completion error:', error);
      throw new AppError(500, 'Profile completion failed');
    }
  }
}

export default new AuthService();

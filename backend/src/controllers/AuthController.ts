import { Request, Response } from 'express';
import { validationResult } from 'express-validator';
import AuthService from '../services/AuthService';
import { asyncHandler, AppError } from '../middleware/errorHandler';
import { ApiResponse } from '../types';

export class AuthController {
  /**
   * Step 1: Request OTP
   */
  requestOTP = asyncHandler(async (req: Request, res: Response) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ success: false, error: errors.array() });
    }

    const { mobileNumber } = req.body;

    // Validate Iranian mobile number format
    if (!/^(\+98|0098|0)?9\d{9}$/.test(mobileNumber.replace(/\s/g, ''))) {
      throw new AppError(400, 'Invalid mobile number format');
    }

    const code = await AuthService.generateOTP(mobileNumber);

    res.status(200).json({
      success: true,
      message: 'OTP sent successfully',
      data: { otp: code }, // For testing only, remove in production
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Step 2: Verify OTP and register/login
   */
  verifyOTP = asyncHandler(async (req: Request, res: Response) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ success: false, error: errors.array() });
    }

    const { mobileNumber, otp, firstName, lastName, nationalId, birthDate } = req.body;

    // Verify OTP
    await AuthService.verifyOTP(mobileNumber, otp);

    let user;
    try {
      // Try to register new user
      user = await AuthService.registerUser(mobileNumber, nationalId, firstName, lastName, new Date(birthDate));
    } catch (error) {
      if (error instanceof AppError && error.statusCode === 400) {
        // User exists, continue with login
      } else {
        throw error;
      }
    }

    // Login
    const { token, user: loginUser } = await AuthService.login(mobileNumber);

    res.status(200).json({
      success: true,
      message: 'Login successful',
      data: {
        token,
        user: loginUser,
      },
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Verify National ID
   */
  verifyNationalID = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const { documentUrl } = req.body;

    if (!documentUrl) {
      throw new AppError(400, 'Document URL required');
    }

    await AuthService.verifyNationalID(req.user.id, documentUrl);

    res.status(200).json({
      success: true,
      message: 'National ID verified',
      timestamp: new Date(),
    } as ApiResponse<null>);
  });

  /**
   * Resend OTP
   */
  resendOTP = asyncHandler(async (req: Request, res: Response) => {
    const { mobileNumber } = req.body;

    if (!mobileNumber) {
      throw new AppError(400, 'Mobile number required');
    }

    const code = await AuthService.generateOTP(mobileNumber);

    res.status(200).json({
      success: true,
      message: 'OTP resent successfully',
      data: { otp: code }, // For testing only
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Complete user profile
   */
  completeProfile = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ success: false, error: errors.array() });
    }

    const { firstName, lastName, bio, gender, ageGroup, avatarUrl } = req.body;

    await AuthService.completeProfile(
      req.user.id,
      firstName,
      lastName,
      bio,
      gender,
      ageGroup,
      avatarUrl
    );

    res.status(200).json({
      success: true,
      message: 'Profile completed successfully',
      timestamp: new Date(),
    } as ApiResponse<null>);
  });
}

export default new AuthController();

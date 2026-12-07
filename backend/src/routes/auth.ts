import { Router } from 'express';
import { body } from 'express-validator';
import AuthController from '../controllers/AuthController';
import { authenticate } from '../middleware/auth';

const router = Router();

/**
 * POST /auth/request-otp
 * Request OTP for login/registration
 */
router.post(
  '/request-otp',
  [body('mobileNumber').notEmpty().trim()],
  AuthController.requestOTP
);

/**
 * POST /auth/verify-otp
 * Verify OTP and login/register user
 */
router.post(
  '/verify-otp',
  [
    body('mobileNumber').notEmpty().trim(),
    body('otp').isLength({ min: 6, max: 6 }),
    body('firstName').notEmpty().trim().optional(),
    body('lastName').notEmpty().trim().optional(),
    body('nationalId').isLength({ min: 10, max: 10 }).optional(),
    body('birthDate').isISO8601().optional(),
  ],
  AuthController.verifyOTP
);

/**
 * POST /auth/resend-otp
 * Resend OTP
 */
router.post(
  '/resend-otp',
  [body('mobileNumber').notEmpty().trim()],
  AuthController.resendOTP
);

/**
 * POST /auth/verify-national-id
 * Verify national ID document
 */
router.post(
  '/verify-national-id',
  [
    authenticate,
    body('documentUrl').isURL(),
  ],
  AuthController.verifyNationalID
);

/**
 * POST /auth/complete-profile
 * Complete user profile after authentication
 */
router.post(
  '/complete-profile',
  [
    authenticate,
    body('firstName').notEmpty().trim(),
    body('lastName').notEmpty().trim(),
    body('bio').notEmpty().trim(),
    body('gender').notEmpty().trim(),
    body('ageGroup').notEmpty().trim(),
    body('avatarUrl').isURL().optional(),
  ],
  AuthController.completeProfile
);

export default router;

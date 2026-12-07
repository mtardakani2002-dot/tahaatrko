import { body, param, query, validationResult } from 'express-validator';
import { Request, Response, NextFunction } from 'express';

/**
 * Validation result handler middleware
 */
export const handleValidationErrors = (req: Request, res: Response, next: NextFunction) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    return res.status(400).json({
      success: false,
      message: 'Validation error',
      errors: errors.array().map(err => ({
        field: err.param,
        message: err.msg,
      })),
    });
  }
  next();
};

/**
 * AUTH VALIDATIONS
 */
export const validateRequestOTP = [
  body('mobile_number')
    .notEmpty().withMessage('Mobile number is required')
    .matches(/^(\+98|0098|0)?9\d{9}$/).withMessage('Invalid Iranian mobile number'),
  handleValidationErrors,
];

export const validateVerifyOTP = [
  body('mobile_number')
    .notEmpty().withMessage('Mobile number is required')
    .matches(/^(\+98|0098|0)?9\d{9}$/).withMessage('Invalid Iranian mobile number'),
  body('otp_code')
    .notEmpty().withMessage('OTP code is required')
    .isLength({ min: 4, max: 6 }).withMessage('OTP must be 4-6 digits'),
  handleValidationErrors,
];

export const validateRegister = [
  body('mobile_number')
    .notEmpty().withMessage('Mobile number is required')
    .matches(/^(\+98|0098|0)?9\d{9}$/).withMessage('Invalid Iranian mobile number'),
  body('national_id')
    .notEmpty().withMessage('National ID is required')
    .isLength({ min: 10, max: 10 }).withMessage('National ID must be 10 digits'),
  body('first_name')
    .notEmpty().withMessage('First name is required')
    .isLength({ min: 2, max: 50 }).withMessage('First name must be 2-50 characters'),
  body('last_name')
    .notEmpty().withMessage('Last name is required')
    .isLength({ min: 2, max: 50 }).withMessage('Last name must be 2-50 characters'),
  body('birth_date')
    .notEmpty().withMessage('Birth date is required')
    .isISO8601().withMessage('Invalid date format'),
  body('gender')
    .notEmpty().withMessage('Gender is required')
    .isIn(['male', 'female', 'other']).withMessage('Invalid gender'),
  handleValidationErrors,
];

/**
 * USER VALIDATIONS
 */
export const validateUpdateProfile = [
  body('first_name')
    .optional()
    .isLength({ min: 2, max: 50 }).withMessage('First name must be 2-50 characters'),
  body('last_name')
    .optional()
    .isLength({ min: 2, max: 50 }).withMessage('Last name must be 2-50 characters'),
  body('bio')
    .optional()
    .isLength({ max: 500 }).withMessage('Bio must not exceed 500 characters'),
  body('address')
    .optional()
    .isLength({ max: 200 }).withMessage('Address must not exceed 200 characters'),
  handleValidationErrors,
];

export const validateAddSkill = [
  body('skill_id')
    .notEmpty().withMessage('Skill ID is required')
    .isUUID().withMessage('Invalid skill ID'),
  body('proficiency_level')
    .notEmpty().withMessage('Proficiency level is required')
    .isIn(['شاگرد', 'متوسط', 'استاد', 'اُستاد']).withMessage('Invalid proficiency level'),
  body('years_experience')
    .optional()
    .isInt({ min: 0, max: 70 }).withMessage('Years of experience must be 0-70'),
  handleValidationErrors,
];

/**
 * SWAP VALIDATIONS
 */
export const validateCreateSwap = [
  body('provider_id')
    .notEmpty().withMessage('Provider ID is required')
    .isUUID().withMessage('Invalid provider ID'),
  body('skill_id')
    .notEmpty().withMessage('Skill ID is required')
    .isUUID().withMessage('Invalid skill ID'),
  body('description')
    .notEmpty().withMessage('Description is required')
    .isLength({ min: 10, max: 500 }).withMessage('Description must be 10-500 characters'),
  body('hours_needed')
    .notEmpty().withMessage('Hours needed is required')
    .isFloat({ min: 0.5, max: 100 }).withMessage('Hours must be 0.5-100'),
  body('proposed_rate')
    .optional()
    .isInt({ min: 1 }).withMessage('Proposed rate must be positive'),
  handleValidationErrors,
];

export const validateAcceptSwap = [
  param('swapId')
    .isUUID().withMessage('Invalid swap ID'),
  body('accepted_rate')
    .optional()
    .isInt({ min: 1 }).withMessage('Accepted rate must be positive'),
  handleValidationErrors,
];

/**
 * RATING VALIDATIONS
 */
export const validateSubmitRating = [
  body('swap_id')
    .notEmpty().withMessage('Swap ID is required')
    .isUUID().withMessage('Invalid swap ID'),
  body('rating')
    .notEmpty().withMessage('Rating is required')
    .isInt({ min: 1, max: 5 }).withMessage('Rating must be 1-5 stars'),
  body('comment')
    .optional()
    .isLength({ max: 500 }).withMessage('Comment must not exceed 500 characters'),
  body('skill_id')
    .optional()
    .isUUID().withMessage('Invalid skill ID'),
  handleValidationErrors,
];

/**
 * CONVERSATION VALIDATIONS
 */
export const validateCreateConversation = [
  body('participant_id')
    .notEmpty().withMessage('Participant ID is required')
    .isUUID().withMessage('Invalid participant ID'),
  body('initial_message')
    .optional()
    .isLength({ min: 1, max: 1000 }).withMessage('Message must be 1-1000 characters'),
  handleValidationErrors,
];

export const validateSendMessage = [
  param('conversationId')
    .isUUID().withMessage('Invalid conversation ID'),
  body('content')
    .notEmpty().withMessage('Message content is required')
    .isLength({ min: 1, max: 1000 }).withMessage('Message must be 1-1000 characters'),
  handleValidationErrors,
];

/**
 * DISPUTE VALIDATIONS
 */
export const validateCreateDispute = [
  body('swap_id')
    .notEmpty().withMessage('Swap ID is required')
    .isUUID().withMessage('Invalid swap ID'),
  body('reason')
    .notEmpty().withMessage('Reason is required')
    .isLength({ min: 10, max: 500 }).withMessage('Reason must be 10-500 characters'),
  body('description')
    .optional()
    .isLength({ max: 1000 }).withMessage('Description must not exceed 1000 characters'),
  handleValidationErrors,
];

export const validateResolveDispute = [
  param('disputeId')
    .isUUID().withMessage('Invalid dispute ID'),
  body('resolution_type')
    .notEmpty().withMessage('Resolution type is required')
    .isIn(['requester_refund', 'provider_refund', 'split', 'no_action'])
    .withMessage('Invalid resolution type'),
  body('notes')
    .optional()
    .isLength({ max: 500 }).withMessage('Notes must not exceed 500 characters'),
  handleValidationErrors,
];

/**
 * PAGINATION VALIDATIONS
 */
export const validatePagination = [
  query('page')
    .optional()
    .isInt({ min: 1 }).withMessage('Page must be positive'),
  query('limit')
    .optional()
    .isInt({ min: 1, max: 100 }).withMessage('Limit must be 1-100'),
  handleValidationErrors,
];

/**
 * SEARCH VALIDATIONS
 */
export const validateSearch = [
  query('q')
    .notEmpty().withMessage('Search query is required')
    .isLength({ min: 1, max: 100 }).withMessage('Search must be 1-100 characters'),
  ...validatePagination,
];

/**
 * UUID VALIDATIONS
 */
export const validateUUID = (paramName: string = 'id') => [
  param(paramName)
    .isUUID().withMessage(`Invalid ${paramName}`),
  handleValidationErrors,
];

export default {
  handleValidationErrors,
  validateRequestOTP,
  validateVerifyOTP,
  validateRegister,
  validateUpdateProfile,
  validateAddSkill,
  validateCreateSwap,
  validateAcceptSwap,
  validateSubmitRating,
  validateCreateConversation,
  validateSendMessage,
  validateCreateDispute,
  validateResolveDispute,
  validatePagination,
  validateSearch,
  validateUUID,
};

import multer from 'multer';
import path from 'path';
import { v4 as uuidv4 } from 'uuid';

// Configure storage
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    const uploadDir = path.join(__dirname, '../../uploads');
    cb(null, uploadDir);
  },
  filename: (req, file, cb) => {
    const uniqueName = `${uuidv4()}${path.extname(file.originalname)}`;
    cb(null, uniqueName);
  },
});

// File filter for specific types
const fileFilter = (req: any, file: Express.Multer.File, cb: multer.FileFilterCallback) => {
  // Allowed MIME types
  const allowedMimes = {
    avatar: ['image/jpeg', 'image/png', 'image/webp'],
    id_document: ['image/jpeg', 'image/png', 'application/pdf'],
    portfolio: ['image/jpeg', 'image/png', 'image/webp', 'application/pdf', 'video/mp4'],
  };

  const fieldName = file.fieldname;
  const allowedTypes = allowedMimes[fieldName as keyof typeof allowedMimes] || [];

  if (allowedTypes.includes(file.mimetype)) {
    cb(null, true);
  } else {
    cb(new Error(`Invalid file type for ${fieldName}: ${file.mimetype}`));
  }
};

// Size limits (in bytes)
const sizeLimits = {
  avatar: 5 * 1024 * 1024, // 5MB
  id_document: 10 * 1024 * 1024, // 10MB
  portfolio: 50 * 1024 * 1024, // 50MB
};

// Create upload middleware for avatars
export const uploadAvatar = multer({
  storage,
  fileFilter,
  limits: { fileSize: sizeLimits.avatar },
}).single('avatar');

// Create upload middleware for ID documents
export const uploadIDDocument = multer({
  storage,
  fileFilter,
  limits: { fileSize: sizeLimits.id_document },
}).single('id_document');

// Create upload middleware for portfolio (multiple files)
export const uploadPortfolio = multer({
  storage,
  fileFilter,
  limits: { fileSize: sizeLimits.portfolio },
}).array('portfolio', 10); // Max 10 files

// Error handler for multer
export const handleMulterError = (err: any, req: any, res: any, next: any) => {
  if (err instanceof multer.MulterError) {
    if (err.code === 'FILE_TOO_LARGE') {
      return res.status(400).json({
        success: false,
        message: 'فایل بیش از حد بزرگ است',
        error: 'File too large',
      });
    }
    if (err.code === 'LIMIT_FILE_COUNT') {
      return res.status(400).json({
        success: false,
        message: 'تعداد فایل‌ها بیشتر از حد مجاز است',
        error: 'Too many files',
      });
    }
  }

  if (err) {
    return res.status(400).json({
      success: false,
      message: err.message,
      error: err.message,
    });
  }

  next();
};

export default {
  uploadAvatar,
  uploadIDDocument,
  uploadPortfolio,
  handleMulterError,
};

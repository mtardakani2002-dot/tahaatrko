// Global type declarations for packages without @types
declare module 'helmet';
declare module 'morgan';
declare module 'pg';
declare module 'winston';
declare module 'express-validator';
declare module 'bcrypt';
declare module 'jsonwebtoken';
declare module 'multer';

declare module 'socket.io' {
  export interface Server {}
  export interface Socket {}
}

declare module 'socket.io-client';
declare module 'redis';
declare module 'node-cron';

// Express type extensions
declare namespace Express {
  interface Request {
    user?: any;
    file?: any;
    files?: any;
  }
  interface Multer {
    File: any;
  }
}

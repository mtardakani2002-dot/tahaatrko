import fs from 'fs/promises';
import path from 'path';
import { v4 as uuidv4 } from 'uuid';

class FileService {
  private uploadDir = path.join(__dirname, '../../uploads');

  /**
   * Save uploaded file and return URL
   */
  async saveFile(file: Express.Multer.File, category: string): Promise<string> {
    if (!file) {
      throw new Error('No file provided');
    }

    // Generate filename
    const filename = `${category}_${uuidv4()}${path.extname(file.originalname)}`;
    const filepath = path.join(this.uploadDir, filename);

    // Ensure upload directory exists
    await this.ensureUploadDir();

    // Save file
    await fs.writeFile(filepath, file.buffer);

    // Return file URL (adjust path based on your setup)
    return `/uploads/${filename}`;
  }

  /**
   * Save multiple files
   */
  async saveFiles(files: Express.Multer.File[], category: string): Promise<string[]> {
    const urls: string[] = [];

    for (const file of files) {
      const url = await this.saveFile(file, category);
      urls.push(url);
    }

    return urls;
  }

  /**
   * Delete file
   */
  async deleteFile(fileUrl: string): Promise<void> {
    try {
      const filename = path.basename(fileUrl);
      const filepath = path.join(this.uploadDir, filename);
      await fs.unlink(filepath);
    } catch (error) {
      // File may not exist, continue
      console.log(`File not found: ${fileUrl}`);
    }
  }

  /**
   * Ensure upload directory exists
   */
  private async ensureUploadDir(): Promise<void> {
    try {
      await fs.access(this.uploadDir);
    } catch {
      await fs.mkdir(this.uploadDir, { recursive: true });
    }
  }

  /**
   * Get file stats
   */
  async getFileStats(fileUrl: string): Promise<{ size: number; exists: boolean }> {
    try {
      const filename = path.basename(fileUrl);
      const filepath = path.join(this.uploadDir, filename);
      const stats = await fs.stat(filepath);
      return { size: stats.size, exists: true };
    } catch {
      return { size: 0, exists: false };
    }
  }

  /**
   * Validate image dimensions
   */
  async validateImageDimensions(
    fileUrl: string,
    minWidth: number = 100,
    maxWidth: number = 2000,
    minHeight: number = 100,
    maxHeight: number = 2000
  ): Promise<boolean> {
    // For production, integrate with image processing library like sharp
    // This is a placeholder
    return true;
  }

  /**
   * Generate thumbnail
   */
  async generateThumbnail(fileUrl: string, size: number = 200): Promise<string> {
    // For production, use sharp library to generate thumbnails
    // This is a placeholder that returns the original URL
    return fileUrl;
  }
}

export default new FileService();

declare const require: (moduleName: string) => unknown;

interface CloudinaryUploadResult {
  secure_url: string;
}

interface CloudinaryUploadStream {
  end(fileBuffer: Uint8Array): void;
}

interface CloudinaryConfig {
  uploader: {
    upload_stream(
      options: {
        folder: string;
        resource_type: string;
        transformation: Array<{ width: number; crop: string; quality: string }>;
      },
      callback: (error: Error | null, result?: CloudinaryUploadResult) => void
    ): CloudinaryUploadStream;
  };
}

const cloudinaryModule = require('../config/cloudinary') as
  | CloudinaryConfig
  | { default: CloudinaryConfig };
const cloudinary = 'default' in cloudinaryModule ? cloudinaryModule.default : cloudinaryModule;

export const uploadToCloudinary = (fileBuffer: Uint8Array, folderName: string): Promise<string> => {
  return new Promise((resolve, reject) => {
    const uploadStream = cloudinary.uploader.upload_stream(
      {
        folder: folderName,
        resource_type: 'image',
        transformation: [{ width: 800, crop: 'limit', quality: 'auto' }],
      },
      (error: Error | null, result?: CloudinaryUploadResult) => {
        if (error) return reject(error);
        if (!result) return reject(new Error('Gagal mendapatkan URL dari Cloudinary'));
        resolve(result.secure_url);
      }
    );
    uploadStream.end(fileBuffer);
  });
};
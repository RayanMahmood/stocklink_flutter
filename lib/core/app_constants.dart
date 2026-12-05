class AppConstants {
  static const appName = 'StockLink';
  static const currency = 'PKR';
  static const roles = [
    'company',
    'wholesaler',
    'shopkeeper',
    'transporter',
    'admin'
  ];
  static const approvalPending = 'pending';
  static const approvalApproved = 'approved';
  static const approvalRejected = 'rejected';

  // Cloudinary Cloud Storage Settings
  static const bool useCloudinaryAsPrimary = true;
  static const String cloudinaryCloudName = 'r9mtsbrz';
  static const String cloudinaryUploadPreset = 'stocklink_unsigned';
  static const String cloudinaryFolder = 'stocklink';
  static const int maxImageSizeBytes = 10 * 1024 * 1024; // 10 MB limit
  static const List<String> allowedImageExtensions = [
    'jpg',
    'jpeg',
    'png',
    'webp',
    'gif'
  ];
}

class AppConstants {
  AppConstants._();

  static const appName     = 'UniVault';
  static const appTagline  = 'Secure Your Life in One Place';
  static const appBrand    = 'Powered by Anithix';
  static const packageName = 'com.anithix.univault';

  // Firestore Collections
  static const colUsers         = 'users';
  static const colRecords       = 'records';
  static const colBudgets       = 'budgets';
  static const colDocuments     = 'documents';
  static const colCategories    = 'categories';
  static const colNotifications = 'notifications';

  // Sub-collection names
  static const subItems  = 'items';
  static const subMonths = 'months';
  static const subFiles  = 'files';

  // Storage folders
  static const storageRecords   = 'records';
  static const storageDocuments = 'documents';
  static const storageAvatars   = 'avatars';

  // Budget thresholds (%)
  static const budgetWarningThreshold  = 80.0;
  static const budgetCriticalThreshold = 100.0;

  // Reminder default (days before expiry)
  static const defaultReminderDays = 7;

  // FCM Topics
  static const topicAll    = 'all_users';
  static const topicExpiry = 'expiry_alerts';
  static const topicBudget = 'budget_alerts';

  // Pagination
  static const pageSize = 20;

  // Session
  static const sessionKey = 'auth_token';
}

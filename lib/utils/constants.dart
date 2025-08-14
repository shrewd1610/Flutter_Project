// lib/utils/app_constants.dart
class AppConstants {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8080/api',
  );
  // App Information
  static const String appName = 'Maintenance App';
  static const String appVersion = '1.0.0';

  // API Configuration
  static const String baseUrl = 'http://localhost:8080/api';

  // Request Status
  static const String statusOpen = 'OPEN';
  static const String statusInProgress = 'IN_PROGRESS';
  static const String statusCompleted = 'COMPLETED';
  static const String statusCancelled = 'CANCELLED';
  static const String statusOnHold = 'ON_HOLD';

  // Priority Levels
  static const String priorityLow = 'LOW';
  static const String priorityMedium = 'MEDIUM';
  static const String priorityHigh = 'HIGH';
  static const String priorityCritical = 'CRITICAL';

  // Categories
  static const String categoryFurniture = 'FURNITURE';
  static const String categoryElectrical = 'ELECTRICAL';
  static const String categoryPlumbing = 'PLUMBING';
  static const String categoryHvac = 'HVAC';
  static const String categoryCleaning = 'CLEANING';
  static const String categoryItEquipment = 'IT_EQUIPMENT';
  static const String categoryBuildingMaintenance = 'BUILDING_MAINTENANCE';
  static const String categoryOther = 'OTHER';

  // User Roles
  static const String roleEmployee = 'EMPLOYEE';
  static const String roleTechnician = 'TECHNICIAN';
  static const String roleAdmin = 'ADMIN';

  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  static const String themeKey = 'theme_mode';

  // Pagination
  static const int defaultPageSize = 10;
  static const int maxPageSize = 100;

  // UI constants
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double defaultBorderRadius = 8.0;
  static const double cardElevation = 2.0;

  // Helpers
  static String formatCategoryName(String category) =>
      category.split('_').map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase()).join(' ');
  static String formatStatusName(String status) =>
      status.split('_').map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase()).join(' ');
  static String formatRoleName(String role) =>
      role.isEmpty ? role : role[0].toUpperCase() + role.substring(1).toLowerCase();
}

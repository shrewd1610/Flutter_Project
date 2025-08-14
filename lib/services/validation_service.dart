class ValidationService {
  // Email validation
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }

    final emailRegExp = RegExp(
      r'^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+',
    );

    if (!emailRegExp.hasMatch(value)) {
      return 'Please enter a valid email address';
    }

    return null;
  }

  // Password validation
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    if (value.length < 6) {
      return 'Password must be at least 6 characters long';
    }

    return null;
  }

  // Required field validation
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  // Name validation
  static String? validateName(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }

    if (value.trim().length < 2) {
      return '$fieldName must be at least 2 characters long';
    }

    if (value.trim().length > 50) {
      return '$fieldName must be less than 50 characters';
    }

    return null;
  }

  // Phone number validation
  static String? validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Phone is optional
    }

    final phoneRegExp = RegExp(r'^\+?[\d\s\-\(\)]{10,}$');
    if (!phoneRegExp.hasMatch(value)) {
      return 'Please enter a valid phone number';
    }


    return null;
  }

  // Title validation
  static String? validateTitle(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Title is required';
    }

    if (value.trim().length < 3) {
      return 'Title must be at least 3 characters long';
    }

    if (value.trim().length > 100) {
      return 'Title must be less than 100 characters';
    }

    return null;
  }

  // Description validation
  static String? validateDescription(String? value, {bool required = false}) {
    if (required && (value == null || value.trim().isEmpty)) {
      return 'Description is required';
    }

    if (value != null && value.trim().length > 1000) {
      return 'Description must be less than 1000 characters';
    }

    return null;
  }

  // Location validation
  static String? validateLocation(String? value, {bool required = false}) {
    if (required && (value == null || value.trim().isEmpty)) {
      return 'Location is required';
    }

    if (value != null && value.trim().length > 100) {
      return 'Location must be less than 100 characters';
    }

    return null;
  }

  // Confirm password validation
  static String? validateConfirmPassword(String? value, String? password) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }

    if (value != password) {
      return 'Passwords do not match';
    }

    return null;
  }

  // URL validation
  static String? validateUrl(String? value, {bool required = false}) {
    if (!required && (value == null || value.isEmpty)) {
      return null;
    }

    if (required && (value == null || value.trim().isEmpty)) {
      return 'URL is required';
    }

    final urlRegExp = RegExp(
      r'^https?:\/\/(?:www\.)?[-a-zA-Z0-9@:%._\+~#=]{1,256}\.[a-zA-Z0-9()]{1,6}\b(?:[-a-zA-Z0-9()@:%_\+.~#?&=]*)$',
    );

    if (value != null && !urlRegExp.hasMatch(value)) {
      return 'Please enter a valid URL';
    }

    return null;
  }

  // Number validation
  static String? validateNumber(String? value, {
    bool required = false,
    double? min,
    double? max,
  }) {
    if (!required && (value == null || value.isEmpty)) {
      return null;
    }

    if (required && (value == null || value.trim().isEmpty)) {
      return 'This field is required';
    }

    if (value != null && value.isNotEmpty) {
      final number = double.tryParse(value);
      if (number == null) {
        return 'Please enter a valid number';
      }

      if (min != null && number < min) {
        return 'Value must be at least $min';
      }

      if (max != null && number > max) {
        return 'Value must be at most $max';
      }
    }

    return null;
  }
}

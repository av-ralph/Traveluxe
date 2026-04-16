class AppConstants {
  // Supabase Configuration
  static const String supabaseUrl = 'https://bniczynfvkfraqofrppd.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJuaWN6eW5mdmtmcmFxb2ZycHBkIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzQ0NDgzNzgsImV4cCI6MjA5MDAyNDM3OH0.FBU4AYj16Udu9JW4UkVXUA5Nh44wCe7TqjiETnS3Tbk';

  // Table Names
  static const String tableRooms = 'rooms';
  static const String tableBookings = 'bookings';
  static const String tableProfiles = 'users'; // Changed from 'profiles' to 'users'

  // Status Strings
  static const String statusPending = 'pending';
  static const String statusConfirmed = 'confirmed';
  static const String statusCancelled = 'cancelled';

  // App Strings
  static const String appName = 'TRAVELUXE';
  static const String appTagline = 'Elegant Stays, Effortless Booking';
  
  // Error Messages
  static const String errorLoginFailed = 'Login Failed. Please check your credentials.';
  static const String errorRegisterFailed = 'Registration Failed. Please try again.';
  static const String errorBookingOverlap = 'This room is already booked for the selected dates.';
  static const String errorGeneric = 'An unexpected error occurred.';
  
  // Validation Messages - Auth
  static const String errorEmailRequired = 'Email is required';
  static const String errorEmailInvalid = 'Please enter a valid email address';
  static const String errorPasswordRequired = 'Password is required';
  static const String errorPasswordShort = 'Password must be at least 6 characters';
  static const String errorPasswordMismatch = 'Passwords do not match';
  static const String errorNameRequired = 'Full name is required';
  static const String errorConfirmPasswordRequired = 'Please confirm your password';
  
  // Validation Messages - Booking
  static const String errorCheckInRequired = 'Please select check-in date';
  static const String errorCheckOutRequired = 'Please select check-out date';
  static const String errorCheckInPast = 'Check-in date cannot be in the past';
  static const String errorCheckOutBeforeCheckIn = 'Check-out date must be after check-in date';
  static const String errorAuthRequired = 'Please login to make a booking';
  
  // Success Messages
  static const String bookingSuccess = 'Booking confirmed successfully!';
  static const String registrationSuccess = 'Registration successful! Please log in.';
}

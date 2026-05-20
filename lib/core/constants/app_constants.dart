/// Optional campus geofence for QR attendance (center + radius in meters).
class CampusGeo {
  static const double latitude = 14.5995;
  static const double longitude = 120.9842;
  static const double radiusMeters = 500;
}

class AppPrefsKeys {
  static const onboardingComplete = 'onboarding_complete';
  /// Last email used on login when "Remember me" is checked.
  static const rememberedEmail = 'auth_remembered_email';
}

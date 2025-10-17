class Env {
  static const siprixLicense = String.fromEnvironment('SIPRIX_LICENSE', defaultValue: '...trial...');
  static const sipServer     = String.fromEnvironment('SIP_SERVER', defaultValue: '');
  static const sipExt        = String.fromEnvironment('SIP_EXT', defaultValue: '');
  // Do NOT put password here; load from secure storage / remote.
}

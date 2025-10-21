class AuthRequest {
  final String email;
  final String password;
  final String fcmToken;

  const AuthRequest({
    required this.email,
    required this.password,
    required this.fcmToken,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
      'fcmToken': fcmToken,
    };
  }
}

class PhoneAuthRequest {
  final String phoneNumber;
  final String countryCode;
  final String fcmToken;

  const PhoneAuthRequest({
    required this.phoneNumber,
    required this.countryCode,
    required this.fcmToken,
  });

  Map<String, dynamic> toJson() {
    return {
      'phoneNumber': phoneNumber,
      'countryCode': countryCode,
      'fcmToken': fcmToken,
    };
  }
}

class OtpVerificationRequest {
  final String phoneNumber;
  final String countryCode;
  final String otp;
  final String fcmToken;

  const OtpVerificationRequest({
    required this.phoneNumber,
    required this.countryCode,
    required this.otp,
    required this.fcmToken,
  });

  Map<String, dynamic> toJson() {
    return {
      'phoneNumber': phoneNumber,
      'countryCode': countryCode,
      'otp': otp,
      'fcmToken': fcmToken,
    };
  }
}

class FirebaseLoginRequest {
  final String idToken;
  final String fcmToken;

  const FirebaseLoginRequest({
    required this.idToken,
    required this.fcmToken,
  });

  Map<String, dynamic> toJson() {
    return {
      'idToken': idToken,
      'fcmToken': fcmToken,
    };
  }
}

class SipServer {
  final int id;
  final String serverUrl;
  final String ip;
  final String location;

  const SipServer({
    required this.id,
    required this.serverUrl,
    required this.ip,
    required this.location,
  });

  factory SipServer.fromJson(Map<String, dynamic> json) {
    return SipServer(
      id: json['id'] as int,
      serverUrl: json['serverUrl'] as String,
      ip: json['ip'] as String,
      location: json['location'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'serverUrl': serverUrl,
      'ip': ip,
      'location': location,
    };
  }
}

class AuthUser {
  final int id;
  final String email;
  final String name;

  const AuthUser({
    required this.id,
    required this.email,
    required this.name,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id'] as int,
      email: json['email'] as String,
      name: json['name'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
    };
  }
}

class AuthResponse {
  final int extensionId;
  final String secret;
  final SipServer sipServer;
  final AuthUser user;

  const AuthResponse({
    required this.extensionId,
    required this.secret,
    required this.sipServer,
    required this.user,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      extensionId: json['extensionId'] as int,
      secret: json['secret'] as String,
      sipServer: SipServer.fromJson(json['sipServer'] as Map<String, dynamic>),
      user: AuthUser.fromJson(json['user'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'extensionId': extensionId,
      'secret': secret,
      'sipServer': sipServer.toJson(),
      'user': user.toJson(),
    };
  }
}

class AuthState {
  final bool isLoading;
  final bool isAuthenticated;
  final AuthResponse? authData;
  final String? error;

  const AuthState({
    this.isLoading = false,
    this.isAuthenticated = false,
    this.authData,
    this.error,
  });

  AuthState copyWith({
    bool? isLoading,
    bool? isAuthenticated,
    AuthResponse? authData,
    String? error,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      authData: authData ?? this.authData,
      error: error,
    );
  }
}

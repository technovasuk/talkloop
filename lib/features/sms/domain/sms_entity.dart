class SmsEntity {
  final String id;
  final String recipientNumber;
  final String recipientName;
  final String message;
  final DateTime timestamp;
  final SmsType type;
  final SmsStatus status;
  final String? errorMessage;

  const SmsEntity({
    required this.id,
    required this.recipientNumber,
    required this.recipientName,
    required this.message,
    required this.timestamp,
    required this.type,
    required this.status,
    this.errorMessage,
  });

  SmsEntity copyWith({
    String? id,
    String? recipientNumber,
    String? recipientName,
    String? message,
    DateTime? timestamp,
    SmsType? type,
    SmsStatus? status,
    String? errorMessage,
  }) {
    return SmsEntity(
      id: id ?? this.id,
      recipientNumber: recipientNumber ?? this.recipientNumber,
      recipientName: recipientName ?? this.recipientName,
      message: message ?? this.message,
      timestamp: timestamp ?? this.timestamp,
      type: type ?? this.type,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SmsEntity && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'SmsEntity(id: $id, recipientNumber: $recipientNumber, message: $message, type: $type, status: $status)';
  }
}

enum SmsType {
  gsm,
  sip,
}

enum SmsStatus {
  pending,
  sending,
  sent,
  delivered,
  failed,
}

class NumberType {
  static bool isGsmNumber(String number) {
    // GSM numbers typically start with + and contain only digits
    final cleanNumber = number.replaceAll(RegExp(r'[^\d+]'), '');
    return cleanNumber.startsWith('+') && cleanNumber.length >= 10;
  }

  static bool isSipNumber(String number) {
    // SIP numbers typically contain @ symbol or start with sip:
    return number.contains('@') || number.toLowerCase().startsWith('sip:');
  }

  static SmsType detectNumberType(String number) {
    if (isSipNumber(number)) {
      return SmsType.sip;
    } else if (isGsmNumber(number)) {
      return SmsType.gsm;
    } else {
      // Default to GSM for unknown formats
      return SmsType.gsm;
    }
  }
}

/// Result of SMS recipient validation
class SmsValidationResult {
  final bool isValid;
  final String? errorMessage;
  final SmsType numberType;

  const SmsValidationResult({
    required this.isValid,
    this.errorMessage,
    required this.numberType,
  });
}

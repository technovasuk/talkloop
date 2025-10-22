# SMS Feature Implementation

## Overview
This SMS feature allows users to send text messages to contacts based on their number type:
- **GSM Numbers**: Standard mobile numbers (e.g., +1234567890) - sent via SMS gateway
- **SIP Numbers**: SIP addresses (e.g., user@domain.com or sip:user@domain.com) - sent via SIP MESSAGE method

## Features

### 1. Number Type Detection
- Automatically detects if a contact number is GSM or SIP
- GSM: Numbers starting with + and containing digits
- SIP: Numbers containing @ symbol or starting with "sip:"

### 2. SMS Service
- **GSM SMS**: Uses SMS gateway (Twilio integration ready)
- **SIP SMS**: Uses SIP MESSAGE method (Siprix SDK integration)
- Automatic routing based on number type

### 3. User Interface
- SMS dialog with recipient info and number type indicator
- Test message functionality
- Custom message input
- Real-time status updates

### 4. Contact Integration
- SMS button added to contact list
- Number type badge (GSM/SIP) displayed
- Seamless integration with existing contact functionality

## File Structure

```
lib/features/sms/
├── domain/
│   └── sms_entity.dart          # SMS data models and number type detection
├── infrastructure/
│   └── sms_service.dart         # SMS sending logic for GSM and SIP
├── presentation/
│   └── pages/
│       └── sms_dialog.dart      # SMS composition dialog
└── README.md                    # This file
```

## Usage

### Sending SMS from Contacts
1. Open the Contacts tab
2. Find a contact in the list
3. Tap the SMS button (message icon)
4. Choose to send a test message or compose custom message
5. The system automatically detects number type and routes accordingly

### Programmatic Usage
```dart
// Send SMS programmatically
final smsService = ref.read(smsServiceProvider);
final result = await smsService.sendSms(
  recipientNumber: '+1234567890',
  recipientName: 'John Doe',
  message: 'Hello from TalkLoop!',
);
```

## Configuration

### SMS Gateway (for GSM numbers)
Update the SMS service with your SMS gateway credentials:
```dart
// In sms_service.dart
static const String _smsGatewayUrl = 'https://api.twilio.com/2010-04-01/Accounts';
// Add your Twilio credentials
```

### SIP Messaging (for SIP numbers)
The current implementation simulates SIP messaging. To enable real SIP messaging:
1. Check if Siprix SDK supports SMS/MESSAGE method
2. Implement SIP MESSAGE method in the SMS service
3. Configure SIP server for messaging

## SIP SDK SMS Support

**Current Status**: The Siprix VoIP SDK (v1.0.28) primarily focuses on voice calling. SMS support via SIP MESSAGE method is not explicitly documented.

**Recommendations**:
1. Contact Siprix support for SMS capabilities
2. Consider alternative SIP libraries with SMS support
3. Use SMS gateway for all messaging (simpler approach)

## Future Enhancements

1. **SMS History**: Store and display sent/received messages
2. **Delivery Status**: Track message delivery status
3. **Group Messaging**: Send to multiple recipients
4. **Message Templates**: Pre-defined message templates
5. **Scheduling**: Schedule messages for later delivery

## Testing

The SMS functionality includes test message capability:
- Tap "Send Test" to send a predefined test message
- Useful for verifying number type detection and routing
- No actual SMS charges during testing (simulated responses)

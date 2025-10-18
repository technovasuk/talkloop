# Chat Feature

This module provides a complete chat functionality for the TalkLoop app, including message handling, long-press interactions, and WhatsApp-like UI.

## Features

### Message Types
- **Text Messages**: Standard text communication
- **Audio Messages**: Voice recordings with playback controls
- **Image Messages**: Photo sharing with preview
- **Video Messages**: Video sharing with thumbnail
- **File Messages**: Document and file sharing

### Long-Press Interactions

#### Audio Messages
- **Long Press**: Shows audio information dialog with:
  - Duration
  - Status
  - Timestamp
  - Download option

#### Image Messages
- **Long Press**: Shows image information dialog with:
  - Status
  - Timestamp
  - Save to gallery option

#### Text Messages
- **Long Press**: Shows message options menu with:
  - Copy
  - Reply
  - Forward
  - Delete

### UI Components

#### MessageBubble
- WhatsApp-style message bubbles
- Support for all message types
- Long-press gesture handling
- Audio playback controls
- Image/video previews

#### ChatPage
- Real-time chat interface
- Message input with emoji, file, camera, and voice options
- Audio/video call integration
- Message status indicators

#### ChatListPage
- Chat list with unread counts
- Last message preview
- Online status indicators
- Chat options (mute, archive, delete)

## Usage

### Navigation
```dart
// Navigate to chat list
context.push('/chats');

// Navigate to specific chat
context.push('/chat', extra: {'chat': chatEntity});
```

### Message Handling
```dart
// Handle message tap
void _handleMessageTap(MessageEntity message) {
  if (message.type == MessageType.audio) {
    // Play audio
  } else if (message.type == MessageType.image) {
    // Show image preview
  }
}

// Handle message long press
void _handleMessageLongPress(MessageEntity message) {
  if (message.type == MessageType.audio) {
    _showAudioInfoDialog(message);
  } else if (message.type == MessageType.image) {
    _showImageInfoDialog(message);
  }
}
```

## Architecture

### Domain Layer
- `MessageEntity`: Message data model
- `ChatEntity`: Chat data model
- `MessageType`: Enum for message types
- `MessageStatus`: Enum for message status

### Presentation Layer
- `MessageBubble`: Individual message widget
- `ChatPage`: Chat interface
- `ChatListPage`: Chat list interface

### Features
- Long-press gesture recognition
- Haptic feedback
- Audio playback controls
- Image/video previews
- Message status indicators
- WhatsApp-like UI design

## Integration

The chat feature is integrated into the main app navigation:
- Added "Chats" tab to bottom navigation
- Floating action button for new chats
- Route configuration for chat pages
- Navigation between chat list and individual chats

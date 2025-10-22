import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/sms_entity.dart';
import '../../infrastructure/sms_service.dart';

class SmsDialog extends ConsumerStatefulWidget {
  final String recipientNumber;
  final String recipientName;
  final String? initialMessage;

  const SmsDialog({
    super.key,
    required this.recipientNumber,
    required this.recipientName,
    this.initialMessage,
  });

  @override
  ConsumerState<SmsDialog> createState() => _SmsDialogState();
}

class _SmsDialogState extends ConsumerState<SmsDialog> {
  final TextEditingController _messageController = TextEditingController();
  bool _isSending = false;
  SmsValidationResult? _validationResult;
  bool _isValidating = false;

  @override
  void initState() {
    super.initState();
    _messageController.text = widget.initialMessage ?? '';
    _validateRecipient();
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _validateRecipient() async {
    setState(() {
      _isValidating = true;
    });

    try {
      final smsService = ref.read(smsServiceProvider);
      final result = await smsService.validateRecipient(widget.recipientNumber);
      
      setState(() {
        _validationResult = result;
        _isValidating = false;
      });
    } catch (e) {
      setState(() {
        _validationResult = SmsValidationResult(
          isValid: false,
          errorMessage: 'Validation error: $e',
          numberType: NumberType.detectNumberType(widget.recipientNumber),
        );
        _isValidating = false;
      });
    }
  }

  Future<void> _sendSms() async {
    if (_messageController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a message'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Check validation result
    if (_validationResult != null && !_validationResult!.isValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_validationResult!.errorMessage ?? 'Invalid recipient'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isSending = true;
    });

    try {
      final smsService = ref.read(smsServiceProvider);
      final result = await smsService.sendSms(
        recipientNumber: widget.recipientNumber,
        recipientName: widget.recipientName,
        message: _messageController.text.trim(),
      );

      setState(() {
        _isSending = false;
      });

      if (mounted) {
        if (result.status == SmsStatus.sent) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Message sent to ${widget.recipientName} via ${result.type == SmsType.sip ? 'SIP' : 'SMS'}'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.of(context).pop(true);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to send message: ${result.errorMessage ?? 'Unknown error'}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      setState(() {
        _isSending = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sending message: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _sendTestMessage() async {
    setState(() {
      _isSending = true;
    });

    try {
      final smsService = ref.read(smsServiceProvider);
      final success = await smsService.sendTestMessage(
        recipientNumber: widget.recipientNumber,
        recipientName: widget.recipientName,
      );

      setState(() {
        _isSending = false;
      });

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Test message sent to ${widget.recipientName}'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.of(context).pop(true);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to send test message'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      setState(() {
        _isSending = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sending test message: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final numberType = NumberType.detectNumberType(widget.recipientNumber);

    return Dialog(
      backgroundColor: isDark ? const Color(0xFF1F1F1F) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: numberType == SmsType.sip 
                      ? Colors.blue 
                      : Colors.green,
                  child: Icon(
                    numberType == SmsType.sip 
                        ? Icons.sip 
                        : Icons.phone,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.recipientName,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      Text(
                        widget.recipientNumber,
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? const Color(0xFF9E9E9E) : const Color(0xFF757575),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: numberType == SmsType.sip 
                                  ? Colors.blue.withOpacity(0.1)
                                  : Colors.green.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              numberType == SmsType.sip ? 'SIP' : 'GSM',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: numberType == SmsType.sip 
                                    ? Colors.blue 
                                    : Colors.green,
                              ),
                            ),
                          ),
                          if (_isValidating) ...[
                            const SizedBox(width: 8),
                            const SizedBox(
                              width: 12,
                              height: 12,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ] else if (_validationResult != null) ...[
                            const SizedBox(width: 8),
                            Icon(
                              _validationResult!.isValid 
                                  ? Icons.check_circle 
                                  : Icons.error,
                              size: 16,
                              color: _validationResult!.isValid 
                                  ? Colors.green 
                                  : Colors.red,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                  color: isDark ? Colors.white : Colors.black,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Validation error message
            if (_validationResult != null && !_validationResult!.isValid)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error, color: Colors.red, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _validationResult!.errorMessage ?? 'Invalid recipient',
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Message input
            TextField(
              controller: _messageController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Type your message...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: isDark 
                    ? const Color(0xFF2F2F2F) 
                    : const Color(0xFFF5F5F5),
              ),
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 24),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: (_isSending || _isValidating || (_validationResult != null && !_validationResult!.isValid)) 
                        ? null 
                        : _sendTestMessage,
                    icon: _isSending 
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send),
                    label: Text(_isSending ? 'Sending...' : 'Send Test'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: BorderSide(
                        color: numberType == SmsType.sip 
                            ? Colors.blue 
                            : Colors.green,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: (_isSending || _isValidating || (_validationResult != null && !_validationResult!.isValid)) 
                        ? null 
                        : _sendSms,
                    icon: _isSending 
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Icon(Icons.send),
                    label: Text(_isSending ? 'Sending...' : 'Send'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: numberType == SmsType.sip 
                          ? Colors.blue 
                          : Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

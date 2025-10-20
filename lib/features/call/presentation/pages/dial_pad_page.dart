import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class DialPadPage extends ConsumerStatefulWidget {
  const DialPadPage({super.key, this.prefilledNumber});

  final String? prefilledNumber;

  @override
  ConsumerState<DialPadPage> createState() => _DialPadPageState();
}

class _DialPadPageState extends ConsumerState<DialPadPage> {
  String _enteredNumber = '';

  @override
  void initState() {
    super.initState();
    if (widget.prefilledNumber != null) {
      _enteredNumber = widget.prefilledNumber!;
    }
  }

  void _addDigit(String digit) {
    setState(() {
      _enteredNumber += digit;
    });
  }

  void _deleteDigit() {
    if (_enteredNumber.isNotEmpty) {
      setState(() {
        _enteredNumber = _enteredNumber.substring(0, _enteredNumber.length - 1);
      });
    }
  }

  void _makeCall() {
    if (_enteredNumber.isNotEmpty) {
      context.push('/in-call', extra: {'to': _enteredNumber});
    }
  }

  void _sendMessage() {
    if (_enteredNumber.isNotEmpty) {
      // TODO: Implement message functionality
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Message functionality coming soon')),
      );
    }
  }

  void _addNumber() {
    if (_enteredNumber.isNotEmpty) {
      // TODO: Implement add to contacts functionality
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add to contacts functionality coming soon')),
      );
    }
  }

  String _formatPhoneNumber(String number) {
    if (number.length <= 3) return number;
    if (number.length <= 6) {
      return '${number.substring(0, 3)}-${number.substring(3)}';
    }
    if (number.length <= 10) {
      return '${number.substring(0, 3)} ${number.substring(3, 6)}-${number.substring(6)}';
    }
    return '${number.substring(0, 1)} ${number.substring(1, 4)} ${number.substring(4, 7)}-${number.substring(7)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1F1F1F) : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDark ? Colors.white : Colors.black,
          ),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Dial',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          // Phone number display and Add Number option
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              children: [
                // Phone number display
                Text(
                  _enteredNumber.isEmpty ? 'Enter number' : _formatPhoneNumber(_enteredNumber),
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                // Add Number option
                if (_enteredNumber.isNotEmpty)
                  GestureDetector(
                    onTap: _addNumber,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: const BoxDecoration(
                            color: Color(0xFF4CAF50),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.add,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Add Number',
                          style: TextStyle(
                            color: const Color(0xFF4CAF50),
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          
          // Keypad
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: GridView.count(
                crossAxisCount: 3,
                childAspectRatio: 1.0,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                children: [
                  _dialButton('1', '', isDark),
                  _dialButton('2', 'ABC', isDark),
                  _dialButton('3', 'DEF', isDark),
                  _dialButton('4', 'GHI', isDark),
                  _dialButton('5', 'JKL', isDark),
                  _dialButton('6', 'MNO', isDark),
                  _dialButton('7', 'PQRS', isDark),
                  _dialButton('8', 'TUV', isDark),
                  _dialButton('9', 'WXYZ', isDark),
                  _dialButton('*', '', isDark),
                  _dialButton('0', '+', isDark),
                  _dialButton('#', '', isDark),
                ],
              ),
            ),
          ),
          
          // Bottom action buttons
          Container(
            padding: const EdgeInsets.all(24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Message button
                _actionButton(
                  icon: Icons.message,
                  onPressed: _enteredNumber.isNotEmpty ? _sendMessage : null,
                  isDark: isDark,
                ),
                // Call button
                _callButton(),
                // Delete button
                _actionButton(
                  icon: Icons.backspace,
                  onPressed: _enteredNumber.isNotEmpty ? _deleteDigit : null,
                  isDark: isDark,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dialButton(String number, String letters, bool isDark, {bool isEmpty = false}) {
    if (isEmpty) {
      return const SizedBox.shrink();
    }
    
    return GestureDetector(
      onTap: () => _addDigit(number),
      onLongPress: number == '0' ? () => _addDigit('+') : null,
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDark ? const Color(0xFF2F2F2F) : const Color(0xFFF5F5F5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              number,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            if (letters.isNotEmpty)
              Text(
                letters,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? const Color(0xFF9E9E9E) : const Color(0xFF757575),
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required VoidCallback? onPressed,
    required bool isDark,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: onPressed != null
              ? (isDark ? const Color(0xFF2F2F2F) : const Color(0xFFF5F5F5))
              : (isDark ? const Color(0xFF1F1F1F) : const Color(0xFFE0E0E0)),
        ),
        child: Icon(
          icon,
          color: onPressed != null
              ? (isDark ? Colors.white : Colors.black)
              : (isDark ? const Color(0xFF424242) : const Color(0xFF9E9E9E)),
          size: 24,
        ),
      ),
    );
  }

  Widget _callButton() {
    return GestureDetector(
      onTap: _enteredNumber.isNotEmpty ? _makeCall : null,
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _enteredNumber.isNotEmpty
              ? const Color(0xFF4CAF50)
              : const Color(0xFF9E9E9E),
        ),
        child: const Icon(
          Icons.call,
          color: Colors.white,
          size: 28,
        ),
      ),
    );
  }
}

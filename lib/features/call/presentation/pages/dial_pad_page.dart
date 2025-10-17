import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class DialPadPage extends ConsumerStatefulWidget {
  const DialPadPage({super.key});

  @override
  ConsumerState<DialPadPage> createState() => _DialPadPageState();
}

class _DialPadPageState extends ConsumerState<DialPadPage> {
  final TextEditingController _numberController = TextEditingController();
  String _enteredNumber = '';

  @override
  void dispose() {
    _numberController.dispose();
    super.dispose();
  }

  void _addDigit(String digit) {
    setState(() {
      _enteredNumber += digit;
      _numberController.text = _enteredNumber;
    });
  }


  void _makeCall() {
    if (_enteredNumber.isNotEmpty) {
      context.push('/in-call', extra: {'to': _enteredNumber});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dial'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          // Number display
          Padding(
            padding: const EdgeInsets.all(32.0),
            child: TextField(
              controller: _numberController,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24),
              decoration: const InputDecoration(
                hintText: 'Enter number',
                border: InputBorder.none,
              ),
              readOnly: true,
            ),
          ),
          
          // Dial pad
          Expanded(
            child: GridView.count(
              crossAxisCount: 3,
              padding: const EdgeInsets.all(16),
              childAspectRatio: 1.2,
              children: [
                _dialButton('1', ''),
                _dialButton('2', 'ABC'),
                _dialButton('3', 'DEF'),
                _dialButton('4', 'GHI'),
                _dialButton('5', 'JKL'),
                _dialButton('6', 'MNO'),
                _dialButton('7', 'PQRS'),
                _dialButton('8', 'TUV'),
                _dialButton('9', 'WXYZ'),
                _dialButton('*', ''),
                _dialButton('0', '+'),
                _dialButton('#', ''),
              ],
            ),
          ),
          
          // Call button
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _enteredNumber.isNotEmpty ? _makeCall : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                child: const Icon(
                  Icons.call,
                  color: Colors.white,
                  size: 32,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dialButton(String number, String letters) {
    return InkWell(
      onTap: () => _addDigit(number),
      borderRadius: BorderRadius.circular(50),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.grey[200],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              number,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (letters.isNotEmpty)
              Text(
                letters,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

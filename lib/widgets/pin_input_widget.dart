import 'package:flutter/material.dart';

class PinInputWidget extends StatefulWidget {
  final ValueChanged<String> onCompleted;
  final bool isDisabled;
  final String errorMessage;

  const PinInputWidget({
    Key? key,
    required this.onCompleted,
    this.isDisabled = false,
    this.errorMessage = '',
  }) : super(key: key);

  @override
  State<PinInputWidget> createState() => _PinInputWidgetState();
}

class _PinInputWidgetState extends State<PinInputWidget> {
  String _pin = '';

  void _addDigit(String digit) {
    if (widget.isDisabled || _pin.length >= 6) return;
    setState(() {
      _pin += digit;
    });
    if (_pin.length == 6) {
      widget.onCompleted(_pin);
    }
  }

  void _removeDigit() {
    if (widget.isDisabled || _pin.isEmpty) return;
    setState(() {
      _pin = _pin.substring(0, _pin.length - 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (widget.errorMessage.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(widget.errorMessage, style: const TextStyle(color: Colors.red)),
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(6, (index) {
            final filled = index < _pin.length;
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 6),
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: filled ? Colors.blue : Colors.grey.shade300,
                shape: BoxShape.circle,
              ),
            );
          }),
        ),
        const SizedBox(height: 24),
        _buildNumpad(),
      ],
    );
  }

  Widget _buildNumpad() {
    return Column(
      children: [
        for (var row in [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
        ])
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: row.map((digit) {
                return _buildKey(digit);
              }).toList(),
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              const SizedBox(width: 64),
              _buildKey('0'),
              _buildDeleteKey(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildKey(String digit) {
    return GestureDetector(
      onTap: () => _addDigit(digit),
      child: Container(
        width: 64,
        height: 64,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: widget.isDisabled ? Colors.grey.shade200 : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(digit, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildDeleteKey() {
    return GestureDetector(
      onTap: _removeDigit,
      child: Container(
        width: 64,
        height: 64,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: widget.isDisabled ? Colors.grey.shade200 : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.backspace_outlined),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';


class AddAmountPopup extends StatefulWidget {
  final double initialValue;

  const AddAmountPopup({super.key, this.initialValue = 0});

  @override
  State<AddAmountPopup> createState() => _AddAmountPopupState();
}

class _AddAmountPopupState extends State<AddAmountPopup> {
  String displayValue = '';

  @override
  void initState() {
    super.initState();
    displayValue = widget.initialValue.toInt().toString();
  }

  void _addDigit(String digit) {
    setState(() {
      if (displayValue.length < 12) {
        displayValue += digit;
      }
    });
  }

  void _backspace() {
    setState(() {
      if (displayValue.isNotEmpty) {
        displayValue = displayValue.substring(0, displayValue.length - 1);
      }
    });
  }

  void _clear() {
    setState(() {
      displayValue = '';
    });
  }

  void _confirm() {
    final value = double.tryParse(displayValue) ?? 0;
    if (value <= 0) return;
    Navigator.pop(context, value);
  }

  @override
  Widget build(BuildContext context) {
    const emerald = Color(0xFF2EC4B6);

    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 16),
            Text(
              displayValue.isEmpty ? '0' : _formatNumber(displayValue),
              style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildKeypad(),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: emerald,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(50),
              ),
              onPressed: _confirm,
              child: const Icon(Icons.check),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildKeypad() {
    const buttons = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['C', '0', '⌫'],
    ];

    return Column(
      children: buttons.map((row) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: row.map((label) {
            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey.shade200,
                  foregroundColor: Colors.black,
                  minimumSize: const Size(80, 60),
                ),
                onPressed: () {
                  if (label == '⌫') {
                    _backspace();
                  } else if (label == 'C') {
                    _clear();
                  } else {
                    _addDigit(label);
                  }
                },
                child: Text(
                  label,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
            );
          }).toList(),
        );
      }).toList(),
    );
  }

  String _formatNumber(String s) {
    final numValue = int.tryParse(s) ?? 0;
    final formatter = NumberFormat('#,###');
    return formatter.format(numValue);
  }
}


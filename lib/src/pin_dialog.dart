import 'package:flutter/material.dart';
import 'lock_manager.dart';

class PinDialog extends StatefulWidget {
  final Function(bool) onResult;

  const PinDialog({super.key, required this.onResult});

  @override
  _PinDialogState createState() => _PinDialogState();
}

class _PinDialogState extends State<PinDialog> {
  final TextEditingController _controller = TextEditingController();
  String? _errorText;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Enter PIN"),
      content: TextField(
        controller: _controller,
        obscureText: true,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: "PIN",
          errorText: _errorText,
        ),
      ),
      actions: [
        TextButton(
          child: const Text("Cancel"),
          onPressed: () => Navigator.pop(context),
        ),
        ElevatedButton(
          child: const Text("Unlock"),
          onPressed: () async {
            final enteredPin = _controller.text.trim();
            final isValid = await LockManager.validatePin(enteredPin);
            if (isValid) {
              widget.onResult(true);
              if (mounted) Navigator.pop(context);
            } else {
              setState(() => _errorText = "Invalid PIN");
            }
          },
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

class OtpInputRow extends StatefulWidget {
  const OtpInputRow({required this.onChanged, super.key});
  final ValueChanged<String> onChanged;

  @override
  State<OtpInputRow> createState() => _OtpInputRowState();
}

class _OtpInputRowState extends State<OtpInputRow> {
  final controllers = List.generate(6, (_) => TextEditingController());
  final nodes = List.generate(6, (_) => FocusNode());

  @override
  void dispose() {
    for (final c in controllers) {
      c.dispose();
    }
    for (final n in nodes) {
      n.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(6, (i) {
        return Padding(
          padding: const EdgeInsets.only(right: 6),
          child: SizedBox(
            width: 42,
            child: TextField(
              controller: controllers[i],
              focusNode: nodes[i],
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              maxLength: 1,
              decoration: const InputDecoration(
                counterText: '',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                if (value.isNotEmpty && i < 5) {
                  nodes[i + 1].requestFocus();
                }
                if (value.isEmpty && i > 0) {
                  nodes[i - 1].requestFocus();
                }
                widget.onChanged(controllers.map((e) => e.text).join());
              },
            ),
          ),
        );
      }),
    );
  }
}

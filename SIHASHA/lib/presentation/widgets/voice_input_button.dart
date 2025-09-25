import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class VoiceInputButton extends StatelessWidget {
  final Function(String) onResult;
  
  const VoiceInputButton({
    super.key,
    required this.onResult,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(
        Icons.mic,
        color: AppColors.primary,
      ),
      onPressed: () {
        // For demo purposes, simulate voice input
        _simulateVoiceInput(context);
      },
      tooltip: 'Voice Input',
    );
  }

  void _simulateVoiceInput(BuildContext context) {
    // Show a dialog to simulate voice input
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Voice Input'),
          content: const Text('Voice input feature will be available in the full version. For now, you can type manually.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }
}
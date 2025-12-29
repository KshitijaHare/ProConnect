import 'package:flutter/material.dart';
import 'voice_manager.dart';

class VoiceWrapper extends StatelessWidget {
  final Widget child;
  final String Function(BuildContext context) tapMessageBuilder;

  const VoiceWrapper({
    Key? key,
    required this.child,
    required this.tapMessageBuilder,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final voiceManager = VoiceManager();

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () async {
        final message = tapMessageBuilder(context);
        await voiceManager.speak(message);
      },
      child: child,
    );
  }
}

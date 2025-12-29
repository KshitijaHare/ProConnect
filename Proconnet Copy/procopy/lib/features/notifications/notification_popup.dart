// lib/features/notifications/notification_popup.dart
import 'package:flutter/material.dart';

class NotificationPopupManager {
  static OverlayEntry? _entry;
  static bool _showing = false;

  static void showPopup(BuildContext context,
      {required String title, required String message, Duration duration = const Duration(seconds: 4)}) {
    if (_showing) {
      // replace existing
      _entry?.remove();
      _entry = null;
      _showing = false;
    }

    final overlay = Overlay.of(context);
    if (overlay == null) return;

    _entry = OverlayEntry(builder: (context) {
      return Positioned(
        top: 50,
        left: 16,
        right: 16,
        child: _FloatingNotifCard(title: title, message: message),
      );
    });

    overlay.insert(_entry!);
    _showing = true;

    Future.delayed(duration, () {
      _entry?.remove();
      _entry = null;
      _showing = false;
    });
  }
}

class _FloatingNotifCard extends StatefulWidget {
  final String title;
  final String message;
  const _FloatingNotifCard({required this.title, required this.message});

  @override
  State<_FloatingNotifCard> createState() => _FloatingNotifCardState();
}

class _FloatingNotifCardState extends State<_FloatingNotifCard> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _offsetAnim;
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));
    _offsetAnim = Tween<Offset>(begin: const Offset(0, -0.2), end: Offset.zero).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _offsetAnim,
      child: Material(
        elevation: 10,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const Icon(Icons.notifications_active_outlined, color: Color(0xFF00838F)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Text(widget.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(widget.message, style: const TextStyle(color: Colors.black87), maxLines: 2, overflow: TextOverflow.ellipsis),
                ]),
              ),
              const SizedBox(width: 8),
            ],
          ),
        ),
      ),
    );
  }
}

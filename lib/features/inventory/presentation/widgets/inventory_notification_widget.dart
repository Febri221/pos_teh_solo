
import 'package:flutter/material.dart';

enum NotificationType {
  success,
  error,
  warning,
  info,
}

class InventoryNotification {
  static void show(
    BuildContext context, {
    required String message,
    NotificationType type = NotificationType.success,
  }) {
    final overlay = Overlay.of(context);

    late OverlayEntry entry;

    final config = _getConfig(type);

    entry = OverlayEntry(
      builder: (context) => _NotificationOverlay(
        message: message,
        config: config,
        onDismiss: () => entry.remove(),
      ),
    );

    overlay.insert(entry);

    Future.delayed(const Duration(seconds: 3), () {
      if (entry.mounted) {
        entry.remove();
      }
    });
  }

  static _NotificationConfig _getConfig(NotificationType type) {
    switch (type) {
      case NotificationType.success:
        return const _NotificationConfig(
          color: Color(0xFF1E6B45),
          background: Color(0xFFEAF5EE),
          icon: Icons.check_circle_rounded,
          title: 'Berhasil',
        );

      case NotificationType.error:
        return const _NotificationConfig(
          color: Color(0xFFD64545),
          background: Color(0xFFFFEEEE),
          icon: Icons.error_rounded,
          title: 'Terjadi Kesalahan',
        );

      case NotificationType.warning:
        return const _NotificationConfig(
          color: Color(0xFFB7791F),
          background: Color(0xFFFFF7E6),
          icon: Icons.warning_rounded,
          title: 'Perhatian',
        );

      case NotificationType.info:
        return const _NotificationConfig(
          color: Color(0xFF2875B5),
          background: Color(0xFFEDF5FC),
          icon: Icons.info_rounded,
          title: 'Informasi',
        );
    }
  }
}

class _NotificationConfig {
  final Color color;
  final Color background;
  final IconData icon;
  final String title;

  const _NotificationConfig({
    required this.color,
    required this.background,
    required this.icon,
    required this.title,
  });
}

class _NotificationOverlay extends StatefulWidget {
  const _NotificationOverlay({
    required this.message,
    required this.config,
    required this.onDismiss,
  });

  final String message;
  final _NotificationConfig config;
  final VoidCallback onDismiss;

  @override
  State<_NotificationOverlay> createState() =>
      _NotificationOverlayState();
}

class _NotificationOverlayState extends State<_NotificationOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -0.5),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
      ),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 12,
      left: 20,
      right: 20,
      child: SafeArea(
        bottom: false,
        child: SlideTransition(
          position: _slideAnimation,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: widget.config.background,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: widget.config.color.withOpacity(0.15),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 18,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(
                      widget.config.icon,
                      color: widget.config.color,
                      size: 25,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.config.title,
                            style: TextStyle(
                              color: widget.config.color,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            widget.message,
                            style: const TextStyle(
                              color: Color(0xFF555555),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: widget.onDismiss,
                      icon: const Icon(
                        Icons.close,
                        size: 17,
                        color: Color(0xFF777777),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

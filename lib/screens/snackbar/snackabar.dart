import 'dart:ui';

import 'package:ExpTrack/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

enum AppSnackbarType { success, error, warning, info }

class AppSnackbar {
  AppSnackbar._();

  static OverlayEntry? _currentEntry;

  static void show(
    BuildContext context, {
    required String message,
    AppSnackbarType type = AppSnackbarType.info,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 3),
  }) {
    final overlay = Overlay.of(context, rootOverlay: true);
    final config = _configFor(type);

    // Remove any currently showing toast first.
    _currentEntry?.remove();
    _currentEntry = null;

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => _TopToast(
        message: message,
        config: config,
        actionLabel: actionLabel,
        onAction: () {
          onAction?.call();
          entry.remove();
          if (_currentEntry == entry) _currentEntry = null;
        },
        onDismiss: () {
          entry.remove();
          if (_currentEntry == entry) _currentEntry = null;
        },
      ),
    );

    _currentEntry = entry;
    overlay.insert(entry);

    Future.delayed(duration, () {
      if (_currentEntry == entry) {
        entry.remove();
        _currentEntry = null;
      }
    });
  }

  static _SnackbarConfig _configFor(AppSnackbarType type) {
    switch (type) {
      case AppSnackbarType.success:
        return _SnackbarConfig(
          icon: Icons.check_circle_rounded,
          accentColor: const Color(0xFF2ECC71),
        );
      case AppSnackbarType.error:
        return _SnackbarConfig(
          icon: Icons.error_rounded,
          accentColor: const Color(0xFFE74C3C),
        );
      case AppSnackbarType.warning:
        return _SnackbarConfig(
          icon: Icons.warning_rounded,
          accentColor: const Color(0xFFF39C12),
        );
      case AppSnackbarType.info:
        return _SnackbarConfig(
          icon: Icons.info_rounded,
          accentColor: AppColors.primary,
        );
    }
  }
}

class _SnackbarConfig {
  final IconData icon;
  final Color accentColor;

  const _SnackbarConfig({required this.icon, required this.accentColor});
}

class _TopToast extends StatefulWidget {
  final String message;
  final _SnackbarConfig config;
  final String? actionLabel;
  final VoidCallback onAction;
  final VoidCallback onDismiss;

  const _TopToast({
    required this.message,
    required this.config,
    required this.onAction,
    required this.onDismiss,
    this.actionLabel,
  });

  @override
  State<_TopToast> createState() => _TopToastState();
}

class _TopToastState extends State<_TopToast>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slide;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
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
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: SlideTransition(
            position: _slide,
            child: FadeTransition(
              opacity: _fade,
              child: GestureDetector(
                onVerticalDragEnd: (details) {
                  if ((details.primaryVelocity ?? 0) < 0) {
                    widget.onDismiss();
                  }
                },
                child: _SnackbarContent(
                  message: widget.message,
                  config: widget.config,
                  actionLabel: widget.actionLabel,
                  onAction: widget.onAction,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SnackbarContent extends StatelessWidget {
  final String message;
  final _SnackbarConfig config;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _SnackbarContent({
    required this.message,
    required this.config,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      // color: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: config.accentColor,
          borderRadius: BorderRadius.circular(14),
          
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Container(
              //   width: 4,
              //   decoration: BoxDecoration(
              //     color: config.accentColor,
              //     borderRadius: const BorderRadius.horizontal(
              //       left: Radius.circular(14),
              //     ),
              //   ),
              // ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: config.accentColor,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          config.icon,
                          color: AppColors.textWhite,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          message,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            height: 1.3,
                          ),
                        ),
                      ),
                      if (actionLabel != null && onAction != null) ...[
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: onAction,
                          child: Text(
                            actionLabel!,
                            style: TextStyle(
                              color: config.accentColor,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
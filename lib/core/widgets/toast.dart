import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../constants/app_dimensions.dart';

OverlayEntry? _current;

void showToast(BuildContext context, String message) {
  _removeCurrent();
  final entry = OverlayEntry(
    builder: (context) => _Toast(message: message, onDone: _removeCurrent),
  );
  _current = entry;
  Overlay.of(context, rootOverlay: true).insert(entry);
}

void _removeCurrent() {
  final entry = _current;
  _current = null;
  if (entry != null && entry.mounted) entry.remove();
}

class _Toast extends StatefulWidget {
  const _Toast({required this.message, required this.onDone});

  final String message;
  final VoidCallback onDone;

  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  static const Duration _visibleFor = Duration(seconds: 2);

  late final AnimationController _opacity = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 200),
  );
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _opacity.forward();
    _timer = Timer(_visibleFor, () async {
      await _opacity.reverse();
      if (mounted) widget.onDone();
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _opacity.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Positioned(
      left: AppDimensions.spaceXl,
      right: AppDimensions.spaceXl,
      bottom:
          MediaQuery.viewPaddingOf(context).bottom + AppDimensions.toastOffset,
      child: IgnorePointer(
        child: FadeTransition(
          opacity: _opacity,
          child: Center(
            child: Semantics(
              liveRegion: true,
              child: Material(
                color: theme.colorScheme.inverseSurface,
                borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spaceLg,
                    vertical: AppDimensions.spaceMd,
                  ),
                  child: Text(
                    widget.message,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onInverseSurface,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

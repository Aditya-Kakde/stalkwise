import 'package:flutter/material.dart';

import 'package:stalkwise/core/app_theme.dart';

class AppSurface extends StatefulWidget {
  const AppSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppTheme.space16),
    this.onTap,
    this.highlighted = false,
    this.radius = AppTheme.radiusLarge,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool highlighted;
  final double radius;

  @override
  State<AppSurface> createState() => _AppSurfaceState();
}

class _AppSurfaceState extends State<AppSurface> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(widget.radius);
    if (widget.onTap == null) {
      return Container(
        padding: widget.padding,
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          gradient: AppTheme.surfaceGradient(highlighted: widget.highlighted),
          border: Border.all(color: Colors.white.withOpacity(0.07)),
          boxShadow: AppTheme.depthShadow(highlighted: widget.highlighted),
        ),
        child: widget.child,
      );
    }

    return AnimatedScale(
      scale: _pressed ? 0.988 : 1,
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _pressed ? 2 : 0, 0),
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          gradient: AppTheme.surfaceGradient(highlighted: widget.highlighted),
          border: Border.all(color: Colors.white.withOpacity(0.07)),
          boxShadow: AppTheme.depthShadow(highlighted: widget.highlighted),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: borderRadius,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: borderRadius,
            splashColor: AppTheme.primary.withOpacity(0.10),
            highlightColor: AppTheme.primary.withOpacity(0.04),
            onHighlightChanged: (value) {
              if (_pressed == value) {
                return;
              }
              setState(() => _pressed = value);
            },
            child: Padding(
              padding: widget.padding,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../core/constant/app_images.dart';

class ResponsiveContent extends StatelessWidget {
  const ResponsiveContent({
    super.key,
    required this.child,
    this.maxWidth = 1200,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

class ResponsiveAuthBackground extends StatelessWidget {
  const ResponsiveAuthBackground({
    super.key,
    required this.child,
    required this.maxWidth,
    this.breakpoint = 800,
  });

  final Widget child;
  final double maxWidth;
  final double breakpoint;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < breakpoint) return child;

        return Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(AppImages.farmerField, fit: BoxFit.cover),
            const ColoredBox(color: Color(0x52000000)),
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Material(
                    color: Colors.white,
                    elevation: 12,
                    borderRadius: BorderRadius.circular(20),
                    clipBehavior: Clip.antiAlias,
                    child: child,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

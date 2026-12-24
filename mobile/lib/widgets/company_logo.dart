import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class CompanyLogo extends StatelessWidget {
  final String url;
  final String initials;
  final double size;
  final double radius;
  final Color? background;
  final Color? foreground;

  const CompanyLogo({
    super.key,
    required this.url,
    this.initials = '',
    this.size = 64,
    this.radius = 16,
    this.background,
    this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    final bg = background ?? AppColors.gold;
    final fg = foreground ?? AppColors.navy;
    final fallback = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      color: bg,
      child: Text(
        initials.isEmpty ? 'D' : initials,
        style: AppFonts.display(size: size * 0.34, weight: FontWeight.w700, color: fg),
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: url.isEmpty
          ? fallback
          : Image.network(
              url,
              width: size,
              height: size,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.medium,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return SizedBox(
                  width: size,
                  height: size,
                  child: ColoredBox(
                    color: bg.withValues(alpha: 0.35),
                    child: Center(
                      child: SizedBox(
                        width: size * 0.32,
                        height: size * 0.32,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: fg,
                          value: progress.expectedTotalBytes != null
                              ? progress.cumulativeBytesLoaded / progress.expectedTotalBytes!
                              : null,
                        ),
                      ),
                    ),
                  ),
                );
              },
              errorBuilder: (_, __, ___) => fallback,
            ),
    );
  }
}

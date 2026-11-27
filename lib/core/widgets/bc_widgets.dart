import 'package:flutter/material.dart';
import '../theme/app_tokens.dart';

/// Custom Brand Shield + 'B' Emblem reused across Splash, Auth, and Headers
class BharatChatMark extends StatelessWidget {
  final double size;
  const BharatChatMark({super.key, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.28),
        gradient: BcTokens.brandGradient,
        boxShadow: [
          BoxShadow(
            color: context.bc.accent.withValues(alpha: 0.32),
            blurRadius: size * 0.35,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _BharatMarkPainter(),
      ),
    );
  }
}

class _BharatMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final shield = Path()
      ..moveTo(w * 0.5, h * 0.14)
      ..lineTo(w * 0.80, h * 0.26)
      ..lineTo(w * 0.80, h * 0.50)
      ..cubicTo(w * 0.80, h * 0.68, w * 0.66, h * 0.82, w * 0.5, h * 0.87)
      ..cubicTo(w * 0.34, h * 0.82, w * 0.20, h * 0.68, w * 0.20, h * 0.50)
      ..lineTo(w * 0.20, h * 0.26)
      ..close();

    canvas.drawPath(
      shield,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.18)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      shield,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.035,
    );

    // Subtle Saffron crest arc
    final crest = Path()
      ..moveTo(w * 0.38, h * 0.19)
      ..lineTo(w * 0.5, h * 0.14)
      ..lineTo(w * 0.62, h * 0.19);
    canvas.drawPath(
      crest,
      Paint()
        ..color = BcTokens.saffronAccent
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = w * 0.045,
    );

    // Geometric B inside shield
    final tp = TextPainter(
      text: TextSpan(
        text: 'B',
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: w * 0.44,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset((w - tp.width) / 2, (h - tp.height) / 2 + h * 0.02));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class BcPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool fullWidth;

  const BcPrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.fullWidth = true,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;
    return SizedBox(
      width: fullWidth ? double.infinity : null,
      height: 52,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: enabled ? BcTokens.accentGradient(context.bc.accent) : null,
          color: enabled ? null : context.bc.disabled,
          borderRadius: BorderRadius.circular(BcTokens.r16),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: context.bc.accent.withValues(alpha: 0.30),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: ElevatedButton(
          onPressed: enabled ? onPressed : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(BcTokens.r16),
            ),
          ),
          child: isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    if (icon != null) ...[
                      const SizedBox(width: 8),
                      Icon(icon, size: 18),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

class BcSecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool fullWidth;

  const BcSecondaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.fullWidth = true,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: fullWidth ? double.infinity : null,
      height: 50,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: context.bc.textPrimary,
          backgroundColor: context.bc.surface,
          side: BorderSide(color: context.bc.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(BcTokens.r16),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: context.bc.accent),
              const SizedBox(width: 8),
            ],
            Text(label, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class BcTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String label;
  final String hint;
  final IconData prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final int maxLines;

  const BcTextField({
    super.key,
    this.controller,
    required this.label,
    required this.hint,
    required this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.errorText,
    this.onChanged,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.tt.titleSmall),
        const SizedBox(height: BcTokens.s8),
        TextField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          onChanged: onChanged,
          maxLines: maxLines,
          style: context.tt.bodyLarge,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: context.tt.bodyMedium,
            errorText: errorText,
            filled: true,
            fillColor: context.bc.surface,
            prefixIcon: Icon(prefixIcon, size: 20, color: context.bc.textSecondary),
            suffixIcon: suffixIcon,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(BcTokens.r16),
              borderSide: BorderSide(color: context.bc.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(BcTokens.r16),
              borderSide: BorderSide(color: context.bc.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(BcTokens.r16),
              borderSide: BorderSide(color: context.bc.accent, width: 1.6),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(BcTokens.r16),
              borderSide: const BorderSide(color: BcTokens.error),
            ),
          ),
        ),
      ],
    );
  }
}

class BcSearchField extends StatelessWidget {
  final TextEditingController? controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final bool readOnly;

  const BcSearchField({
    super.key,
    this.controller,
    this.hint = 'Search conversations, people, messages...',
    this.onChanged,
    this.onTap,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      readOnly: readOnly,
      onTap: onTap,
      onChanged: onChanged,
      style: context.tt.bodyLarge,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: context.tt.bodyMedium,
        filled: true,
        fillColor: context.bc.surface,
        prefixIcon: Icon(Icons.search_rounded, color: context.bc.textSecondary, size: 21),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(BcTokens.rFull),
          borderSide: BorderSide(color: context.bc.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(BcTokens.rFull),
          borderSide: BorderSide(color: context.bc.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(BcTokens.rFull),
          borderSide: BorderSide(color: context.bc.accent, width: 1.5),
        ),
      ),
    );
  }
}

class BcAvatar extends StatelessWidget {
  final String name;
  final Color color;
  final double radius;
  final bool isOnline;
  final bool hasStatusRing;
  final bool statusViewed;
  final IconData? icon;

  const BcAvatar({
    super.key,
    required this.name,
    required this.color,
    this.radius = 24,
    this.isOnline = false,
    this.hasStatusRing = false,
    this.statusViewed = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final initials = name.trim().isEmpty
        ? 'B'
        : name.trim().split(' ').take(2).map((e) => e[0].toUpperCase()).join();

    Widget avatar = CircleAvatar(
      radius: radius,
      backgroundColor: color.withValues(alpha: 0.18),
      child: icon != null
          ? Icon(icon, color: color, size: radius * 0.95)
          : Text(
              initials,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w700,
                fontSize: radius * 0.72,
              ),
            ),
    );

    if (hasStatusRing) {
      avatar = Container(
        padding: const EdgeInsets.all(2.5),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: statusViewed ? null : BcTokens.accentGradient(context.bc.accent),
          border: statusViewed ? Border.all(color: context.bc.textSecondary.withValues(alpha: 0.4), width: 2) : null,
        ),
        child: Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(shape: BoxShape.circle, color: context.bc.bg),
          child: avatar,
        ),
      );
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        avatar,
        if (isOnline)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: radius * 0.48,
              height: radius * 0.48,
              decoration: BoxDecoration(
                color: BcTokens.success,
                shape: BoxShape.circle,
                border: Border.all(color: context.bc.bg, width: 2),
              ),
            ),
          ),
      ],
    );
  }
}

class BcSectionCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  const BcSectionCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.bc.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(BcTokens.r16),
        side: BorderSide(color: context.bc.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(BcTokens.r16),
        child: Padding(
          padding: padding ?? const EdgeInsets.all(BcTokens.s16),
          child: child,
        ),
      ),
    );
  }
}

class BcStateView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Color? color;
  final String? actionLabel;
  final VoidCallback? onAction;

  const BcStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.color,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? context.bc.accent;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(BcTokens.s32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: c.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(BcTokens.r20),
              ),
              child: Icon(icon, size: 32, color: c),
            ),
            const SizedBox(height: BcTokens.s16),
            Text(title, style: context.tt.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: BcTokens.s8),
            Text(message, style: context.tt.bodyMedium, textAlign: TextAlign.center),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: BcTokens.s24),
              BcPrimaryButton(label: actionLabel!, onPressed: onAction, fullWidth: false),
            ],
          ],
        ),
      ),
    );
  }
}

class BcLoadingSkeleton extends StatelessWidget {
  final int rows;
  const BcLoadingSkeleton({super.key, this.rows = 5});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(BcTokens.s16),
      itemCount: rows,
      separatorBuilder: (context, index) => const SizedBox(height: BcTokens.s12),
      itemBuilder: (context, index) {
        return Container(
          padding: const EdgeInsets.all(BcTokens.s12),
          decoration: BoxDecoration(
            color: context.bc.surface,
            borderRadius: BorderRadius.circular(BcTokens.r16),
            border: Border.all(color: context.bc.border),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: context.bc.elevated, shape: BoxShape.circle),
              ),
              const SizedBox(width: BcTokens.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(height: 12, width: 140, decoration: BoxDecoration(color: context.bc.elevated, borderRadius: BorderRadius.circular(6))),
                    const SizedBox(height: 8),
                    Container(height: 10, width: double.infinity, decoration: BoxDecoration(color: context.bc.elevated, borderRadius: BorderRadius.circular(6))),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class BcBannerNotice extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  final VoidCallback? onAction;
  final String? actionText;

  const BcBannerNotice({
    super.key,
    required this.icon,
    required this.text,
    required this.color,
    this.onAction,
    this.actionText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: BcTokens.s16, vertical: BcTokens.s8),
      padding: const EdgeInsets.symmetric(horizontal: BcTokens.s12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(BcTokens.r12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: context.tt.bodySmall?.copyWith(color: color, fontWeight: FontWeight.w600)),
          ),
          if (onAction != null && actionText != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
              child: Text(actionText!, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
            ),
        ],
      ),
    );
  }
}

/// Adaptive Max-Width Wrapper for Tablets / Desktop / TV
class BcResponsiveCenter extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  const BcResponsiveCenter({super.key, required this.child, this.maxWidth = 540});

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

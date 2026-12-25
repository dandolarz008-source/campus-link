import 'package:flutter/material.dart';

import '../design/tokens.dart';

/// Glass-style surface; tappable and keyboard-focusable when [onTap] is set.
class ClCard extends StatelessWidget {
  const ClCard({
    super.key,
    required this.child,
    this.onTap,
    this.selected = false,
  });
  final Widget child;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    selected: selected,
    child: AnimatedContainer(
      duration: ClMotion.base,
      curve: ClMotion.curve,
      decoration: BoxDecoration(
        color: ClColors.surface.withValues(alpha: .65),
        borderRadius: BorderRadius.circular(ClRadius.row),
        border: Border.all(color: selected ? ClColors.cyan : ClColors.line),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(ClRadius.row),
          child: Padding(
            padding: const EdgeInsets.all(ClSpace.lg),
            child: child,
          ),
        ),
      ),
    ),
  );
}

/// Title and subtitle row with an optional trailing widget.
class ClRow extends StatelessWidget {
  const ClRow(this.title, this.subtitle, {super.key, this.trailing});
  final String title, subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: ClType.body.copyWith(fontWeight: FontWeight.w600),
            ),
            Text(
              subtitle,
              style: ClType.caption.copyWith(color: ClColors.muted),
            ),
          ],
        ),
      ),
      if (trailing != null) ...[const SizedBox(width: ClSpace.sm), trailing!],
    ],
  );
}

/// Scrollable page with a mock-data banner, title and entrance animation.
class ClPage extends StatelessWidget {
  const ClPage({
    super.key,
    required this.title,
    required this.children,
    this.banner = 'MOCK DATA · UI preview, no VPN connection',
  });
  final String title;

  /// Warning above the title; null for screens that show only real data.
  final String? banner;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(20),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1040),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : ClMotion.base,
          curve: ClMotion.curve,
          builder: (_, t, child) => Opacity(
            opacity: t,
            child: Transform.translate(
              offset: Offset(0, 12 * (1 - t)),
              child: child,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (banner != null) ...[
                Text(
                  banner!,
                  style: ClType.caption.copyWith(
                    color: ClColors.warning,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: ClSpace.sm),
              ],
              Semantics(header: true, child: Text(title, style: ClType.title)),
              for (final c in children) ...[
                const SizedBox(height: ClSpace.md),
                c,
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

void notAvailable(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

import 'package:flutter/material.dart';

import '../app/theme/neo_theme.dart';

class NeoCard extends StatelessWidget {
  const NeoCard(
      {required this.child,
      this.color,
      this.padding = const EdgeInsets.all(NeoTokens.spacing),
      this.shadow = true,
      super.key});

  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final palette = NeoPalette.of(context);
    final radius = BorderRadius.circular(NeoTokens.radius);
    return Container(
      decoration: BoxDecoration(
        color: color ?? palette.surface,
        borderRadius: radius,
        border: Border.all(color: palette.border, width: NeoTokens.border),
        boxShadow: shadow
            ? [BoxShadow(color: palette.shadow, offset: NeoTokens.shadow)]
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Tactile button inspired by the reference's translated hard shadow.
/// Disabled/loading buttons remain visible but cannot trigger an action.
class NeoButton extends StatefulWidget {
  const NeoButton({required this.label, required this.onPressed, this.color,
    this.icon, this.loading = false, super.key});
  final String label;
  final VoidCallback? onPressed;
  final Color? color;
  final IconData? icon;
  final bool loading;

  @override
  State<NeoButton> createState() => _NeoButtonState();
}

class _NeoButtonState extends State<NeoButton> {
  bool _pressed = false;
  @override
  Widget build(BuildContext context) {
    final p = NeoPalette.of(context);
    final enabled = widget.onPressed != null && !widget.loading;
    final pressed = enabled && _pressed;
    return AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 90),
      transform: Matrix4.translationValues(pressed ? 3 : 0, pressed ? 3 : 0, 0),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(6),
        boxShadow: enabled && !pressed ? [BoxShadow(color: p.shadow, offset: const Offset(3, 3))] : null),
      child: Material(
        color: enabled ? (widget.color ?? p.primary) : p.mutedSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6), side: BorderSide(color: p.border, width: 2)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? widget.onPressed : null,
          onHighlightChanged: (value) => setState(() => _pressed = value),
          child: Semantics(button: true, enabled: enabled, child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
                if (widget.loading) ...[SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: p.text)), const SizedBox(width: 8)]
                else if (widget.icon != null) ...[Icon(widget.icon, color: p.text, size: 19), const SizedBox(width: 8)],
                Flexible(child: Text(widget.label, textAlign: TextAlign.center, style: TextStyle(color: p.text, fontWeight: FontWeight.w800))),
              ])),
          )),
        ),
      ),
    );
  }
}

class NeoSectionTitle extends StatelessWidget {
  const NeoSectionTitle(this.title, {this.trailing, super.key});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(children: [
        Container(width: 24, height: 12,
          decoration: BoxDecoration(color: NeoPalette.of(context).primary,
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: NeoPalette.of(context).border, width: 2))),
        const SizedBox(width: 8),
        Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleLarge)),
        if (trailing != null) trailing!,
      ]);
}

class NeoTag extends StatelessWidget {
  const NeoTag(this.label, {this.color, super.key});

  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final palette = NeoPalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
          color: color ?? palette.highlight,
          border: Border.all(color: palette.border, width: 2),
          borderRadius: BorderRadius.circular(99)),
      child: Text(label,
          style: TextStyle(
              color: palette.text, fontSize: 10, fontWeight: FontWeight.w900)),
    );
  }
}

class NeoProgressBar extends StatelessWidget {
  const NeoProgressBar({required this.progress, this.color, super.key});

  final double progress;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final palette = NeoPalette.of(context);
    final reduced = MediaQuery.disableAnimationsOf(context);
    final value = progress.isFinite ? progress.clamp(0, 1).toDouble() : 0.0;
    return Semantics(
      label: 'Progres',
      value: '${(value * 100).round()} persen',
      child: ClipRRect(
      borderRadius: BorderRadius.circular(5),
      child: SizedBox(
        height: 16,
        child: LayoutBuilder(builder: (context, constraints) => Stack(children: [
          Positioned.fill(child: ColoredBox(color: palette.mutedSurface)),
          AnimatedContainer(
            duration: reduced ? Duration.zero : const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            width: constraints.maxWidth * value,
            decoration: BoxDecoration(color: color ?? palette.primary),
          ),
          Positioned.fill(child: IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(border: Border.all(color: palette.border, width: 2), borderRadius: BorderRadius.circular(5))))),
        ])),
      ),
      ),
    );
  }
}

/// A consistent, accessible loading state for data-backed sections.
class NeoLoadingState extends StatelessWidget {
  const NeoLoadingState({this.message = 'Memuat data…', super.key});
  final String message;

  @override
  Widget build(BuildContext context) => NeoCard(
    child: Semantics(
      liveRegion: true,
      label: message,
      child: ExcludeSemantics(child: Padding(
        padding: const EdgeInsets.symmetric(vertical: NeoTokens.space24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const CircularProgressIndicator(),
          const SizedBox(height: NeoTokens.space12),
          Text(message, style: Theme.of(context).textTheme.bodyMedium),
        ]),
      )),
    ),
  );
}

/// Search uses the same input theme as forms and keeps the label visible.
class NeoSearchField extends StatelessWidget {
  const NeoSearchField({required this.onChanged, this.label = 'Cari', super.key});
  final ValueChanged<String> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) => TextField(
    onChanged: onChanged,
    textInputAction: TextInputAction.search,
    decoration: InputDecoration(prefixIcon: const Icon(Icons.search), labelText: label),
  );
}

class NeoActionButton extends StatefulWidget {
  const NeoActionButton({required this.icon, required this.label, required this.onPressed, this.color, super.key});
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final Color? color;
  @override
  State<NeoActionButton> createState() => _NeoActionButtonState();
}

class _NeoActionButtonState extends State<NeoActionButton> {
  bool _pressed = false;
  @override
  Widget build(BuildContext context) {
    final palette = NeoPalette.of(context);
    final duration = MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 90);
    return AnimatedContainer(
      duration: duration,
      transform: Matrix4.translationValues(_pressed ? 2 : 0, _pressed ? 2 : 0, 0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        boxShadow: _pressed ? [] : [BoxShadow(color: palette.shadow, offset: const Offset(3, 3))],
      ),
      child: Material(
        color: widget.color ?? palette.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: palette.border, width: 2)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onPressed,
          onHighlightChanged: (value) => setState(() => _pressed = value),
          child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 13),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: palette.primary, borderRadius: BorderRadius.circular(8), border: Border.all(color: palette.border, width: 2)),
                child: Icon(widget.icon, color: palette.text, size: 21)),
              const SizedBox(height: 7),
              Text(widget.label, textAlign: TextAlign.center, maxLines: 1,
                style: TextStyle(color: palette.text, fontSize: 10, fontWeight: FontWeight.w800)),
            ])),
        ),
      ),
    );
  }
}

class NeoErrorCard extends StatelessWidget {
  const NeoErrorCard({required this.onRetry, this.message = 'Data gagal dimuat.', super.key});
  final VoidCallback onRetry;
  final String message;
  @override
  Widget build(BuildContext context) => NeoCard(
        color: NeoPalette.of(context).secondary,
        child: Row(children: [
          Expanded(
              child: Text(message,
                  style: const TextStyle(
                      color: Color(0xFF171717), fontWeight: FontWeight.w800))),
          IconButton(
              tooltip: 'Coba lagi',
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, color: Color(0xFF171717))),
        ]),
      );
}

/// A compact ring for progress; the semantic label keeps the value accessible.
class NeoProgressRing extends StatelessWidget {
  const NeoProgressRing({required this.progress, this.size = 74, this.color, this.label, super.key});
  final double progress, size;
  final Color? color;
  final String? label;
  @override
  Widget build(BuildContext context) {
    final palette = NeoPalette.of(context);
    return Semantics(label: label ?? 'Progres ${(progress.clamp(0, 1) * 100).round()} persen',
      child: SizedBox(width: size, height: size, child: Stack(alignment: Alignment.center, children: [
        SizedBox.expand(child: CircularProgressIndicator(value: progress.clamp(0, 1).toDouble(),
          strokeWidth: 7, strokeCap: StrokeCap.round,
          backgroundColor: palette.text.withValues(alpha: .12), color: color ?? palette.text)),
        Text('${(progress.clamp(0, 1) * 100).round()}%', style: Theme.of(context).textTheme.titleMedium),
      ])),
    );
  }
}

/// Fixed, decorative background shared by every transparent Scaffold.
class NeoGridBackground extends StatelessWidget {
  const NeoGridBackground({required this.child, super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final p = NeoPalette.of(context);
    return ColoredBox(color: p.background, child: Stack(fit: StackFit.expand, children: [
      RepaintBoundary(child: CustomPaint(painter: _GridPainter(p.mutedSurface))),
      child,
    ]));
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color..strokeWidth = 0.7;
    const spacing = 28.0;
    for (var x = 0.0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }
  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) => oldDelegate.color != color;
}

class NeoIconButton extends StatelessWidget {
  const NeoIconButton({required this.icon, required this.tooltip, required this.onPressed, this.color, super.key});
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    final p = NeoPalette.of(context);
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: 21),
      style: IconButton.styleFrom(
        minimumSize: const Size(48, 48),
        backgroundColor: color ?? p.secondary,
        foregroundColor: p.text,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9), side: BorderSide(color: p.border, width: 2.5)),
      ),
    );
  }
}

/// A native AppBar wrapper; back/navigation actions remain real callbacks.
class NeoHeader extends StatelessWidget implements PreferredSizeWidget {
  const NeoHeader({required this.title, this.leading, this.actions = const [], super.key});
  final String title;
  final Widget? leading;
  final List<Widget> actions;
  @override
  Size get preferredSize => const Size.fromHeight(64);
  @override
  Widget build(BuildContext context) => AppBar(
    toolbarHeight: 64, centerTitle: true, leadingWidth: 60,
    leading: leading == null ? null : Padding(padding: const EdgeInsets.only(left: 8, top: 8, bottom: 8), child: leading),
    title: FittedBox(fit: BoxFit.scaleDown, child: Text(title, maxLines: 1)),
    actions: [for (final action in actions) Padding(padding: const EdgeInsets.only(right: 5, top: 8, bottom: 8), child: action)],
  );
}

class NeoEmptyState extends StatelessWidget {
  const NeoEmptyState({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
    super.key,
  });
  final IconData icon;
  final String title, message, actionLabel;
  final VoidCallback onAction;
  @override
  Widget build(BuildContext context) {
    final palette = NeoPalette.of(context);
    return NeoCard(
      color: palette.highlight,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 34, color: const Color(0xFF171717)),
        const SizedBox(height: 12),
        Text(title,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(color: const Color(0xFF171717))),
        const SizedBox(height: 7),
        Text(message, style: const TextStyle(color: Color(0xFF171717))),
        const SizedBox(height: 15),
        FilledButton.icon(
            onPressed: onAction,
            icon: const Icon(Icons.add),
            label: Text(actionLabel)),
      ]),
    );
  }
}

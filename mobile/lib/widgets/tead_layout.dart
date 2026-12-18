import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_theme.dart';
import 'tead_icons.dart';
import 'top_bar.dart';

/// Ихэнх дэлгэцийн бүтэц: Top bar + гүйлгэдэг агуулга + доод товчнууд (Figma: Status / Main container / Bottombar).
class TeadPage extends StatelessWidget {
  const TeadPage({
    super.key,
    this.title,
    required this.children,
    this.bottom,
    this.header,
    this.gap = 16,
    this.padding = const EdgeInsets.all(16),
    this.showBack = true,
    this.showTopBar = true,
    this.actions,
    this.center = false,
    this.background,
  });

  /// null бол Top bar харагдахгүй
  final String? title;
  final List<Widget> children;

  /// Доод хэсэгт тогтсон товчнууд (Bottombar)
  final List<Widget>? bottom;

  /// Top bar-ын доор, гүйлгэхгүй хэсэг (Progress г.м.)
  final Widget? header;
  final double gap;
  final EdgeInsetsGeometry padding;
  final bool showBack;
  final bool showTopBar;
  final List<Widget>? actions;

  /// Агуулгыг голлуулах (амжилттай, алдааны дэлгэц)
  final bool center;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) items.add(SizedBox(height: gap));
      items.add(children[i]);
    }
    return Scaffold(
      backgroundColor: background,
      appBar: showTopBar && title != null && header == null ? TopBar(title: title!, showBack: showBack, actions: actions) : null,
      body: SafeArea(
        bottom: bottom == null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (header != null) header!,
            Expanded(
              child: center
                  ? LayoutBuilder(
                      builder: (context, box) => SingleChildScrollView(
                        padding: padding,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minHeight: box.maxHeight - padding.vertical),
                          child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.stretch, children: items),
                        ),
                      ),
                    )
                  : ListView(padding: padding, children: items),
            ),
          ],
        ),
      ),
      bottomNavigationBar: bottom == null ? null : BottomActions(children: bottom!),
    );
  }
}

/// Доод тогтсон товчнууд (Figma: Bottombar). 10px зайтай.
class BottomActions extends StatelessWidget {
  const BottomActions({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(height: 10), children[i]],
          ],
        ),
      ),
    );
  }
}

/// Гарчиг + тайлбар (Figma: Heading - H2 + Body/Medium)
class PageHeading extends StatelessWidget {
  const PageHeading({super.key, required this.title, this.subtitle, this.center = false});

  final String title;
  final String? subtitle;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final align = center ? TextAlign.center : TextAlign.start;
    return Semantics(
      header: true,
      child: Column(
        crossAxisAlignment: center ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: [
          Text(title, textAlign: align, style: TeadText.headingH2.copyWith(color: c.textPrimary)),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(subtitle!, textAlign: align, style: TeadText.bodyMedium.copyWith(color: c.textSecondary)),
          ],
        ],
      ),
    );
  }
}

/// Амжилттай / мэдээллийн дэлгэц: том икон + гарчиг + тайлбар + доод товчнууд
/// (2.11d, 3.11, 3.15, 3.18, 4.7b, 5.3c г.м.)
class ResultPage extends StatelessWidget {
  const ResultPage({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.children = const [],
    required this.actions,
    this.iconColor,
    this.iconBackground,
  });

  final IconData icon;
  final String title;
  final String? subtitle;

  /// Гарчгийн доорх нэмэлт агуулга (захиалгын хураангуй г.м.)
  final List<Widget> children;
  final List<Widget> actions;
  final Color? iconColor;
  final Color? iconBackground;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return TeadPage(
      showTopBar: false,
      padding: const EdgeInsets.fromLTRB(16, 40, 16, 16),
      children: [
        Center(
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(color: iconBackground ?? c.bgBrandSubtle, shape: BoxShape.circle),
            child: Icon(icon, size: 40, color: iconColor ?? c.iconBrand),
          ),
        ),
        PageHeading(title: title, subtitle: subtitle, center: true),
        ...children,
      ],
      bottom: actions,
    );
  }
}

/// Онбординг/алхамт урсгалын дээд талын явц + "Алгасах" (OB.2-OB.5)
class ProgressHeader extends StatelessWidget {
  const ProgressHeader({super.key, required this.value, this.skipLabel, this.onSkip});

  final double value;
  final String? skipLabel;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final canPop = ModalRoute.of(context)?.impliesAppBarDismissal ?? false;
    final parent = canPop ? null : parentPath(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: canPop || parent != null
                ? IconButton(
                    onPressed: () => canPop ? Navigator.maybePop(context) : context.go(parent!),
                    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                    icon: Icon(TeadIcons.arrowLeft, color: c.textSecondary),
                  )
                : const SizedBox(height: 40),
          ),
        ),
        Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      child: Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(TeadSize.radiusFull),
              child: LinearProgressIndicator(value: value, minHeight: 8, color: c.bgBrand, backgroundColor: c.bgMuted),
            ),
          ),
          if (skipLabel != null) ...[
            const SizedBox(width: 16),
            TextButton(
              onPressed: onSkip,
              style: TextButton.styleFrom(minimumSize: const Size(32, 32), padding: const EdgeInsets.symmetric(horizontal: 4), tapTargetSize: MaterialTapTargetSize.shrinkWrap),
              child: Text(skipLabel!, style: TeadText.labelMedium.copyWith(color: c.textBrand)),
            ),
          ],
        ],
      ),
        ),
      ],
    );
  }
}

/// Tead Avatar (Figma: Avatar) - нэрийн эхний үсэг
class TeadAvatar extends StatelessWidget {
  const TeadAvatar({super.key, required this.initials, this.size = 40, this.icon});

  final String initials;
  final double size;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    // Нэргүй бол хоосон дугуй биш, хүний дүрс харуулна
    final icon = this.icon ?? (initials.trim().isEmpty ? TeadIcons.user : null);
    final c = context.colors;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: icon != null ? c.bgSubtle : c.bgBrandSubtle, shape: BoxShape.circle, border: Border.all(color: c.borderSubtle)),
      child: icon != null
          ? Icon(icon, size: size * 0.45, color: c.iconSecondary)
          : Text(
              initials,
              style: (size >= 64
                      ? TeadText.headingH3
                      : size >= 56
                          ? TeadText.headingH4
                          : size >= 48
                              ? TeadText.labelLarge
                              : size >= 40
                                  ? TeadText.labelMedium
                                  : TeadText.labelSmall)
                  .copyWith(color: c.textBrand),
            ),
    );
  }
}

/// Tead App header (Figma: App header / Profile button) - нүүрний дээд мөр
class AppHeader extends StatelessWidget {
  const AppHeader({super.key, required this.initials, required this.onMenu, required this.onBell, this.signInLabel, this.onSignIn, this.unread = false});

  final String initials;
  final VoidCallback onMenu;
  final VoidCallback onBell;

  /// Зочин үед "Нэвтрэх" товч
  final String? signInLabel;
  final VoidCallback? onSignIn;
  final bool unread;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        Semantics(
          button: true,
          label: 'Menu',
          child: Material(
            color: c.bgSubtle,
            shape: const StadiumBorder(),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: onMenu,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(TeadIcons.menu, size: 20, color: c.iconPrimary),
                    const SizedBox(width: 10),
                    TeadAvatar(initials: initials, icon: initials.isEmpty ? TeadIcons.user : null),
                  ],
                ),
              ),
            ),
          ),
        ),
        const Spacer(),
        if (signInLabel != null) ...[
          OutlinedButton(
            onPressed: onSignIn,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(48, 36),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              backgroundColor: c.bgSurface,
              side: BorderSide(color: c.borderStrong),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(TeadSize.radiusButton)),
            ),
            child: Text(signInLabel!, style: TeadText.buttonSmall.copyWith(color: c.textSecondary)),
          ),
          const SizedBox(width: 8),
        ],
        Material(
          color: c.bgSubtle,
          shape: const CircleBorder(),
          child: IconButton(
            onPressed: onBell,
            tooltip: 'Notifications',
            style: IconButton.styleFrom(shape: const CircleBorder()),
            icon: Badge(isLabelVisible: unread, backgroundColor: c.bgError, smallSize: 8, child: Icon(TeadIcons.bell, size: 22, color: c.iconPrimary)),
          ),
        ),
      ],
    );
  }
}

/// Tead Coach mark (Figma: Coach mark) - 0.4, 0.5 заавар
class CoachMark extends StatelessWidget {
  const CoachMark({
    super.key,
    required this.title,
    required this.body,
    required this.step,
    required this.gotItLabel,
    required this.onGotIt,
    this.skipLabel,
    this.onSkip,
    this.arrowRight,
    this.arrowSideBottom,
  });

  /// Баруун тийш заасан сум: картын баруун ирмэг дээр, доод талаас хэдэн px өндөрт (сумын төв). null бол байхгүй.
  final double? arrowSideBottom;

  /// Доош заасан сум: картын баруун ирмэгээс хэдэн px зайд (заасан товч руу). null бол сумгүй.
  final double? arrowRight;

  final String title;
  final String body;
  final String step;
  final String gotItLabel;
  final VoidCallback onGotIt;
  final String? skipLabel;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    const tail = 12.0;
    final side = arrowSideBottom != null;
    final down = !side && arrowRight != null;
    final card = CustomPaint(
      // Карт ба сум нэг дүрс болж зурагдана: заагаад салсан мэт харагдахгүй
      painter: _BubblePainter(
        color: c.bgInverse,
        radius: TeadSize.radiusCard,
        tail: tail,
        downRight: down ? arrowRight : null,
        sideBottom: side ? arrowSideBottom : null,
      ),
      child: Container(
        width: 296 + (side ? tail : 0),
        padding: EdgeInsets.fromLTRB(20, 20, 20 + (side ? tail : 0), 20 + (down ? tail : 0)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TeadText.headingH4.copyWith(color: c.textInverse)),
            const SizedBox(height: 12),
            Text(body, style: TeadText.bodyMedium.copyWith(color: c.textInverse)),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(step, style: TeadText.caption.copyWith(color: c.textInverse)),
                const Spacer(),
                if (skipLabel != null)
                  TextButton(onPressed: onSkip, child: Text(skipLabel!, style: TeadText.buttonSmall.copyWith(color: c.textInverse))),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: onGotIt,
                  style: FilledButton.styleFrom(
                    backgroundColor: c.bgSurface,
                    foregroundColor: c.textPrimary,
                    minimumSize: const Size(48, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(TeadSize.radiusButton)),
                  ),
                  child: Text(gotItLabel, style: TeadText.buttonSmall),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    return Semantics(liveRegion: true, child: card);
  }
}

/// Coach mark-ийн дэвсгэр: бөөрөнхий тэгш өнцөгт + сум, нэг path-аар
class _BubblePainter extends CustomPainter {
  const _BubblePainter({required this.color, required this.radius, required this.tail, this.downRight, this.sideBottom});

  final Color color;
  final double radius;
  final double tail;
  final double? downRight;
  final double? sideBottom;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width - (sideBottom != null ? tail : 0);
    final h = size.height - (downRight != null ? tail : 0);
    var path = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, w, h), Radius.circular(radius)));
    if (downRight != null) {
      // Сумын төв: баруун ирмэгээс downRight + 12
      final cx = (w - downRight! - 12).clamp(radius + 12, w - radius - 12).toDouble();
      path = Path.combine(
        PathOperation.union,
        path,
        Path()
          ..moveTo(cx - 12, h - 1)
          ..lineTo(cx + 12, h - 1)
          ..lineTo(cx, h + tail)
          ..close(),
      );
    }
    if (sideBottom != null) {
      final cy = (h - sideBottom!).clamp(radius + 12, h - radius - 12).toDouble();
      path = Path.combine(
        PathOperation.union,
        path,
        Path()
          ..moveTo(w - 1, cy - 12)
          ..lineTo(w + tail, cy)
          ..lineTo(w - 1, cy + 12)
          ..close(),
      );
    }
    canvas.drawPath(path, Paint()..color = color..isAntiAlias = true);
  }

  @override
  bool shouldRepaint(_BubblePainter old) =>
      old.color != color || old.downRight != downRight || old.sideBottom != sideBottom || old.radius != radius;
}

/// Tead Listen button (Figma: Listen button) - "Сонсох"
class ListenButton extends StatelessWidget {
  const ListenButton({super.key, required this.label, required this.onTap, this.playing = false});

  final String label;
  final VoidCallback onTap;
  final bool playing;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Align(
      alignment: Alignment.centerLeft,
      child: Material(
        color: playing ? c.bgBrandSubtle : c.bgSubtle,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(playing ? Icons.stop_circle_outlined : TeadIcons.volume, size: 20, color: playing ? c.iconBrand : c.iconSecondary),
                const SizedBox(width: 6),
                Text(label, style: TeadText.labelMedium.copyWith(color: playing ? c.textBrand : c.textSecondary)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tead Chat message / AI (Figma: Chat message / AI). [text] null бол "бичиж байна…"
class AiMessage extends StatelessWidget {
  const AiMessage({super.key, this.text, this.time, this.typingLabel, this.fromUser = false});

  final String? text;
  final String? time;
  final String? typingLabel;

  /// Хэрэглэгчийн мессеж бол баруун талд brand өнгөөр
  final bool fromUser;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bubble = Container(
      constraints: const BoxConstraints(maxWidth: 280),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: fromUser ? c.bgBrand : c.bgSurface,
        border: fromUser ? null : Border.all(color: c.borderSubtle),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(fromUser ? 16 : 4),
          topRight: Radius.circular(fromUser ? 4 : 16),
          bottomLeft: const Radius.circular(16),
          bottomRight: const Radius.circular(16),
        ),
      ),
      child: text != null
          ? Text(text!, style: TeadText.bodyMedium.copyWith(color: fromUser ? c.textOnBrand : c.textPrimary))
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox.square(dimension: 14, child: CircularProgressIndicator(strokeWidth: 2, color: c.iconSecondary)),
                const SizedBox(width: 8),
                Text(typingLabel ?? '…', style: TeadText.bodySmall.copyWith(color: c.textSecondary)),
              ],
            ),
    );
    final content = Column(
      crossAxisAlignment: fromUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        bubble,
        if (time != null) ...[const SizedBox(height: 4), Text(time!, style: TeadText.caption.copyWith(color: c.textTertiary))],
      ],
    );
    if (fromUser) return Align(alignment: Alignment.centerRight, child: content);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconCircle32(icon: TeadIcons.assistant),
        const SizedBox(width: 8),
        Flexible(child: content),
      ],
    );
  }
}

/// 32px brand-subtle дугуй икон (AI avatar)
class IconCircle32 extends StatelessWidget {
  const IconCircle32({super.key, required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(color: c.bgBrandSubtle, shape: BoxShape.circle),
      child: Icon(icon, size: 16, color: c.iconBrand),
    );
  }
}

/// Tead AI question progress (Figma: AI question progress) - "Асуулт 3/7"
class AiQuestionProgress extends StatelessWidget {
  const AiQuestionProgress({super.key, required this.label, required this.hint, required this.current, required this.total});

  final String label;
  final String hint;
  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: '$label. $hint',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(label, style: TeadText.labelMedium.copyWith(color: c.textPrimary))),
                Text(hint, style: TeadText.caption.copyWith(color: c.textSecondary)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (var i = 0; i < total; i++) ...[
                  if (i > 0) const SizedBox(width: 4),
                  Expanded(
                    child: Container(height: 6, decoration: BoxDecoration(color: i < current ? c.bgBrand : c.urgencyTrack, borderRadius: BorderRadius.circular(3))),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Tead Bottom sheet. Жишээ:
Future<T?> showTeadSheet<T>(BuildContext context, {String? title, required List<Widget> children}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    showDragHandle: false,
    useSafeArea: true,
    backgroundColor: context.colors.bgSurface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(TeadSize.radiusSheet))),
    builder: (context) {
      final c = context.colors;
      // Гар (keyboard) гарахад агуулга гүйлгэгдэнэ, доор нь overflow гарахгүй
      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 32 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHandle(),
            if (title != null) ...[
              Row(
                children: [
                  Expanded(child: Text(title, style: TeadText.headingH4.copyWith(color: c.textPrimary))),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    style: IconButton.styleFrom(fixedSize: const Size(36, 36), minimumSize: const Size(36, 36)),
                    icon: Icon(TeadIcons.x, color: c.iconSecondary),
                    tooltip: 'Close',
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
            for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(height: 16), children[i]],
          ],
        ),
      );
    },
  );
}

/// Bottom sheet-ийн дээд бариул (Figma: Handle 36x4, дээрээс 8, доороос 16)
class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 16),
      child: Center(
        child: Container(width: 36, height: 4, decoration: BoxDecoration(color: context.colors.bgMuted, borderRadius: BorderRadius.circular(TeadSize.radiusFull))),
      ),
    );
  }
}

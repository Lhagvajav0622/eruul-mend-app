import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/config.dart';
import '../core/i18n/strings.dart';
import '../core/theme/app_theme.dart';
import 'tead_button.dart';
import 'tead_layout.dart';

/// 103 руу шууд залгах (Emergency banner, 2.9 г.м.)
Future<void> call103() => launchUrl(Uri(scheme: 'tel', path: emergencyNumber));

/// Нэг дарахад баталгаажуулах цонх гаргаад 103 руу залгана. Залгасан бол true.
Future<bool> confirmCall103(BuildContext context) async {
  final ok = await showTeadSheet<bool>(
    context,
    title: context.t('call_103_confirm'),
    children: [
      Builder(builder: (c) => Text(c.t('call_103_confirm_body'), style: TeadText.bodyLarge.copyWith(color: c.colors.textSecondary))),
      const SizedBox(height: 16),
      Builder(builder: (c) => TeadButton(label: c.t('call_103'), type: TeadButtonType.destructive, onPressed: () => Navigator.pop(c, true))),
      const SizedBox(height: 8),
      Builder(builder: (c) => TeadButton(label: c.t('close'), type: TeadButtonType.secondary, onPressed: () => Navigator.pop(c, false))),
    ],
  );
  if (ok != true) return false;
  HapticFeedback.heavyImpact();
  await call103();
  return true;
}

/// 103 swipe handle - баруун доод ирмэгт хагас дугуй. Зүүн тийш чирж 103 руу залгана.
/// Чирэх хэцүү хүнд: нэг дарахад баталгаажуулах цонх гарна. Screen reader-т давхар товшилтоор залгах action-тай.
class SosHandle extends StatefulWidget {
  const SosHandle({super.key, this.onCall});

  /// Залгасны дараа (1.6 дэлгэц рүү шилжих гэх мэт)
  final VoidCallback? onCall;

  @override
  State<SosHandle> createState() => _SosHandleState();
}

class _SosHandleState extends State<SosHandle> {
  static const _collapsed = 48.0;
  static const _full = 300.0;
  double _drag = 0;

  bool get _ready => _drag > _full * 0.8;

  Future<void> _call() async {
    HapticFeedback.heavyImpact();
    await launchUrl(Uri(scheme: 'tel', path: emergencyNumber));
    widget.onCall?.call();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final width = (_collapsed + _drag).clamp(_collapsed, _full);
    final open = width > 120;

    return Semantics(
      button: true,
      label: '103 руу залгах',
      hint: 'Давхар товшиж залгана',
      onTap: _call,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () async {
          if (await confirmCall103(context)) widget.onCall?.call();
        },
        onHorizontalDragUpdate: (d) => setState(() => _drag = (_drag - d.delta.dx).clamp(0, _full)),
        onHorizontalDragEnd: (_) {
          if (_ready) _call();
          setState(() => _drag = 0);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: width,
          height: open ? 72 : 96,
          padding: const EdgeInsets.only(left: 8),
          decoration: BoxDecoration(
            color: c.bgError,
            borderRadius: const BorderRadius.horizontal(left: Radius.circular(48)),
          ),
          clipBehavior: Clip.hardEdge,
          // Хөдөлгөөний үеэр бодит өргөнөөр нь шийднэ, тэгэхгүй бол агшин зуур overflow гарна
          child: LayoutBuilder(
            builder: (context, box) => open && box.maxWidth >= 110
                ? Row(
                    children: [
                      CircleAvatar(radius: 28, backgroundColor: Colors.white, child: Icon(Icons.phone, color: c.iconError)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _ready ? 'Тавихад 103 руу залгана' : '← Чирээд 103 руу залгах',
                          style: TeadText.labelLarge.copyWith(color: c.textOnBrand),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  )
                : Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.phone, color: c.iconOnBrand, size: 20),
                        Text('103', style: TeadText.labelXSmall.copyWith(color: c.textOnBrand)),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

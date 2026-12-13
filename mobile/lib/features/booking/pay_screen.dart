import 'dart:async';
import 'dart:math';

import '../../ui.dart';
import '../states/payment_failed_view.dart';

/// 3.10 Төлбөр (QPay) — Khuyagaa
/// «Төлбөр шалгах» дарахад захиалга үүсгэнэ (жинхэнэ QPay холболт дараа). Алдаа гарвал 6.3.
class PayScreen extends StatefulWidget {
  const PayScreen({super.key});

  @override
  State<PayScreen> createState() => _PayScreenState();
}

class _PayScreenState extends State<PayScreen> {
  Timer? _timer;
  int _left = 9 * 60 + 42; // цаг барьж байх хугацаа (сек)
  bool _loading = false;
  bool _failed = false;
  String? _bank;

  BookingDraft get _draft => BookingDraft.instance;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_left <= 1) t.cancel();
      if (mounted) setState(() => _left--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _check() async {
    final d = _draft.doctor!;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      _draft.created = await AppScope.read(context).api.book(
            doctorId: d.id,
            startsAt: _draft.slot!.startsAt,
            reason: _draft.reasonText.isEmpty ? null : _draft.reasonText,
            familyMemberId: _draft.member?.id,
            assessmentId: _draft.assessmentId,
          );
      if (mounted) context.go('/book/done');
    } catch (_) {
      setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final d = _draft.doctor;
    final slot = _draft.slot;
    if (d == null || slot == null) {
      return TeadPage(title: context.t('payment'), children: [TeadButton(label: context.t('choose_doctor'), onPressed: () => context.go('/book'))]);
    }
    if (_failed) {
      return TeadPage(
        title: context.t('payment'),
        children: [PaymentFailedView(onRetry: _check, onOtherBank: () => setState(() => _failed = false))],
      );
    }
    final mmss = '${two(_left ~/ 60)}:${two(_left % 60)}';
    return TeadPage(
      title: context.t('payment'),
      children: [
        TeadStepper(steps: [context.t('doctor'), context.t('visits_2'), context.t('review'), context.t('payment')], current: 4),
        TeadCard(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.t('amount_due'), style: TeadText.bodySmall.copyWith(color: c.textSecondary)),
                    Text(money(d.fee), style: TeadText.headingH2.copyWith(color: c.textPrimary)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(d.name, style: TeadText.bodySmallSemibold.copyWith(color: c.textPrimary)),
                  Text(context.slotLabel(slot.startsAt), style: TeadText.caption.copyWith(color: c.textSecondary)),
                ],
              ),
            ],
          ),
        ),
        SectionHeader(title: context.t('pay_with_qpay')),
        TeadCard(
          child: Column(
            children: [
              Semantics(label: 'QR', child: SizedBox.square(dimension: 160, child: CustomPaint(painter: _QrPainter(c.textPrimary)))),
              const SizedBox(height: 12),
              Text(context.t('scan_the_qr_code_with_your_bank_app'), textAlign: TextAlign.center, style: TeadText.caption.copyWith(color: c.textSecondary)),
            ],
          ),
        ),
        SectionHeader(title: context.t('bank_app')),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final b in [context.t('khan_bank'), context.t('golomt'), 'TokiPay', 'SocialPay', context.t('other')])
              TeadTag(label: b, selected: _bank == b, onTap: () => setState(() => _bank = b)),
          ],
        ),
        NoteRow(icon: TeadIcons.clock, text: context.tr('your_slot_is_held_for_09_42', {'09:42': mmss})),
      ],
      bottom: [TeadButton(label: context.t('check_payment'), loading: _loading, onPressed: _check)],
    );
  }
}

/// QR кодын жишээ зураг (жинхэнэ QR-ийг QPay API-аас авна)
class _QrPainter extends CustomPainter {
  _QrPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const n = 25;
    final cell = size.width / n;
    final p = Paint()..color = color;
    final rnd = Random(7);
    bool finder(int x, int y) {
      bool box(int ox, int oy) {
        final dx = x - ox, dy = y - oy;
        if (dx < 0 || dy < 0 || dx > 6 || dy > 6) return false;
        return dx == 0 || dy == 0 || dx == 6 || dy == 6 || (dx >= 2 && dx <= 4 && dy >= 2 && dy <= 4);
      }

      return box(0, 0) || box(n - 7, 0) || box(0, n - 7);
    }

    bool inFinderArea(int x, int y) => (x < 8 && y < 8) || (x >= n - 8 && y < 8) || (x < 8 && y >= n - 8);
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        final on = inFinderArea(x, y) ? finder(x, y) : rnd.nextBool();
        if (on) canvas.drawRect(Rect.fromLTWH(x * cell, y * cell, cell, cell), p);
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.color != color;
}

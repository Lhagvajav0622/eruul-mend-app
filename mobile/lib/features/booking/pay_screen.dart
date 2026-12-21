import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../ui.dart';
import '../states/payment_failed_view.dart';

/// 3.10 Төлбөр (QPay) - Khuyagaa
/// Номхон, Дугтуйн төлбөртэй ижил зарчим:
///  - захиалга үүсгээд (цаг 10 минут баригдана) QPay нэхэмжлэл авна
///  - утсан дээр QR уншуулах боломжгүй тул банкны апп-ууд эхэнд, QR нь доор нээгддэг хэсэгт
///  - 3 секунд тутамд төлбөрийг backend-ээр (QPay-ээс) шалгана, орж ирмэгц автоматаар баталгаажна
class PayScreen extends StatefulWidget {
  const PayScreen({super.key});

  @override
  State<PayScreen> createState() => _PayScreenState();
}

enum _Stage { loading, waiting, paid, expired, failed, slotTaken }

class _PayScreenState extends State<PayScreen> {
  _Stage _stage = _Stage.loading;
  PaymentInfo? _info;
  Timer? _tick;
  Timer? _poll;
  Duration _left = Duration.zero;
  bool _checking = false;

  /// Товч дээр эргэлдэх дүрс зөвхөн хэрэглэгч дарсан үед (3 секунд тутмын шалгалтад биш)
  bool _busy = false;
  bool _showQr = false;

  /// Хуудас дахин ачаалагдсан үед (банкны аппаас буцах г.м.) захиалгыг серверээс сэргээж байна
  bool _restoring = BookingDraft.instance.doctor == null;
  String? _error;

  BookingDraft get _draft => BookingDraft.instance;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void dispose() {
    _tick?.cancel();
    _poll?.cancel();
    super.dispose();
  }

  /// Санах ойд байсан захиалгын мэдээлэл алга болсон бол төлөгдөөгүй захиалгыг серверээс олж үргэлжлүүлнэ
  Future<bool> _restore() async {
    setState(() => _restoring = true);
    try {
      final list = await AppScope.read(context).api.myAppointments();
      final pending = list.where((a) => a.status == 'PENDING' && a.doctor != null).firstOrNull;
      if (pending == null) return false;
      _draft
        ..doctor = pending.doctor
        ..slot = Slot(pending.startsAt, pending.startsAt.add(const Duration(minutes: 20)))
        ..created = pending;
      return true;
    } catch (_) {
      return false;
    } finally {
      if (mounted) setState(() => _restoring = false);
    }
  }

  Future<void> _start() async {
    if ((_draft.doctor == null || _draft.slot == null) && !await _restore()) return;
    if (!mounted) return;
    final d = _draft.doctor;
    final slot = _draft.slot;
    if (d == null || slot == null) return;
    setState(() {
      _stage = _Stage.loading;
      _error = null;
    });
    final api = AppScope.read(context).api;
    try {
      _draft.created ??= await api.book(
        doctorId: d.id,
        startsAt: slot.startsAt,
        reason: _draft.reasonText.isEmpty ? null : _draft.reasonText,
        familyMemberId: _draft.member?.id,
        assessmentId: _draft.assessmentId,
        packageId: _draft.package?.id,
      );
      final info = await api.createPayment(_draft.created!.id);
      if (!mounted) return;
      _info = info;
      if (info.status == 'PAID') return _onPaid();
      if (info.status == 'EXPIRED') return setState(() => _stage = _Stage.expired);
      setState(() => _stage = _Stage.waiting);
      _startTimers();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _stage = e.code == 'SLOT_TAKEN' ? _Stage.slotTaken : _Stage.failed;
        _error = e.message;
      });
    } catch (_) {
      if (mounted) setState(() => _stage = _Stage.failed);
    }
  }

  void _startTimers() {
    _tick?.cancel();
    _poll?.cancel();
    void update() {
      final exp = _info?.expiresAt;
      if (exp == null) return;
      final left = exp.difference(DateTime.now());
      if (left.isNegative) {
        _tick?.cancel();
        _poll?.cancel();
        if (mounted) setState(() => _stage = _Stage.expired);
        return;
      }
      if (mounted) setState(() => _left = left);
    }

    update();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => update());
    _poll = Timer.periodic(const Duration(seconds: 3), (_) => _check(silent: true));
  }

  Future<void> _check({bool silent = false}) async {
    final id = _draft.created?.id;
    if (id == null || _checking || _stage != _Stage.waiting) return;
    _checking = true;
    if (!silent) setState(() => _busy = true);
    try {
      final status = await AppScope.read(context).api.paymentStatus(id);
      if (!mounted) return;
      if (status == 'PAID') {
        _onPaid();
      } else if (status == 'EXPIRED') {
        setState(() => _stage = _Stage.expired);
      } else if (!silent) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.t('payment_not_received_yet'))));
      }
    } catch (_) {
      // Сүлжээ түр тасарвал дараагийн удаа дахин шалгана
    } finally {
      _checking = false;
      if (mounted && !silent) setState(() => _busy = false);
    }
  }

  Future<void> _testPay() async {
    final id = _draft.created?.id;
    if (id == null) return;
    setState(() => _busy = true);
    await AppScope.read(context).api.testPay(id);
    _busy = false;
    _onPaid();
  }

  void _onPaid() {
    _tick?.cancel();
    _poll?.cancel();
    HapticFeedback.mediumImpact();
    setState(() => _stage = _Stage.paid);
    Future<void>.delayed(const Duration(milliseconds: 1400), () {
      if (mounted) context.go('/book/done');
    });
  }

  Future<void> _openBank(BankLink b) async {
    if (b.link.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.t('test_bank_tap'))));
      return;
    }
    final ok = await launchUrl(Uri.parse(b.link), mode: LaunchMode.externalApplication).catchError((_) => false);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr('bank_app_not_installed', {'{bank}': b.name}))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = _draft.doctor;
    final slot = _draft.slot;
    if (d == null || slot == null) {
      if (_restoring) {
        return TeadPage(title: context.t('payment'), children: const [SizedBox(height: 80), Center(child: CircularProgressIndicator())]);
      }
      return TeadPage(title: context.t('payment'), children: [
        EmptyState(icon: TeadIcons.calendar, title: context.t('no_unpaid_booking'), body: context.t('no_unpaid_booking_body')),
        TeadButton(label: context.t('my_bookings'), type: TeadButtonType.secondary, onPressed: () => context.go('/book/mine')),
        TeadButton(label: context.t('choose_doctor'), onPressed: () => context.go('/book')),
      ]);
    }

    final body = switch (_stage) {
      _Stage.loading => [const SizedBox(height: 80), const Center(child: CircularProgressIndicator()), const SizedBox(height: 16), Center(child: Text(context.t('creating_invoice')))],
      _Stage.failed => [PaymentFailedView(onRetry: _start, onOtherBank: _start)],
      _Stage.slotTaken => [
          TeadAlert(type: AlertType.error, title: context.t('slot_just_taken'), body: _error),
          TeadButton(label: context.t('choose_another_time'), onPressed: () => context.go('/book/time')),
        ],
      _Stage.expired => [
          EmptyState(icon: TeadIcons.clock, title: context.t('payment_time_expired'), body: context.t('payment_time_expired_body')),
          TeadButton(
            label: context.t('choose_another_time'),
            onPressed: () {
              _draft.created = null;
              context.go('/book/time');
            },
          ),
        ],
      _Stage.paid => [const SizedBox(height: 60), _PaidBadge(label: context.t('payment_received'))],
      _Stage.waiting => _waiting(context, d, slot),
    };

    return TeadPage(
      title: context.t('payment'),
      gap: 16,
      children: [
        TeadStepper(steps: [context.t('doctor'), context.t('visits_2'), context.t('review'), context.t('payment')], current: 4),
        ...body,
      ],
      bottom: _stage != _Stage.waiting
          ? const []
          : [
              if (_info?.test == true) TeadButton(label: context.t('test_mark_paid'), loading: _busy, onPressed: _testPay),
              TeadButton(
                label: context.t('check_payment'),
                type: _info?.test == true ? TeadButtonType.secondary : TeadButtonType.primary,
                loading: _busy && _info?.test != true,
                onPressed: () => _check(),
              ),
            ],
    );
  }

  List<Widget> _waiting(BuildContext context, Doctor d, Slot slot) {
    final c = context.colors;
    final info = _info!;
    final total = const Duration(minutes: 10).inSeconds;
    final frac = (_left.inSeconds / total).clamp(0.0, 1.0);
    final mmss = '${two(_left.inMinutes)}:${two(_left.inSeconds % 60)}';
    // Туршилтын горимд QPay банкны жагсаалт өгөхгүй тул харагдах байдлыг шалгахад жишээ жагсаалт
    final banks = info.links.isNotEmpty || !info.test
        ? info.links
        : [for (final n in ['Хаан банк', 'Голомт банк', 'ХасБанк', 'Төрийн банк', 'TDB online', 'SocialPay']) BankLink(name: n, link: '')];
    return [
      // Төлөх дүн + цаг барих тоолуур
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [c.bgBrand, c.bgBrandHover], begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(TeadSize.radiusCard),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.t('amount_due'), style: TeadText.bodySmall.copyWith(color: c.textOnBrand.withValues(alpha: 0.85))),
                  const SizedBox(height: 2),
                  Text(money(info.amount), style: TeadText.headingH1.copyWith(color: c.textOnBrand)),
                  const SizedBox(height: 6),
                  if (_draft.package != null)
                    Text(_draft.package!.name, style: TeadText.bodySmallSemibold.copyWith(color: c.textOnBrand)),
                  Text('${d.name} · ${context.slotLabel(slot.startsAt)}', style: TeadText.bodySmall.copyWith(color: c.textOnBrand.withValues(alpha: 0.9))),
                ],
              ),
            ),
            Semantics(
              label: context.tr('your_slot_is_held_for_09_42', {'09:42': mmss}),
              child: ExcludeSemantics(
                child: SizedBox.square(
                  dimension: 68,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox.expand(
                        child: CircularProgressIndicator(
                          value: frac,
                          strokeWidth: 5,
                          color: c.textOnBrand,
                          backgroundColor: c.textOnBrand.withValues(alpha: 0.25),
                        ),
                      ),
                      Text(mmss, style: TeadText.bodySmallSemibold.copyWith(color: c.textOnBrand)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      if (info.test)
        TeadAlert(type: AlertType.info, title: context.t('test_payment_mode'), body: context.t('test_payment_mode_body')),

      // Банкны апп (утсан дээр хамгийн хялбар)
      Text(context.t('choose_your_bank_app'), style: TeadText.headingH4.copyWith(color: c.textPrimary)),
      if (banks.isEmpty)
        Text(context.t('bank_apps_appear_here'), style: TeadText.bodySmall.copyWith(color: c.textSecondary))
      else
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 0.95,
          children: [
            for (var i = 0; i < banks.length; i++)
              Appear(delay: Duration(milliseconds: 30 * i), child: _BankTile(bank: banks[i], onTap: () => _openBank(banks[i]))),
          ],
        ),

      // QR: өөр утсаар уншуулах
      TeadCard(
        onTap: () => setState(() => _showQr = !_showQr),
        child: Column(
          children: [
            Row(
              children: [
                Icon(TeadIcons.smartphoneNfc, color: c.iconBrand),
                const SizedBox(width: 12),
                Expanded(child: Text(context.t('pay_by_qr_from_another_phone'), style: TeadText.bodyMediumSemibold.copyWith(color: c.textPrimary))),
                AnimatedRotation(
                  turns: _showQr ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Icon(TeadIcons.chevronDown, color: c.iconSecondary),
                ),
              ],
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              child: !_showQr
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: c.borderSubtle)),
                            child: info.qrImage != null
                                ? Image.memory(base64Decode(info.qrImage!), width: 200, height: 200, semanticLabel: 'QPay QR')
                                : SizedBox.square(
                                    dimension: 200,
                                    child: Center(child: Text(context.t('test_mode_no_qr'), textAlign: TextAlign.center, style: TeadText.bodySmall.copyWith(color: c.textSecondary))),
                                  ),
                          ),
                          const SizedBox(height: 10),
                          Text(context.t('scan_the_qr_code_with_your_bank_app'), textAlign: TextAlign.center, style: TeadText.caption.copyWith(color: c.textSecondary)),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),

      // Автомат шалгалт
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const _PulseDot(),
          const SizedBox(width: 8),
          Flexible(child: Text(context.t('checking_payment_automatically'), style: TeadText.bodySmall.copyWith(color: c.textSecondary))),
        ],
      ),
      if (info.code != null)
        Center(child: Text('${context.t('booking_number')}: ${info.code}', style: TeadText.caption.copyWith(color: c.textTertiary))),
    ];
  }
}

/// Банкны апп-ын хавтан: лого (QPay-ээс) эсвэл нэрийн эхний үсэг
class _BankTile extends StatelessWidget {
  const _BankTile({required this.bank, required this.onTap});

  final BankLink bank;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final initial = bank.name.isEmpty ? '?' : bank.name.characters.first.toUpperCase();
    final fallback = Container(
      color: c.bgBrandSubtle,
      alignment: Alignment.center,
      child: Text(initial, style: TeadText.headingH4.copyWith(color: c.textBrand)),
    );
    return Semantics(
      button: true,
      label: bank.name,
      excludeSemantics: true,
      child: Material(
        color: c.bgSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: c.borderSubtle)),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox.square(
                    dimension: 44,
                    child: bank.logo == null
                        ? fallback
                        : Image.network(
                            bank.logo!,
                            fit: BoxFit.cover,
                            webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                            errorBuilder: (_, __, ___) => fallback,
                          ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(bank.name, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: TeadText.caption.copyWith(color: c.textPrimary)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Шалгаж байна" гэдгийг илэрхийлэх зөөлөн анивчдаг цэг
class _PulseDot extends StatefulWidget {
  const _PulseDot();

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = context.colors.iconSuccess;
    final dot = Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
    if (MediaQuery.disableAnimationsOf(context)) return dot;
    return FadeTransition(opacity: Tween(begin: 0.3, end: 1.0).animate(_c), child: dot);
  }
}

/// Төлбөр орсон: ногоон дугуй томорч гарч ирнэ
class _PaidBadge extends StatelessWidget {
  const _PaidBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      liveRegion: true,
      label: label,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: MediaQuery.disableAnimationsOf(context) ? 1 : 0, end: 1),
        duration: const Duration(milliseconds: 600),
        curve: Curves.elasticOut,
        builder: (_, t, __) => Column(
          children: [
            Transform.scale(
              scale: t,
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(color: c.bgSuccess, shape: BoxShape.circle),
                child: Icon(TeadIcons.check, size: 52, color: c.textInverse),
              ),
            ),
            const SizedBox(height: 16),
            Opacity(opacity: t.clamp(0, 1), child: Text(label, style: TeadText.headingH3.copyWith(color: c.textPrimary))),
          ],
        ),
      ),
    );
  }
}

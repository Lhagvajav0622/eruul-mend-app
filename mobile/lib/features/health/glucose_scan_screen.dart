import '../../ui.dart';

/// 4.7 Сахар · NFC уншуулах - Лхагважав
/// NFC мэдрэгч (FreeStyle Libre гэх мэт) уншихад утасны апп хувилбар (nfc_manager) хэрэгтэй:
/// iPhone-ы Safari, вэб апп NFC уншиж чаддаггүй. Вэб дээр гараар оруулахыг санал болгоно, худал утга хадгалахгүй.
/// Demo горимд 3 секундын дараа жишээ утга.
class GlucoseScanScreen extends StatefulWidget {
  const GlucoseScanScreen({super.key});

  @override
  State<GlucoseScanScreen> createState() => _GlucoseScanScreenState();
}

class _GlucoseScanScreenState extends State<GlucoseScanScreen> {
  bool _reading = demoMode;

  @override
  void initState() {
    super.initState();
    if (demoMode) Future<void>.delayed(const Duration(seconds: 3), _finish);
  }

  Future<void> _finish() async {
    if (!mounted || !_reading || !demoMode) return;
    await AppScope.read(context).api.addGlucose(6.8, source: 'NFC');
    if (mounted) context.pushReplacement('/health/glucose?fresh=1');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return TeadPage(
      title: context.t('measure_glucose'),
      center: true,
      gap: 20,
      children: [
        Center(
          child: Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(color: c.bgBrandSubtle, shape: BoxShape.circle),
            child: Icon(TeadIcons.smartphoneNfc, size: 96, color: c.iconBrand),
          ),
        ),
        Text(context.t('hold_the_top_of_your_phone_near_the_sens'), textAlign: TextAlign.center, style: TeadText.headingH3.copyWith(color: c.textPrimary)),
        Text(context.t('nfc_sensors_like_freestyle_libre_or_sibi'), textAlign: TextAlign.center, style: TeadText.bodyMedium.copyWith(color: c.textSecondary)),
        if (!demoMode)
          TeadAlert(type: AlertType.info, title: context.t('nfc_needs_app'), body: context.t('nfc_needs_app_body'))
        else
        Center(
          child: ListenButton(
            label: context.t(_reading ? 'reading_stop' : 'scan_nfc'),
            playing: _reading,
            onTap: () {
              setState(() => _reading = !_reading);
              if (_reading) Future<void>.delayed(const Duration(seconds: 3), _finish);
            },
          ),
        ),
      ],
      bottom: [
        TeadButton(
          label: context.t('enter_manually'),
          type: demoMode ? TeadButtonType.secondary : TeadButtonType.primary,
          onPressed: () => context.pushReplacement('/health/glucose/manual'),
        ),
      ],
    );
  }
}

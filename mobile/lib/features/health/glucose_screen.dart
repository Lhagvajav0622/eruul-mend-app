import '../../ui.dart';
import 'health_screen.dart';

/// 4.8 Сахар · үр дүн / 4.7b NFC уншиж дууслаа (`?fresh=1`) - Лхагважав
/// Сүүлийн хэмжилт, 8 цагийн график (3.9-10 хэвийн бүс), түүх.
class GlucoseScreen extends StatefulWidget {
  const GlucoseScreen({super.key});

  @override
  State<GlucoseScreen> createState() => _GlucoseScreenState();
}

class _GlucoseScreenState extends State<GlucoseScreen> {
  Future<List<GlucoseReading>>? _data;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _data ??= AppScope.read(context).api.glucose();
  }

  @override
  Widget build(BuildContext context) {
    return TeadPage(
      title: context.t('blood_glucose'),
      gap: 12,
      children: [
        FutureBuilder<List<GlucoseReading>>(
          future: _data,
          builder: (context, snap) {
            if (snap.hasError) return TeadAlert(type: AlertType.error, title: context.t('check_your_connection_and_try_again'));
            if (!snap.hasData) return const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()));
            final list = snap.data!;
            if (list.isEmpty) {
              return EmptyState(icon: TeadIcons.droplet, title: context.t('measure_glucose'));
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GlucoseCardFor(reading: list.first),
                const SizedBox(height: 12),
                SectionHeader(title: context.t('last_8_hours')),
                const SizedBox(height: 12),
                _GlucoseChart(readings: list),
                const SizedBox(height: 12),
                SectionHeader(title: context.t('history')),
                const SizedBox(height: 12),
                for (final r in list.skip(1)) ...[
                  TeadListItem(
                    icon: TeadIcons.droplet,
                    title: '${r.value.toStringAsFixed(1)} ${context.t('mmol_l')}',
                    subtitle: '${context.relativeDay(r.takenAt)} ${hhmm(r.takenAt)} · ${r.source == 'NFC' ? 'NFC' : context.t('enter_manually')}',
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            );
          },
        ),
      ],
      bottom: [
        TeadButton(label: context.t('measure_glucose'), icon: TeadIcons.smartphoneNfc, onPressed: () => context.pushReplacement('/health/glucose/scan')),
        TeadButton(label: context.t('enter_manually'), type: TeadButtonType.secondary, onPressed: () => context.push('/health/glucose/manual')),
      ],
    );
  }
}

/// 8 цагийн график: хэвийн бүс (3.9-10) brand-subtle, цэгүүд brand
class _GlucoseChart extends StatelessWidget {
  const _GlucoseChart({required this.readings});

  final List<GlucoseReading> readings;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final values = readings.map((r) => '${r.value.toStringAsFixed(1)} ${hhmm(r.takenAt)}').join(', ');
    return Semantics(
      label: '${context.t('last_8_hours')}: $values',
      child: Container(
        height: 140,
        decoration: BoxDecoration(color: c.bgSurface, borderRadius: BorderRadius.circular(TeadSize.radiusLg), border: Border.all(color: c.borderSubtle)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(TeadSize.radiusLg),
          child: CustomPaint(painter: _ChartPainter(readings, band: c.bgBrandSubtle, grid: c.chartGrid, line: c.chart1), size: Size.infinite),
        ),
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  _ChartPainter(this.readings, {required this.band, required this.grid, required this.line});

  final List<GlucoseReading> readings;
  final Color band;
  final Color grid;
  final Color line;

  static const _min = 2.0;
  static const _max = 14.0;

  @override
  void paint(Canvas canvas, Size size) {
    double y(double v) => size.height - (v - _min) / (_max - _min) * size.height;
    canvas.drawRect(Rect.fromLTRB(0, y(10), size.width, y(3.9)), Paint()..color = band);
    final g = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final v in [4.0, 8.0, 12.0]) {
      canvas.drawLine(Offset(0, y(v)), Offset(size.width, y(v)), g);
    }
    if (readings.isEmpty) return;
    final now = DateTime.now();
    double x(DateTime t) => size.width * (1 - now.difference(t).inMinutes / (8 * 60)).clamp(0.02, 0.98);
    final pts = readings.reversed.map((r) => Offset(x(r.takenAt), y(r.value))).toList();
    final p = Paint()
      ..color = line
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    canvas.drawPath(Path()..addPolygon(pts, false), p);
    for (final o in pts) {
      canvas.drawCircle(o, 5, Paint()..color = line);
    }
  }

  @override
  bool shouldRepaint(_ChartPainter old) => old.readings != readings;
}

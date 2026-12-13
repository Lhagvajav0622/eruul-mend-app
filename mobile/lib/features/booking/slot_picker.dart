import '../../ui.dart';
import '../states/no_slots_view.dart';

/// 3.5 / 3.17-д хамт ашиглагдах өдөр + цаг сонгогч — Khuyagaa
/// 7 хоногийн өдрүүд (Date chip), сонгосон өдрийн цагууд (Time slot). Дүүрсэн цаг саарал.
class SlotPicker extends StatefulWidget {
  const SlotPicker({super.key, required this.doctorId, required this.selected, required this.onSelected});

  final String doctorId;
  final Slot? selected;
  final ValueChanged<Slot> onSelected;

  @override
  State<SlotPicker> createState() => _SlotPickerState();
}

class _SlotPickerState extends State<SlotPicker> {
  late DateTime _day = _today();
  Future<List<Slot>>? _slots;

  static DateTime _today() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _slots ??= _load();
  }

  Future<List<Slot>> _load() => AppScope.read(context).api.slots(widget.doctorId, ymd(_day));

  void _pickDay(DateTime d) => setState(() {
        _day = d;
        _slots = _load();
      });

  @override
  Widget build(BuildContext context) {
    final days = [for (var i = 0; i < 7; i++) _today().add(Duration(days: i))];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: context.t('date')),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final d in days)
              Flexible(
                child: DateChip(
                  weekday: context.weekdayShort(d),
                  day: '${d.day}',
                  selected: d == _day,
                  disabled: d.weekday == DateTime.sunday,
                  onTap: () => _pickDay(d),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        FutureBuilder<List<Slot>>(
          future: _slots,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()));
            }
            if (snap.hasError) return TeadAlert(type: AlertType.error, title: context.t('check_your_connection_and_try_again'));
            final free = snap.data ?? const <Slot>[];
            if (free.isEmpty) return NoSlotsView(onTomorrow: () => _pickDay(_day.add(const Duration(days: 1))));

            // 09:00–17:00, 30 мин тутам. Сул биш нь саарал (disabled).
            final grid = [
              for (var m = 9 * 60; m <= 17 * 60; m += 30) DateTime(_day.year, _day.month, _day.day, m ~/ 60, m % 60),
            ];
            Slot? freeAt(DateTime t) {
              for (final s in free) {
                if (s.startsAt.hour == t.hour && s.startsAt.minute == t.minute) return s;
              }
              return null;
            }

            Widget group(String title, List<DateTime> times) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SectionHeader(title: title),
                    const SizedBox(height: 12),
                    LayoutBuilder(
                      builder: (context, box) {
                        final w = (box.maxWidth - 16) / 3;
                        return Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final t in times)
                              SizedBox(
                                width: w,
                                child: TimeSlot(
                                  time: hhmm(t),
                                  disabled: freeAt(t) == null,
                                  selected: widget.selected?.startsAt == freeAt(t)?.startsAt && freeAt(t) != null,
                                  onTap: () => widget.onSelected(freeAt(t)!),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                );

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                group(context.t('morning_slots'), grid.where((t) => t.hour < 13).toList()),
                const SizedBox(height: 16),
                group(context.t('afternoon'), grid.where((t) => t.hour >= 13).toList()),
                const SizedBox(height: 16),
                NoteRow(text: context.t('grey_slots_are_fully_booked')),
              ],
            );
          },
        ),
      ],
    );
  }
}

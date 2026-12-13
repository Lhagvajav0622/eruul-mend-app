import '../../ui.dart';
import 'slot_picker.dart';

/// 3.17 Цаг шилжүүлэх - Khuyagaa
/// Шинэ цаг сонгоод шилжүүлнэ -> 3.18 (захиалгын дэлгэрэнгүй, "Цаг шилжсэн").
class RescheduleScreen extends StatefulWidget {
  const RescheduleScreen({super.key});

  @override
  State<RescheduleScreen> createState() => _RescheduleScreenState();
}

class _RescheduleScreenState extends State<RescheduleScreen> {
  Future<Appointment>? _appt;
  Slot? _slot;
  bool _loading = false;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _appt ??= AppScope.read(context).api.appointment(GoRouterState.of(context).pathParameters['id']!);
  }

  Future<void> _move(Appointment a) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final created = await AppScope.read(context).api.reschedule(a, _slot!.startsAt);
      if (mounted) context.go('/book/detail/${created.id}?rescheduled=1');
    } on ApiException catch (e) {
      setState(() => _error = e.message ?? e.code);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return FutureBuilder<Appointment>(
      future: _appt,
      builder: (context, snap) {
        if (!snap.hasData) {
          return TeadPage(
            title: context.t('reschedule'),
            children: [
              if (snap.hasError)
                TeadAlert(type: AlertType.error, title: context.t('check_your_connection_and_try_again'))
              else
                const Center(child: CircularProgressIndicator()),
            ],
          );
        }
        final a = snap.data!;
        final d = a.doctor;
        return TeadPage(
          title: context.t('reschedule'),
          children: [
            TeadListItem(
              avatar: initialsOf(a.doctorName ?? ''),
              title: '${a.doctorName ?? ''} · ${d?.department ?? ''}',
              subtitle: '${d?.hospital ?? ''}${d?.room != null ? ', ${d!.room}' : ''}',
            ),
            SlotPicker(doctorId: a.doctorId, selected: _slot, onSelected: (s) => setState(() => _slot = s)),
            if (_error != null) TeadAlert(type: AlertType.error, title: _error!),
          ],
          bottom: [
            Row(
              children: [
                Expanded(child: Text(context.t('selected_time'), style: TeadText.bodySmall.copyWith(color: c.textSecondary))),
                Text(_slot == null ? '—' : context.slotLabel(_slot!.startsAt), style: TeadText.bodyMediumSemibold.copyWith(color: c.textPrimary)),
              ],
            ),
            TeadButton(label: context.t('reschedule'), loading: _loading, onPressed: _slot == null ? null : () => _move(a)),
          ],
        );
      },
    );
  }
}

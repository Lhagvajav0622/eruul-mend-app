import '../../ui.dart';

/// Шинэ хэрэглэгчээс нэрийг нь асуух (нэвтэрсний дараа нэг удаа)
class NameScreen extends StatefulWidget {
  const NameScreen({super.key, required this.next});

  final String next;

  @override
  State<NameScreen> createState() => _NameScreenState();
}

class _NameScreenState extends State<NameScreen> {
  final _name = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.length < 2) {
      setState(() => _error = context.t('enter_your_name'));
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final app = AppScope.read(context);
    try {
      final u = await app.api.updateMe({'name': name});
      app.setUserName(u.name);
      if (mounted) context.go(widget.next);
    } on ApiException catch (e) {
      setState(() => _error = e.message ?? e.code);
    } catch (_) {
      setState(() => _error = context.t('check_your_connection_and_try_again'));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return TeadPage(
      title: context.t('your_name'),
      showBack: false,
      children: [
        PageHeading(title: context.t('what_is_your_name'), subtitle: context.t('name_used_for_bookings')),
        TextField(
          controller: _name,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _save(),
          decoration: InputDecoration(labelText: context.t('full_name'), errorText: _error),
        ),
      ],
      bottom: [
        TeadButton(label: context.t('continue'), loading: _saving, onPressed: _saving ? null : _save),
      ],
    );
  }
}

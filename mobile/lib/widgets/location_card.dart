import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/i18n/strings.dart';
import '../core/speech.dart';
import '../core/theme/app_theme.dart';
import 'tead_icons.dart';

/// "Таны байршил": утасны GPS-ээс авч, 103-т хэлэх эсвэл хуулж илгээхэд зориулна.
/// Хэрэглэгч зөвшөөрөөгүй бол дахин оролдох товч.
class LocationCard extends StatefulWidget {
  const LocationCard({super.key, this.dark = false});

  /// 103 залгах (хар дэвсгэр) дэлгэцэд
  final bool dark;

  @override
  State<LocationCard> createState() => _LocationCardState();
}

class _LocationCardState extends State<LocationCard> {
  ({double lat, double lng})? _pos;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final p = await Device.location();
    if (mounted) {
      setState(() {
        _pos = p;
        _loading = false;
      });
    }
  }

  String get _text => '${_pos!.lat.toStringAsFixed(5)}, ${_pos!.lng.toStringAsFixed(5)}';
  String get _mapLink => 'https://maps.google.com/?q=${_pos!.lat},${_pos!.lng}';

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = widget.dark ? c.textInverse : c.textPrimary;
    final sub = widget.dark ? c.textInverse.withValues(alpha: 0.8) : c.textSecondary;
    final subtitle = _loading
        ? context.t('finding_your_location')
        : _pos == null
            ? context.t('location_not_available_tap_to_retry')
            : _text;
    return Material(
      color: widget.dark ? c.textInverse.withValues(alpha: 0.12) : c.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TeadSize.radiusCard),
        side: widget.dark ? BorderSide.none : BorderSide(color: c.borderSubtle),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(TeadSize.radiusCard),
        onTap: _pos == null ? _load : () => launchUrl(Uri.parse(_mapLink), mode: LaunchMode.externalApplication),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(TeadIcons.mapPin, color: widget.dark ? fg : c.iconBrand),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.t('your_location'), style: TeadText.bodyMediumSemibold.copyWith(color: fg)),
                    Text(subtitle, style: TeadText.bodySmall.copyWith(color: sub)),
                  ],
                ),
              ),
              if (_loading)
                SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2, color: fg))
              else if (_pos != null)
                IconButton(
                  tooltip: context.t('copy'),
                  icon: Icon(TeadIcons.copy, color: widget.dark ? fg : c.iconSecondary),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: '$_text\n$_mapLink'));
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.t('copied'))));
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

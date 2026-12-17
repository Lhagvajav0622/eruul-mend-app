import 'api_client.dart';

/// Backend асаалгүйгээр апп-ыг туршихад зориулсан түр өгөгдөл (Figma Hi-Fi-гийн жишээ өгөгдөлтэй ижил).
/// Chrome дээр (`flutter run -d chrome`) API_URL өгөөгүй бол автоматаар энэ ажиллана.
class DemoBackend {
  DemoBackend._();
  static final instance = DemoBackend._();

  final _appointments = <Map<String, dynamic>>[
    _appt('a1', DateTime.now().add(const Duration(days: 1)).copyWith(hour: 14, minute: 0), 'CONFIRMED', 'd1', 'Халуурах, толгой өвдөх'),
    _appt('a2', DateTime.now().add(const Duration(days: 9)).copyWith(hour: 10, minute: 30), 'PENDING', 'd3', null),
  ];
  final _taken = <String, String>{'m1@08:00': 'TAKEN', 'm4@06:00': 'SKIPPED'};
  final _glucose = <Map<String, dynamic>>[
    {'value': 6.8, 'level': 'NORMAL', 'takenAt': DateTime.now().subtract(const Duration(hours: 1)).toUtc().toIso8601String(), 'source': 'NFC'},
    {'value': 7.4, 'level': 'NORMAL', 'takenAt': DateTime.now().subtract(const Duration(hours: 4)).toUtc().toIso8601String(), 'source': 'NFC'},
    {'value': 5.9, 'level': 'NORMAL', 'takenAt': DateTime.now().subtract(const Duration(hours: 7)).toUtc().toIso8601String(), 'source': 'MANUAL'},
  ];
  final _family = <Map<String, dynamic>>[
    {'id': 'f1', 'name': 'Бат Тэмүүжин', 'relation': 'Хүү', 'registerNo': 'УБ15031212'},
  ];
  /// Figma 4.2b-тэй ижил: Парацетамол (уусан), Витамин D (одоо уух), Амоксициллин (удахгүй), Метформин (алгассан)
  late final _meds = <Map<String, dynamic>>[
    {'id': 'm1', 'name': 'Парацетамол 500мг', 'form': 'TABLET', 'strength': '500 мг', 'times': ['08:00'], 'shape': 'round', 'color': 'white'},
    {'id': 'm2', 'name': 'Витамин D 1000 IU', 'form': 'CAPSULE', 'strength': '1000 IU', 'times': [_nowHm()], 'shape': 'oval', 'color': 'yellow'},
    {
      'id': 'm3',
      'name': 'Амоксициллин 250мг',
      'form': 'CAPSULE',
      'strength': '250 мг',
      'times': ['13:00', '20:00'],
      'startDate': DateTime.now().subtract(const Duration(days: 1)).toUtc().toIso8601String(),
      'endDate': DateTime.now().add(const Duration(days: 4)).toUtc().toIso8601String(),
      'shape': 'capsule',
      'color': 'pink',
    },
    {'id': 'm4', 'name': 'Метформин 500мг', 'form': 'TABLET', 'strength': '500 мг', 'times': ['06:00'], 'shape': 'oval', 'color': 'white'},
    {
      'id': 'm5',
      'name': 'Ибупрофен 200мг',
      'form': 'TABLET',
      'strength': '200 мг',
      'times': ['08:00'],
      'startDate': '2026-10-12T00:00:00Z',
      'endDate': '2026-10-18T00:00:00Z',
    },
  ];

  static String _nowHm() {
    final n = DateTime.now();
    return '${n.hour.toString().padLeft(2, '0')}:00';
  }

  var _triageAnswers = 0;
  Map<String, dynamic> _me = {
    'id': 'u1',
    'phone': '88112233',
    'name': 'Бат Сараа',
    'bloodType': 'O (I) Rh+',
    'allergies': ['Пенициллин'],
    'locale': 'mn',
  };

  static const _doctors = [
    {'id': 'd1', 'name': 'Др. Бат-Эрдэнэ', 'fee': 25000, 'rating': 4.8, 'room': '204', 'dep': 'Дотрын', 'slug': 'internal'},
    {'id': 'd2', 'name': 'Др. Саруул', 'fee': 25000, 'rating': 4.6, 'room': '206', 'dep': 'Дотрын', 'slug': 'internal'},
    {'id': 'd3', 'name': 'Др. Номин', 'fee': 30000, 'rating': 4.9, 'room': '312', 'dep': 'Мэдрэлийн', 'slug': 'neurology'},
    {'id': 'd4', 'name': 'Др. Ганболд', 'fee': 30000, 'rating': 4.7, 'room': '118', 'dep': 'Зүрх судасны', 'slug': 'cardiology'},
    {'id': 'd5', 'name': 'Др. Оюунаа', 'fee': 20000, 'rating': 4.8, 'room': '105', 'dep': 'Хүүхдийн', 'slug': 'pediatrics'},
  ];

  static Map<String, dynamic> _doctorJson(Map<String, Object> d) => {
        'id': d['id'],
        'name': d['name'],
        'fee': d['fee'],
        'rating': d['rating'],
        'room': d['room'],
        'department': {'nameMn': d['dep'], 'slug': d['slug']},
        'hospital': {'name': 'УНТЭ'},
      };

  static Map<String, dynamic> _appt(String id, DateTime at, String status, String doctorId, String? reason) => {
        'id': id,
        'startsAt': at.toUtc().toIso8601String(),
        'endsAt': at.add(const Duration(minutes: 30)).toUtc().toIso8601String(),
        'status': status,
        'doctorId': doctorId,
        'doctor': _doctorJson(_doctors.firstWhere((d) => d['id'] == doctorId)),
        'reason': reason,
      };

  /// ApiClient эндээс дуудна. Хариу нь жинхэнэ backend-тэй ижил хэлбэртэй.
  Future<dynamic> handle(String method, String path, Map<String, String>? query, Object? body) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final b = (body as Map<String, dynamic>?) ?? const {};
    final seg = path.split('/').where((s) => s.isNotEmpty).toList(); // ['api', ...]
    final key = '$method ${seg.skip(1).join('/')}';

    // ---------- Нэвтрэх ----------
    if (key == 'POST auth/otp/request') return {'ok': true, 'devCode': '472910'};
    if (key == 'POST auth/otp/verify') {
      if (b['code'] != '472910') throw ApiException(400, 'INVALID_CODE', 'Код буруу байна. 2 оролдлого үлдлээ.');
      return {'token': 'demo-token', 'user': _me, 'isNew': false};
    }

    // ---------- Профайл ----------
    if (key == 'GET me') return _me;
    if (key == 'PATCH me') return _me = {..._me, ...b};
    if (key == 'GET me/family') return _family;
    if (key == 'POST me/family') {
      final row = {...b, 'id': 'f${_family.length + 1}'};
      _family.add(row);
      return row;
    }

    // ---------- AI ----------
    if (key == 'POST triage') {
      _triageAnswers = 0;
      return {'id': 't1', 'guestToken': 'g1', 'question': _questions[0], 'progress': _progress()};
    }
    if (seg.length == 4 && seg[1] == 'triage' && seg[3] == 'answer') {
      final flags = b['questionId'] == 'red_flags' && (b['value'] as List).any((v) => v != 'none' && v != 'stiff_neck');
      _triageAnswers++;
      if (flags) return {'result': {'urgency': 'EMERGENCY', 'specialty': 'emergency', 'reasons': ['red_flag:chest_pain']}, 'progress': _progress(done: true)};
      if (_triageAnswers >= _questions.length) {
        return {
          'result': {'urgency': 'TODAY', 'specialty': 'internal', 'reasons': ['fever_high', 'pain_moderate', 'duration_days']},
          'progress': _progress(done: true),
        };
      }
      return {'question': _questions[_triageAnswers], 'progress': _progress()};
    }

    // Demo: AI чатгүй, эхний мессежийг шинж тэмдэг гэж аваад асуулт руу
    if (seg.length == 4 && seg[1] == 'triage' && seg[3] == 'chat') {
      _triageAnswers = 1;
      return {'mode': 'fallback', 'question': _questions[1], 'progress': _progress()};
    }

    if (key == 'GET packages') {
      return [
        {
          'id': 'full-checkup',
          'name': 'Бүтэн биеийн шинжилгээ',
          'description': '12 үзүүлэлт, дотрын эмчийн үзлэгтэй',
          'price': 100000,
          'departmentSlug': 'internal',
          'items': ['Цусны ерөнхий шинжилгээ', 'Сахар, холестерин', 'Элэг, бөөр', 'Шээс', 'ЭКГ', 'Эмчийн зөвлөгөө'],
        },
      ];
    }

    // ---------- Цаг захиалга ----------
    if (key == 'GET departments') {
      return [
        {'id': 'internal', 'slug': 'internal', 'name': 'Дотрын', 'doctorCount': 2},
        {'id': 'neurology', 'slug': 'neurology', 'name': 'Мэдрэлийн', 'doctorCount': 1},
        {'id': 'cardiology', 'slug': 'cardiology', 'name': 'Зүрх судасны', 'doctorCount': 1},
        {'id': 'pediatrics', 'slug': 'pediatrics', 'name': 'Хүүхдийн', 'doctorCount': 1},
        {'id': 'dental', 'slug': 'dental', 'name': 'Шүдний', 'doctorCount': 0},
      ];
    }
    if (key == 'GET doctors') {
      final dep = query?['department'];
      final q = query?['q']?.toLowerCase();
      return _doctors
          .where((d) => dep == null || d['slug'] == dep)
          .where((d) => q == null || (d['name'] as String).toLowerCase().contains(q))
          .map(_doctorJson)
          .toList();
    }
    if (seg.length == 4 && seg[1] == 'doctors' && seg[3] == 'slots') {
      final date = DateTime.parse(query!['date']!);
      if (date.weekday == DateTime.sunday) return {'slots': <Object>[]};
      final taken = {date.day % 3, 4};
      return {
        'slots': [
          for (var i = 0; i < 9; i++)
            if (!taken.contains(i))
              {
                'startsAt': date.copyWith(hour: 9 + i ~/ 2 + (i > 3 ? 1 : 0), minute: i.isOdd ? 30 : 0).toUtc().toIso8601String(),
                'endsAt': date.copyWith(hour: 9 + i ~/ 2 + (i > 3 ? 1 : 0), minute: i.isOdd ? 59 : 29).toUtc().toIso8601String(),
              },
        ],
      };
    }
    if (key == 'GET appointments') {
      final past = query?['scope'] == 'past';
      final now = DateTime.now();
      return _appointments.where((a) {
        final at = DateTime.parse(a['startsAt'] as String);
        return past ? (at.isBefore(now) || a['status'] == 'CANCELLED') : (at.isAfter(now) && a['status'] != 'CANCELLED');
      }).toList();
    }
    if (key == 'POST appointments') {
      final row = _appt('a${_appointments.length + 1}', DateTime.parse(b['startsAt'] as String).toLocal(), 'PENDING', b['doctorId'] as String, b['reason'] as String?);
      _appointments.add(row);
      return row;
    }
    // Demo төлбөр: туршилтын горим, "Тест: төлөгдсөнд тооцох" дарахад төлөгдөнө
    if (seg.length >= 4 && seg[1] == 'appointments' && seg[3] == 'payment') {
      final a = _appointments.firstWhere((x) => x['id'] == seg[2], orElse: () => throw ApiException(404, 'NOT_FOUND'));
      if (seg.length == 5) {
        a['status'] = 'CONFIRMED';
        a['paid'] = true;
      }
      final paid = a['paid'] == true;
      if (method == 'GET') return {'status': paid ? 'PAID' : 'UNPAID'};
      return {
        'status': paid ? 'PAID' : 'UNPAID',
        'amount': 15000,
        'code': 'EMDEMO',
        'test': true,
        'expiresAt': DateTime.now().add(const Duration(minutes: 10)).toUtc().toIso8601String(),
        'links': <Object>[],
      };
    }
    if (seg.length == 3 && seg[1] == 'appointments') {
      final a = _appointments.firstWhere((x) => x['id'] == seg[2], orElse: () => throw ApiException(404, 'NOT_FOUND'));
      if (method == 'DELETE') a['status'] = 'CANCELLED';
      return a;
    }

    // ---------- Эм ----------
    if (key == 'GET medications/today') {
      final now = DateTime.now();
      String period(int h) => h < 12 ? 'morning' : (h < 18 ? 'afternoon' : 'evening');
      final doses = <Map<String, dynamic>>[
        for (final m in _meds)
          if (m['endDate'] == null || DateTime.parse(m['endDate'] as String).isAfter(now))
            for (final t in (m['times'] as List).cast<String>())
              {
                'medicationId': m['id'],
                'name': m['name'],
                'strength': m['strength'],
                'time': t,
                'scheduledAt': DateTime(now.year, now.month, now.day, int.parse(t.split(':')[0]), int.parse(t.split(':')[1])).toUtc().toIso8601String(),
                'period': period(int.parse(t.split(':')[0])),
                'status': _taken['${m['id']}@$t'] ?? 'TO_TAKE',
              },
      ]..sort((x, y) => (x['time'] as String).compareTo(y['time'] as String));
      final taken = doses.where((d) => d['status'] == 'TAKEN').length;
      return {
        'summary': {'taken': taken, 'total': doses.length},
        'groups': [
          for (final p in const ['morning', 'afternoon', 'evening']) {'period': p, 'doses': doses.where((d) => d['period'] == p).toList()},
        ],
      };
    }
    if (seg.length == 4 && seg[1] == 'medications' && seg[3] == 'logs') {
      final at = DateTime.parse(b['scheduledAt'] as String).toLocal();
      final hm = '${at.hour.toString().padLeft(2, '0')}:${at.minute.toString().padLeft(2, '0')}';
      _taken['${seg[2]}@$hm'] = b['status'] as String;
      return {'ok': true};
    }
    if (key == 'GET medications') return _meds;
    if (key == 'POST medications') {
      final row = {...b, 'id': 'm${_meds.length + 1}'};
      _meds.insert(0, row);
      return row;
    }

    // ---------- Сахар ----------
    if (key == 'GET glucose') return {'readings': _glucose};
    if (key == 'POST glucose') {
      final v = (b['value'] as num).toDouble();
      final row = {
        'value': v,
        'level': v < 3.9 ? 'LOW' : (v > 10 ? 'HIGH' : 'NORMAL'),
        'takenAt': DateTime.now().toUtc().toIso8601String(),
        'source': b['source'] ?? 'MANUAL',
      };
      _glucose.insert(0, row);
      return row;
    }

    throw ApiException(404, 'DEMO_NOT_FOUND', 'Demo: $method $path');
  }

  Map<String, dynamic> _progress({bool done = false}) {
    final total = _questions.length;
    final current = (_triageAnswers + 1).clamp(1, total);
    return {'current': current, 'total': total, 'remaining': done ? 0 : total - _triageAnswers, 'done': done};
  }

  static final _questions = [
    {'id': 'symptom', 'type': 'text', 'text': {'mn': 'Юу таныг зовоож байна вэ?', 'en': "What's bothering you?"}},
    {
      'id': 'red_flags',
      'type': 'multi',
      'text': {'mn': 'Эдгээрийн аль нэг байна уу?', 'en': 'Do you have any of these?'},
      'options': [
        {'value': 'chest_pain', 'mn': 'Цээжээр өвдөх', 'en': 'Chest pain'},
        {'value': 'breathless', 'mn': 'Амьсгал давчдах', 'en': 'Shortness of breath'},
        {'value': 'stiff_neck', 'mn': 'Хүзүү хөших', 'en': 'Stiff neck'},
        {'value': 'none', 'mn': 'Аль нь ч биш', 'en': 'None of these'},
      ],
    },
    {
      'id': 'location',
      'type': 'single',
      'text': {'mn': 'Хаана нь өвдөж байна?', 'en': 'Where does it hurt?'},
      'options': [
        {'value': 'head', 'mn': 'Толгой', 'en': 'Head'},
        {'value': 'throat', 'mn': 'Хоолой', 'en': 'Throat'},
        {'value': 'chest', 'mn': 'Цээж', 'en': 'Chest'},
        {'value': 'stomach', 'mn': 'Гэдэс', 'en': 'Stomach'},
        {'value': 'other', 'mn': 'Өөр хэсэг', 'en': 'Other area'},
      ],
    },
    {'id': 'pain', 'type': 'scale', 'text': {'mn': 'Өвдөлт хэр хүчтэй вэ? (0–10)', 'en': 'How bad is the pain? (0–10)'}, 'min': 0, 'max': 10},
    {
      'id': 'duration',
      'type': 'single',
      'text': {'mn': 'Хэр удаж байна?', 'en': 'How long has it been?'},
      'options': [
        {'value': 'today', 'mn': 'Өнөөдөр', 'en': 'Today'},
        {'value': '1_3_days', 'mn': '1–3 өдөр', 'en': '1–3 days'},
        {'value': 'week_plus', 'mn': '1 долоо хоног+', 'en': '1 week+'},
      ],
    },
    {
      'id': 'fever',
      'type': 'single',
      'text': {'mn': 'Халуурч байна уу?', 'en': 'Do you have a fever?'},
      'options': [
        {'value': 'no', 'mn': 'Үгүй', 'en': 'No'},
        {'value': 'low', 'mn': '37.5–38.5', 'en': '37.5–38.5'},
        {'value': 'high', 'mn': '38.5-аас дээш', 'en': 'Above 38.5'},
      ],
    },
    {
      'id': 'age_group',
      'type': 'single',
      'text': {'mn': 'Хэнд зориулж шалгаж байна вэ?', 'en': 'Who is this for?'},
      'options': [
        {'value': 'child', 'mn': 'Хүүхэд', 'en': 'Child'},
        {'value': 'adult', 'mn': 'Насанд хүрэгч', 'en': 'Adult'},
        {'value': 'elderly', 'mn': '65+ настан', 'en': '65+'},
      ],
    },
  ];
}

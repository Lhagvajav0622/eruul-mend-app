import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'core/state/app_state.dart';
import 'features/common/shell.dart';
import 'features/home/home_screen.dart';
import 'features/onboarding/login_screen.dart';
import 'widgets/todo_screen.dart';

/// Бүх дэлгэцийн зам (route). Figma-гийн дугаартай нэг мөр бүр.
/// Дэлгэцээ хийж дуусаад `TodoScreen(...)`-ийг өөрийн widget-ээр солино.
///
/// Хаана юу байх:
///   /onboarding/...  0 · Эхлэл           — Namjilmaa
///   /home/...        1 · Нүүр             — Anujin
///   /ai/...          2 · AI зөвлөгөө      — Namjilmaa
///   /book/...        3 · Цаг захиалга     — Khuyagaa
///   /health/...      4 · Эрүүл мэнд       — Лхагважав (4.1–4.3d, 4.7–4.8), Dashka (4.4–4.6)
///   /profile/...     5 · Профайл          — Dashka
///   /state/...       6 · Алдаа, хоосон    — Dashka
GoRoute _todo(String path, String code, String title, String owner) =>
    GoRoute(path: path, builder: (_, __) => TodoScreen(code: code, title: title, owner: owner));

GoRouter buildRouter(AppState app) => GoRouter(
      initialLocation: app.onboardingSeen ? '/home' : '/onboarding',
      refreshListenable: app,
      redirect: (context, state) {
        // Нэвтрэх шаардлагатай хэсгүүд (AI нэвтрэлгүй ажиллана)
        const protected = ['/health', '/profile', '/book/confirm'];
        final needsLogin = protected.any(state.matchedLocation.startsWith);
        if (needsLogin && !app.isSignedIn) return '/login?next=${Uri.encodeComponent(state.uri.toString())}';
        return null;
      },
      routes: [
        GoRoute(path: '/login', builder: (_, s) => LoginScreen(next: s.uri.queryParameters['next'] ?? '/home')),

        // ---------- 0 · Эхлэл (Namjilmaa) ----------
        _todo('/onboarding', 'OB.1', 'Тавтай морил', 'Namjilmaa'),
        _todo('/onboarding/what', 'OB.2', 'Апп юу хийдэг вэ', 'Namjilmaa'),
        _todo('/onboarding/who', 'OB.3', 'Хэнд зориулж', 'Namjilmaa'),
        _todo('/onboarding/reading', 'OB.4', 'Уншихад тохируулах', 'Namjilmaa'),
        _todo('/onboarding/permissions', 'OB.5', 'Зөвшөөрөл', 'Namjilmaa'),
        _todo('/onboarding/coach', '0.4–0.5', 'Заавар', 'Namjilmaa'),

        // ---------- Tab-тай хэсэг ----------
        StatefulShellRoute.indexedStack(
          builder: (_, __, shell) => AppShell(shell: shell),
          branches: [
            StatefulShellBranch(routes: [
              GoRoute(path: '/home', builder: (_, __) => const HomeScreen(), routes: [
                _todo('notifications', '1.3', 'Мэдэгдэл', 'Anujin'),
                _todo('menu', '1.4', 'Цэс', 'Anujin'),
                _todo('calling', '1.6', '103 · залгаж байна', 'Anujin'),
              ]),
            ]),
            StatefulShellBranch(routes: [
              _todo('/book', '3.1', 'Цаг авах', 'Khuyagaa'),
            ]),
            StatefulShellBranch(routes: [
              _todo('/health', '4.1', 'Эрүүл мэнд', 'Лхагважав'),
            ]),
            StatefulShellBranch(routes: [
              _todo('/ai', '2.1', 'AI зөвлөгөө', 'Namjilmaa'),
            ]),
          ],
        ),

        // ---------- 2 · AI (Namjilmaa) ----------
        _todo('/ai/chat', '2.3', 'Шинж тэмдэг', 'Namjilmaa'),
        _todo('/ai/question', '2.4', 'Нэмэлт асуулт', 'Namjilmaa'),
        _todo('/ai/result', '2.5–2.9', 'Үр дүн', 'Namjilmaa'),
        _todo('/ai/why', '2.6', 'Яагаад ийм дүн?', 'Namjilmaa'),
        _todo('/ai/follow-up', '2.10', 'Дээрдсэн үү?', 'Namjilmaa'),
        _todo('/ai/voice', '2.12', 'Дуут горим', 'Namjilmaa'),

        // ---------- 3 · Цаг захиалга (Khuyagaa) ----------
        _todo('/book/specialty', '3.2', 'Чиглэл сонгох', 'Khuyagaa'),
        _todo('/book/doctors', '3.3', 'Эмч сонгох', 'Khuyagaa'),
        _todo('/book/doctor', '3.4', 'Эмчийн дэлгэрэнгүй', 'Khuyagaa'),
        _todo('/book/time', '3.5', 'Огноо, цаг', 'Khuyagaa'),
        _todo('/book/details', '3.8', 'Анх удаа · мэдээлэл', 'Khuyagaa'),
        _todo('/book/confirm', '3.9', 'Захиалгаа шалгах', 'Khuyagaa'),
        _todo('/book/pay', '3.10', 'Төлбөр', 'Khuyagaa'),
        _todo('/book/done', '3.11', 'Амжилттай', 'Khuyagaa'),
        _todo('/book/mine', '3.12', 'Миний захиалгууд', 'Khuyagaa'),
        _todo('/book/detail', '3.13', 'Захиалгын дэлгэрэнгүй', 'Khuyagaa'),
        _todo('/book/reschedule', '3.17', 'Цаг шилжүүлэх', 'Khuyagaa'),

        // ---------- 4 · Эрүүл мэнд ----------
        _todo('/health/meds', '4.2', 'Эм · өнөөдөр', 'Лхагважав'),
        _todo('/health/meds/all', '4.2b', 'Миний эмүүд', 'Лхагважав'),
        _todo('/health/meds/add', '4.3', 'Эм нэмэх', 'Лхагважав'),
        _todo('/health/history', '4.4', 'Өвчний түүх', 'Dashka'),
        _todo('/health/visit', '4.5', 'Үзлэгийн дэлгэрэнгүй', 'Dashka'),
        _todo('/health/labs', '4.6', 'Шинжилгээний хариу', 'Dashka'),
        _todo('/health/glucose/scan', '4.7', 'Сахар · NFC', 'Лхагважав'),
        _todo('/health/glucose', '4.8', 'Сахар · үр дүн', 'Лхагважав'),

        // ---------- 5 · Профайл (Dashka) ----------
        _todo('/profile', '5.1', 'Профайл', 'Dashka'),
        _todo('/profile/personal', '5.2', 'Хувийн мэдээлэл', 'Dashka'),
        _todo('/profile/family', '5.3', 'Гэр бүлийн гишүүд', 'Dashka'),
        _todo('/profile/notifications', '5.4', 'Мэдэгдлийн тохиргоо', 'Dashka'),
        _todo('/profile/help', '5.5', 'Тусламж ба нууцлал', 'Dashka'),
        _todo('/profile/accessibility', '5.7', 'Хүртээмж', 'Dashka'),
      ],
      errorBuilder: (_, s) => TodoScreen(code: '404', title: s.uri.toString(), owner: '—'),
    );

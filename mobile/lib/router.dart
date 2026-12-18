import 'core/state/app_state.dart';
import 'features/ai/ai_chat_screen.dart';
import 'features/ai/ai_follow_up_screen.dart';
import 'features/ai/ai_home_screen.dart';
import 'features/ai/ai_question_screen.dart';
import 'features/ai/ai_result_screen.dart';
import 'features/ai/ai_saved_screen.dart';
import 'features/ai/ai_voice_screen.dart';
import 'features/ai/ai_why_screen.dart';
import 'features/booking/book_home_screen.dart';
import 'features/booking/book_login_screen.dart';
import 'features/booking/booking_detail_screen.dart';
import 'features/booking/cancelled_screen.dart';
import 'features/booking/confirm_screen.dart';
import 'features/booking/details_screen.dart';
import 'features/booking/doctor_screen.dart';
import 'features/booking/doctors_screen.dart';
import 'features/booking/done_screen.dart';
import 'features/booking/my_bookings_screen.dart';
import 'features/booking/other_person_screen.dart';
import 'features/booking/pay_screen.dart';
import 'features/booking/reschedule_screen.dart';
import 'features/booking/specialty_screen.dart';
import 'features/booking/time_screen.dart';
import 'features/common/name_screen.dart';
import 'features/common/shell.dart';
import 'features/common/verify_screen.dart';
import 'features/health/add_med_screen.dart';
import 'features/health/glucose_manual_screen.dart';
import 'features/health/glucose_scan_screen.dart';
import 'features/health/glucose_screen.dart';
import 'features/health/health_screen.dart';
import 'features/health/history_screen.dart';
import 'features/health/labs_screen.dart';
import 'features/health/meds_today_screen.dart';
import 'features/health/my_meds_screen.dart';
import 'features/health/visit_screen.dart';
import 'features/home/calling_screen.dart';
import 'features/home/home_screen.dart';
import 'features/home/menu_screen.dart';
import 'features/home/notifications_screen.dart';
import 'features/onboarding/coach_screen.dart';
import 'features/onboarding/login_screen.dart';
import 'features/onboarding/permissions_screen.dart';
import 'features/onboarding/reading_screen.dart';
import 'features/onboarding/welcome_screen.dart';
import 'features/onboarding/what_screen.dart';
import 'features/onboarding/who_screen.dart';
import 'features/profile/accessibility_screen.dart';
import 'features/profile/add_member_screen.dart';
import 'features/profile/family_screen.dart';
import 'features/profile/help_article_screen.dart';
import 'features/profile/help_screen.dart';
import 'features/profile/notification_settings_screen.dart';
import 'features/profile/personal_screen.dart';
import 'features/profile/profile_screen.dart';
import 'features/states/no_internet_screen.dart';
import 'ui.dart';

/// Бүх дэлгэцийн зам (route). Дэлгэц бүр өөрийн файлтай - хүн бүр зөвхөн өөрийн файлаа солино,
/// энэ файлыг өөрчлөх шаардлагагүй.
GoRoute _r(String path, Widget screen, {List<RouteBase> routes = const []}) =>
    GoRoute(path: path, builder: (_, __) => screen, routes: routes);

/// Нэвтрэх шаардлагатай хэсгүүд (AI, нүүр нэвтрэлгүй ажиллана)
const _protected = ['/health', '/profile/', '/book/confirm', '/book/other', '/book/pay', '/book/mine', '/book/detail', '/book/reschedule'];

GoRouter buildRouter(AppState app) => GoRouter(
      initialLocation: app.onboardingSeen ? '/home' : '/onboarding',
      refreshListenable: app,
      redirect: (context, state) {
        final loc = state.matchedLocation;
        if (!app.isSignedIn && _protected.any(loc.startsWith)) {
          final next = Uri.encodeComponent(state.uri.toString());
          return loc.startsWith('/book') ? '/book/login?next=$next' : '/login?next=$next';
        }
        return null;
      },
      routes: [
        // ---------- Нэвтрэх (base) ----------
        GoRoute(path: '/login', builder: (_, s) => LoginScreen(next: s.uri.queryParameters['next'] ?? '/home')),
        GoRoute(
          path: '/verify',
          builder: (_, s) => VerifyScreen(phone: s.uri.queryParameters['phone'] ?? '', next: s.uri.queryParameters['next'] ?? '/home'),
        ),

        GoRoute(path: '/name', builder: (_, s) => NameScreen(next: s.uri.queryParameters['next'] ?? '/home')),

        // ---------- 0 · Эхлэл (Namjilmaa) ----------
        _r('/onboarding', const WelcomeScreen()),
        _r('/onboarding/what', const WhatScreen()),
        _r('/onboarding/who', const WhoScreen()),
        _r('/onboarding/reading', const ReadingScreen()),
        _r('/onboarding/permissions', const PermissionsScreen()),
        _r('/coach', const CoachScreen()),

        // ---------- Tab-тай хэсэг ----------
        StatefulShellRoute.indexedStack(
          builder: (_, __, shell) => AppShell(shell: shell),
          branches: [
            StatefulShellBranch(routes: [_r('/home', const HomeScreen())]),
            StatefulShellBranch(routes: [
              _r('/book', const BookHomeScreen(), routes: [_r('mine', const MyBookingsScreen())]),
            ]),
            StatefulShellBranch(routes: [_r('/health', const HealthScreen())]),
            StatefulShellBranch(routes: [_r('/ai', const AiHomeScreen())]),
          ],
        ),

        // ---------- 1 · Нүүр (Anujin) ----------
        _r('/home/notifications', const NotificationsScreen()),
        // Зүүн талаас гарч ирдэг цэс: доорх нүүр дэлгэц бүдгэрч харагдана
        GoRoute(
          path: '/home/menu',
          pageBuilder: (_, __) => CustomTransitionPage(
            opaque: false,
            barrierColor: const Color(0x80000000),
            barrierDismissible: true,
            child: const MenuScreen(),
            transitionsBuilder: (_, anim, __, child) => SlideTransition(
              position: Tween(begin: const Offset(-1, 0), end: Offset.zero).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
              child: child,
            ),
          ),
        ),
        _r('/calling', const CallingScreen()),

        // ---------- 2 · AI (Namjilmaa) ----------
        _r('/ai/chat', const AiChatScreen()),
        _r('/ai/question', const AiQuestionScreen()),
        _r('/ai/result', const AiResultScreen()),
        _r('/ai/why', const AiWhyScreen()),
        _r('/ai/follow-up', const AiFollowUpScreen()),
        _r('/ai/saved', const AiSavedScreen()),
        _r('/ai/voice', const AiVoiceScreen()),

        // ---------- 3 · Цаг захиалга (Khuyagaa) ----------
        _r('/book/login', const BookLoginScreen()),
        _r('/book/specialty', const SpecialtyScreen()),
        _r('/book/doctors', const DoctorsScreen()),
        _r('/book/doctor', const DoctorScreen()),
        _r('/book/time', const TimeScreen()),
        _r('/book/details', const DetailsScreen()),
        _r('/book/confirm', const ConfirmScreen()),
        _r('/book/other', const OtherPersonScreen()),
        _r('/book/pay', const PayScreen()),
        _r('/book/done', const DoneScreen()),
        _r('/book/detail/:id', const BookingDetailScreen()),
        _r('/book/cancelled', const CancelledScreen()),
        _r('/book/reschedule/:id', const RescheduleScreen()),

        // ---------- 4 · Эрүүл мэнд ----------
        _r('/health/meds', const MedsTodayScreen()),
        _r('/health/meds/all', const MyMedsScreen()),
        _r('/health/meds/add', const AddMedScreen()),
        _r('/health/glucose', const GlucoseScreen()),
        _r('/health/glucose/scan', const GlucoseScanScreen()),
        _r('/health/glucose/manual', const GlucoseManualScreen()),
        _r('/health/history', const HistoryScreen()),
        _r('/health/visit', const VisitScreen()),
        _r('/health/labs', const LabsScreen()),

        // ---------- 5 · Профайл (Dashka) ----------
        _r('/profile', const ProfileScreen()),
        _r('/profile/personal', const PersonalScreen()),
        _r('/profile/family', const FamilyScreen()),
        _r('/profile/family/add', const AddMemberScreen()),
        GoRoute(
          path: '/profile/family/edit',
          // extra байхгүй бол (хуудас дахин ачаалсан) жагсаалт руу буцаана
          redirect: (_, s) => s.extra is FamilyMember ? null : '/profile/family',
          builder: (_, s) => AddMemberScreen(member: s.extra as FamilyMember),
        ),
        GoRoute(path: '/help/:topic', builder: (_, s) => HelpArticleScreen(topic: s.pathParameters['topic']!)),
        _r('/profile/notifications', const NotificationSettingsScreen()),
        _r('/profile/help', const HelpScreen()),
        _r('/profile/accessibility', const AccessibilityScreen()),

        // ---------- 6 · Алдаа (Dashka) ----------
        _r('/offline', const NoInternetScreen()),
      ],
      errorBuilder: (_, s) => TodoScreen(code: '404', title: s.uri.toString(), owner: '—'),
    );

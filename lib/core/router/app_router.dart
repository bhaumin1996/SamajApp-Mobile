import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/approval/presentation/approval_list_screen.dart';
import '../../features/auth/presentation/consent_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/otp_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/status_screen.dart';
import '../../features/directory/presentation/business_jobs_screen.dart';
import '../../features/events/presentation/events_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/loan/presentation/loan_screen.dart';
import '../../features/matrimony/presentation/matrimony_screen.dart';
import '../../features/members/presentation/directory_screen.dart';
import '../../features/notifications/presentation/notifications_inbox_screen.dart';
import '../../features/payments/presentation/donation_screen.dart';
import '../auth/auth_provider.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final loc = state.matchedLocation;
      final isPublic = loc == '/login' || loc == '/otp';

      if (!auth.isAuthenticated && !isPublic) {
        return '/login';
      }

      if (loc.startsWith('/admin') && !auth.hasPermission('members.approve')) {
        return '/home';
      }

      if (loc == '/home' && auth.isAuthenticated && !auth.isApproved) {
        return '/status';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => LoginScreen(
          onSendOtp: (identifier) async {
            if (identifier.isEmpty) return;
            final devOtp =
                await ref.read(authProvider.notifier).sendOtp(identifier);
            if (context.mounted) {
              context.push('/otp', extra: {
                'identifier': identifier,
                'devOtp': devOtp,
              });
            }
          },
        ),
      ),
      GoRoute(
        path: '/otp',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return OtpScreen(
            identifier: extra['identifier'] as String? ?? '',
            devOtpPreview: extra['devOtp'] as String?,
          );
        },
      ),
      GoRoute(
        path: '/consent',
        builder: (context, state) => const ConsentScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/status',
        builder: (context, state) => const StatusScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/directory',
        builder: (context, state) => const DirectoryScreen(),
      ),
      GoRoute(
        path: '/events',
        builder: (context, state) => const EventsScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsInboxScreen(),
      ),
      GoRoute(
        path: '/donate',
        builder: (context, state) => const DonationScreen(),
      ),
      GoRoute(
        path: '/loans',
        builder: (context, state) => const LoanScreen(),
      ),
      GoRoute(
        path: '/matrimony',
        builder: (context, state) => const MatrimonyScreen(),
      ),
      GoRoute(
        path: '/business',
        builder: (context, state) => const BusinessJobsScreen(),
      ),
      GoRoute(
        path: '/jobs',
        builder: (context, state) => const BusinessJobsScreen(showJobsFirst: true),
      ),
      GoRoute(
        path: '/admin/approvals',
        builder: (context, state) => const ApprovalListScreen(),
      ),
    ],
  );
});

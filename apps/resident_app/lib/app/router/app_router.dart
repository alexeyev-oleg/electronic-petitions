import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/application/auth_controller.dart';
import '../../features/auth/presentation/screens/auth_gate_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/kyc_verification_screen.dart';
import '../../features/auth/presentation/screens/phone_verification_screen.dart';
import '../../features/complaints/presentation/screens/complaint_create_screen.dart';
import '../../features/complaints/presentation/screens/complaint_detail_screen.dart';
import '../../features/complaints/presentation/screens/complaints_list_screen.dart';
import '../../features/enforcement/application/enforcement_report_draft.dart';
import '../../features/enforcement/presentation/screens/enforcement_evidence_review_screen.dart';
import '../../features/enforcement/presentation/screens/enforcement_report_create_screen.dart';
import '../../features/enforcement/presentation/screens/enforcement_report_detail_screen.dart';
import '../../features/enforcement/presentation/screens/enforcement_reports_list_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/help/presentation/screens/about_screen.dart';
import '../../features/help/presentation/screens/contact_feedback_screen.dart';
import '../../features/help/presentation/screens/faq_screen.dart';
import '../../features/help/presentation/screens/help_screen.dart';
import '../../features/location/presentation/screens/location_confirm_screen.dart';
import '../../core/models/location_confirm_payload.dart';
import '../../features/notifications/presentation/screens/inbox_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/onboarding/presentation/screens/splash_screen.dart';
import '../../features/petitions/presentation/screens/my_petitions_screen.dart';
import '../../features/petitions/presentation/screens/petition_create_screen.dart';
import '../../features/petitions/presentation/screens/petition_detail_screen.dart';
import '../../features/petitions/presentation/screens/petition_status_screen.dart';
import '../../features/petitions/presentation/screens/petitions_list_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/requests/presentation/screens/my_requests_screen.dart';
import '../../features/shell/presentation/app_shell.dart';

/// Routes behind sign-in: the four tabs and everything inside them, plus the
/// creation screens that open over the tabs.
const _signedInPrefixes = [
  '/home',
  '/petitions',
  '/requests',
  '/profile',
  '/complaints',
  '/enforcement',
  '/location',
];

final appRouterProvider = Provider<GoRouter>(
  (ref) => buildAppRouter(auth: ref.read(authControllerProvider)),
);

/// Builds the app router. Tabs (stage 4.1b), each with its own stack:
/// Home `/home`, Initiatives `/petitions`, My requests `/requests`,
/// Profile `/profile`. Creation, sign-in and verification screens are
/// top-level routes outside the shell, so the bottom menu is hidden there.
GoRouter buildAppRouter({
  required AuthController auth,
  String initialLocation = '/',
}) {
  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: auth,
    redirect: (context, state) {
      if (auth.isLoading) {
        return null; // the session is still being read; asked again when ready
      }
      final path = state.matchedLocation;
      if (!auth.isAuthenticated &&
          _signedInPrefixes.any((prefix) => path.startsWith(prefix))) {
        return '/auth';
      }
      if (auth.isAuthenticated && path == '/auth') {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/auth',
        builder: (context, state) => const AuthGateScreen(),
      ),
      GoRoute(
        path: '/auth/verify-phone',
        builder: (context, state) => const PhoneVerificationScreen(),
      ),
      GoRoute(
        path: '/auth/kyc',
        builder: (context, state) => const KycVerificationScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      // Creation screens: over the tabs, no bottom menu. They come before the
      // tab routes so that `/petitions/create` is not read as a petition id.
      GoRoute(
        path: '/petitions/create',
        builder: (context, state) =>
            PetitionCreateScreen(draftId: state.uri.queryParameters['draft']),
      ),
      // Status scale of an initiative; before the tab routes so that `status`
      // is not read as a petition id.
      GoRoute(
        path: '/petitions/:petitionId/status',
        builder: (context, state) => PetitionStatusScreen(
          petitionId: state.pathParameters['petitionId']!,
        ),
      ),
      GoRoute(
        path: '/complaints/create',
        builder: (context, state) => const ComplaintCreateScreen(),
      ),
      GoRoute(
        path: '/enforcement/create',
        builder: (context, state) => const EnforcementReportCreateScreen(),
      ),
      GoRoute(
        path: '/enforcement/review',
        builder: (context, state) => EnforcementEvidenceReviewScreen(
          draft: state.extra! as EnforcementReportDraft,
        ),
      ),
      GoRoute(
        path: '/location/confirm',
        builder: (context, state) => LocationConfirmScreen(
          payload: state.extra! as LocationConfirmPayload,
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
                routes: [
                  GoRoute(
                    path: 'inbox',
                    builder: (context, state) => const InboxScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/petitions',
                builder: (context, state) => const PetitionsListScreen(),
                routes: [
                  GoRoute(
                    path: ':petitionId',
                    builder: (context, state) => PetitionDetailScreen(
                      petitionId: state.pathParameters['petitionId']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/requests',
                builder: (context, state) => const MyRequestsScreen(),
                routes: [
                  GoRoute(
                    path: 'petitions',
                    builder: (context, state) => const MyPetitionsScreen(),
                    routes: [
                      GoRoute(
                        path: ':petitionId',
                        builder: (context, state) => PetitionDetailScreen(
                          petitionId: state.pathParameters['petitionId']!,
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'complaints',
                    builder: (context, state) => const ComplaintsListScreen(),
                    routes: [
                      GoRoute(
                        path: ':complaintId',
                        builder: (context, state) => ComplaintDetailScreen(
                          complaintId: state.pathParameters['complaintId']!,
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'enforcement',
                    builder: (context, state) =>
                        const EnforcementReportsListScreen(),
                    routes: [
                      GoRoute(
                        path: ':reportId',
                        builder: (context, state) =>
                            EnforcementReportDetailScreen(
                          reportId: state.pathParameters['reportId']!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'help',
                    builder: (context, state) => const HelpScreen(),
                    routes: [
                      GoRoute(
                        path: 'faq',
                        builder: (context, state) => const FaqScreen(),
                      ),
                      GoRoute(
                        path: 'about',
                        builder: (context, state) => const AboutScreen(),
                      ),
                      GoRoute(
                        path: 'contact',
                        builder: (context, state) =>
                            const ContactFeedbackScreen(),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

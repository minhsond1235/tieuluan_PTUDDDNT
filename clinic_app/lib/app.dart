import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_colors.dart';
import 'core/constants/app_text_styles.dart';
import 'core/services/socket_service.dart';
import 'features/appointments/data/models/appointment_model.dart';
import 'features/appointments/presentation/screens/appointment_detail_screen.dart';
import 'features/appointments/presentation/screens/appointments_screen.dart';
import 'features/appointments/presentation/screens/booking_screen.dart';
import 'features/appointments/providers/appointments_provider.dart';
import 'features/auth/presentation/screens/forgot_password_screen.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/auth/presentation/screens/otp_verify_screen.dart';
import 'features/auth/presentation/screens/register_screen.dart';
import 'features/auth/presentation/screens/reset_password_screen.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/doctors/data/models/doctor_model.dart';
import 'features/doctors/presentation/screens/doctor_detail_screen.dart';
import 'features/doctors/presentation/screens/doctors_list_screen.dart';
import 'features/doctors/providers/doctors_provider.dart';
import 'features/home/presentation/screens/home_screen.dart';
import 'features/home/providers/home_provider.dart';
import 'features/notifications/presentation/screens/notifications_screen.dart';
import 'features/notifications/providers/notifications_provider.dart';
import 'features/prescriptions/data/models/prescription_model.dart';
import 'features/prescriptions/presentation/screens/prescription_detail_screen.dart';
import 'features/prescriptions/presentation/screens/prescriptions_list_screen.dart';
import 'features/prescriptions/providers/prescriptions_provider.dart';
import 'features/profile/presentation/screens/profile_screen.dart';
import 'features/profile/providers/profile_provider.dart';
import 'features/reviews/providers/reviews_provider.dart';
import 'features/splash/presentation/screens/splash_screen.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final AuthProvider _authProvider;
  late final NotificationsProvider _notificationsProvider;
  late final GoRouter _router;
  final _socketService = SocketService();

  @override
  void initState() {
    super.initState();
    _authProvider = AuthProvider();
    _notificationsProvider = NotificationsProvider();
    _router = _buildRouter();
    _authProvider.addListener(_onAuthChanged);
  }

  void _onAuthChanged() {
    if (_authProvider.isAuthenticated) {
      _socketService.setNotificationCallback(
        _notificationsProvider.addNotification,
      );
      _socketService.connect();
      _notificationsProvider.fetchUnreadCount();
    } else {
      _socketService.setNotificationCallback(null);
      _socketService.disconnect();
    }
  }

  GoRouter _buildRouter() {
    return GoRouter(
      initialLocation: '/',
      refreshListenable: _authProvider,
      redirect: (context, state) {
        final status = _authProvider.status;
        final path = state.matchedLocation;

        if (status == AuthStatus.initial) return null;

        final publicPaths = [
          '/', '/login', '/register',
          '/forgot-password', '/reset-password', '/verify-email',
        ];
        final isPublic = publicPaths.any((p) => path.startsWith(p));

        if (status == AuthStatus.authenticated) {
          if (path == '/' || path == '/login' || path == '/register') {
            return '/home';
          }
          return null;
        } else {
          if (!isPublic) return '/login';
          return null;
        }
      },
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/register',
          builder: (context, state) => const RegisterScreen(),
        ),
        GoRoute(
          path: '/verify-email',
          builder: (context, state) => OtpVerifyScreen(
            email: state.extra as String,
          ),
        ),
        GoRoute(
          path: '/forgot-password',
          builder: (context, state) => const ForgotPasswordScreen(),
        ),
        GoRoute(
          path: '/reset-password',
          builder: (context, state) => ResetPasswordScreen(
            email: state.extra as String,
          ),
        ),
        // ── Prescriptions (pushed from anywhere) ───────────────
        GoRoute(
          path: '/prescriptions',
          builder: (context, state) => const PrescriptionsListScreen(),
          routes: [
            GoRoute(
              path: ':id',
              builder: (context, state) {
                final extra = state.extra;
                return PrescriptionDetailScreen(
                  prescriptionId: state.pathParameters['id']!,
                  preloaded: extra is PrescriptionModel ? extra : null,
                );
              },
            ),
          ],
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              HomeShell(navigationShell: navigationShell),
          branches: [
            // ── Branch 0: Home ──────────────────────────────────
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/home',
                  builder: (context, state) => const HomeTab(),
                  routes: [
                    GoRoute(
                      path: 'doctors',
                      builder: (context, state) =>
                          const DoctorsListScreen(),
                    ),
                    GoRoute(
                      path: 'doctors/:id',
                      builder: (context, state) {
                        final extra = state.extra;
                        return DoctorDetailScreen(
                          doctorId: state.pathParameters['id']!,
                          preloadedDoctor:
                              extra is DoctorModel ? extra : null,
                        );
                      },
                      routes: [
                        GoRoute(
                          path: 'book',
                          builder: (context, state) {
                            final doctor = state.extra as DoctorModel;
                            return BookingScreen(doctor: doctor);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            // ── Branch 1: Appointments ──────────────────────────
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/appointments',
                  builder: (context, state) =>
                      const AppointmentsScreen(),
                  routes: [
                    GoRoute(
                      path: ':id',
                      builder: (context, state) {
                        final extra = state.extra;
                        return AppointmentDetailScreen(
                          appointmentId: state.pathParameters['id']!,
                          appointment: extra is AppointmentModel
                              ? extra
                              : null,
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
            // ── Branch 2: Notifications ─────────────────────────
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/notifications',
                  builder: (context, state) =>
                      const NotificationsScreen(),
                ),
              ],
            ),
            // ── Branch 3: Profile ───────────────────────────────
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/profile',
                  builder: (context, state) => const ProfileScreen(),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  @override
  void dispose() {
    _authProvider.removeListener(_onAuthChanged);
    _socketService.disconnect();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _authProvider),
        ChangeNotifierProvider.value(value: _notificationsProvider),
        ChangeNotifierProvider(create: (_) => HomeProvider()),
        ChangeNotifierProvider(create: (_) => DoctorsProvider()),
        ChangeNotifierProvider(create: (_) => AppointmentsProvider()),
        ChangeNotifierProvider(create: (_) => PrescriptionsProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => ReviewsProvider()),
      ],
      child: MaterialApp.router(
        title: 'ClinicBook',
        debugShowCheckedModeBanner: false,
        routerConfig: _router,
        theme: _buildTheme(),
      ),
    );
  }

  ThemeData _buildTheme() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.surface,
        error: AppColors.error,
      ),
      scaffoldBackgroundColor: AppColors.background,
      textTheme: GoogleFonts.interTextTheme(),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: AppTextStyles.subHeading,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.primaryLight,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppTextStyles.caption.copyWith(
                  color: AppColors.primary, fontWeight: FontWeight.w600)
              : AppTextStyles.caption,
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? const IconThemeData(color: AppColors.primary)
              : const IconThemeData(color: AppColors.textSecondary),
        ),
        elevation: 4,
      ),
      dividerTheme: const DividerThemeData(color: AppColors.divider),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/injection.dart';
import 'core/session/session_manager.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/usecases/login_usecase.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'features/auth/presentation/bloc/auth_state.dart';
import 'features/maintenance/presentation/bloc/membership_bloc.dart';
import 'router/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await setupDependencies();

  final sessionManager = SessionManager();
  final authRepository = AuthRepositoryImpl();
  final loginUseCase = LoginUseCase(authRepository);

  final authBloc = AuthBloc(
    loginUseCase: loginUseCase,
    sessionManager: sessionManager,
  )..add(AppStarted());

  runApp(EventManagementApp(authBloc: authBloc));
}

class EventManagementApp extends StatefulWidget {
  final AuthBloc authBloc;
  const EventManagementApp({super.key, required this.authBloc});

  @override
  State<EventManagementApp> createState() => _EventManagementAppState();
}

class _EventManagementAppState extends State<EventManagementApp> {
  late final _router = AppRouter.router(widget.authBloc);

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: widget.authBloc,
      child: BlocProvider(
        // MembershipBloc available app-wide
        create: (_) => sl<MembershipBloc>(),
        child: BlocBuilder<AuthBloc, AuthState>(
          bloc: widget.authBloc,
          builder: (context, state) {
            if (state is AuthInitial) {
              return const MaterialApp(
                debugShowCheckedModeBanner: false,
                home: _SplashScreen(),
              );
            }
            return MaterialApp.router(
              title: 'Event Management System',
              debugShowCheckedModeBanner: false,
              theme: _buildTheme(),
              routerConfig: _router,
            );
          },
        ),
      ),
    );
  }

  ThemeData _buildTheme() {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      useMaterial3: true,
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF0F0E1E),
        indicatorColor: const Color(0xFFD4AF37).withOpacity(0.15),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              fontSize: 11,
              color: Color(0xFFD4AF37),
              fontWeight: FontWeight.w600,
            );
          }
          return const TextStyle(fontSize: 11, color: Colors.white38);
        }),
      ),
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF1A1040),
                border: Border.all(
                  color: const Color(0xFFD4AF37).withOpacity(0.6),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFD4AF37).withOpacity(0.2),
                    blurRadius: 24,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Icon(
                Icons.event_note_rounded,
                size: 36,
                color: Color(0xFFD4AF37),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'EVENT MANAGEMENT',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 3.0,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'SYSTEM',
              style: TextStyle(
                fontSize: 11,
                color: Color(0xFFD4AF37),
                letterSpacing: 5.0,
              ),
            ),
            const SizedBox(height: 40),
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Color(0xFFD4AF37),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
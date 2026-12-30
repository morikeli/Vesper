import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vesper/features/auth/presentation/views/auth_gate.dart';
import 'package:vesper/features/home/domain/repositories/home_repository.dart';
import 'package:vesper/features/home/presentation/bloc/home_bloc.dart';
import 'package:vesper/features/home/presentation/bloc/home_event.dart';
import 'package:vesper/features/home/presentation/views/home_screen.dart';
import 'package:vesper/features/playback/domain/repositories/playback_repository.dart';

import 'core/routes/app_routes.dart';
import 'features/auth/presentation/bloc/auth_state.dart';
import 'features/auth/presentation/views/login_screen.dart';
import 'features/auth/presentation/views/signup_screen.dart';
import 'features/auth/presentation/views/verify_otp_screen.dart';
import 'features/upload/domain/repositories/upload_repository.dart';
import 'features/upload/presentation/bloc/upload_bloc.dart';
import 'features/upload/presentation/views/upload_video_screen.dart';
import 'shared/theme/app_theme.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';

class VesperApp extends StatelessWidget {
  const VesperApp({
    super.key,
    required this.authBloc,
    required this.homeRepository,
    required this.videoPlaybackRepository,
    required this.createUploadRepository,
  });

  final AuthBloc authBloc;
  final HomeRepository homeRepository;
  final PlaybackRepository videoPlaybackRepository;
  final UploadRepository Function(String userId) createUploadRepository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: authBloc,
      child: MaterialApp(
        title: 'Vesper',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        home: AuthGate(),
        routes: {
          AppRoutes.login: (context) => LoginScreen(
            onUseOtp: () {},
            onCreateAccount: () {
              Navigator.pushNamed(context, AppRoutes.signup);
            },
            onAuthenticated: () {
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.home,
                (route) => false,
              );
            },
          ),
          AppRoutes.signup: (context) => SignupScreen(
            onSignIn: () {
              Navigator.pop(context);
            },
            onVerificationRequired: (email) {
              Navigator.pushReplacementNamed(
                context,
                AppRoutes.verifyOtp,
                arguments: email,
              );
            },
          ),
        },

        onGenerateRoute: (settings) {
          // verify OTP
          if (settings.name == AppRoutes.verifyOtp) {
            final email = settings.arguments as String;

            return MaterialPageRoute(
              settings: settings,
              builder: (context) => VerifyOtpScreen(
                emailAddress: email,

                onResend: () {
                  // TODO: Dispatch resend verification code event.
                },

                onChangeAddress: () {
                  Navigator.pop(context);
                },

                onBack: () {
                  Navigator.pop(context);
                },

                onVerified: () {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.login,
                    (route) => false,
                  );
                },
              ),
            );
          }

          // homescreen
          if (settings.name == AppRoutes.home) {
            final authState = authBloc.state;

            if (authState is! IsAuthenticated) {
              return MaterialPageRoute(
                settings: settings,
                builder: (_) => const Scaffold(
                  body: Center(child: Text('Please sign in to continue.')),
                ),
              );
            }

            final userId = authState.response.userId;

            if (userId == null || userId.isEmpty) {
              return MaterialPageRoute(
                settings: settings,
                builder: (_) => const Scaffold(
                  body: Center(
                    child: Text('Unable to identify the authenticated user.'),
                  ),
                ),
              );
            }

            return MaterialPageRoute(
              settings: settings,
              builder: (context) => BlocProvider(
                create: (_) =>
                    HomeBloc(homeRepository: homeRepository)
                      ..add(FeedIsLoading()),
                child: HomeScreen(
                  videoPlaybackRepo: videoPlaybackRepository,
                  userId: userId,
                ),
              ),
            );
          }

          // upload screen
          if (settings.name == AppRoutes.uploadVideo) {
            final userId = settings.arguments as String;

            return MaterialPageRoute<bool>(
              settings: settings,
              builder: (context) => BlocProvider<UploadBloc>(
                create: (_) => UploadBloc(
                  uploadRepository: createUploadRepository(userId),
                ),
                child: const UploadVideoScreen(),
              ),
            );
          }

          return null;
        },
      ),
    );
  }
}

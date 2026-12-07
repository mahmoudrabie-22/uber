import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uber/core/di/dependency_injection.dart';
import 'package:uber/features/role/presentation/role_gate.dart';
import 'package:uber/features/signup/business_logic/auth_phone/auth_phone_cubit.dart';
import 'package:uber/features/signup/business_logic/get_countries_cubit/get_all_countries_cubit.dart';
import 'package:uber/features/signup/business_logic/google_auth_cubit/google_auth_cubit.dart';
import 'package:uber/features/signup/business_logic/repositories/auth_phone_repository.dart';
import 'package:uber/features/signup/business_logic/repositories/get_countries_repository.dart';
import 'package:uber/features/signup/business_logic/repositories/google_auth_repository.dart';
import 'package:uber/features/signup/data/services/phone_auth_service.dart';
import 'package:uber/features/signup/presentation/screens/signup_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) {
          return const RoleGate();
        }

        return MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (context) => GetAllCountriesCubit(
                getCountriesRepository: getIt<GetCountriesRepository>(),
              ),
            ),
            BlocProvider(
              create: (context) => AuthPhoneCubit(
                authPhoneRepository: AuthPhoneRepository(
                  phoneAuthService: getIt<PhoneAuthService>(),
                ),
              ),
            ),
            BlocProvider(
              create: (context) => GoogleAuthCubit(
                googleAuthRepository: getIt<GoogleAuthRepository>(),
              ),
            ),
          ],
          child: const SignupScreen(),
        );
      },
    );
  }
}

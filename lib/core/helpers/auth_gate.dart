import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uber/core/di/dependency_injection.dart';
import 'package:uber/features/home/business_logic/location/location_cubit.dart';
import 'package:uber/features/home/presentation/widgets/navigation_widget.dart';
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
          return const NavigationWidget();
        }

        return const SignupScreen();
      },
    );
  }
}

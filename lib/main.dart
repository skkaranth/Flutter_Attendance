// D:/DDrive/flutter/Flutter_one/lib/main.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertest/actual/views/attendance_screen.dart';
import 'package:fluttertest/actual/views/login_screen.dart';
import 'package:fluttertest/actual/viewmodel/login_viewmodel.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait mode only
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const AuthCheckScreen(),
    );
  }
}

/// ✅ Define provider outside the widget
final authStateProvider = FutureProvider<bool>((ref) async {
  final loginViewModel = ref.read(loginViewModelProvider.notifier);
  return await loginViewModel.isLoggedIn();
});

/// This widget checks authentication state and redirects accordingly
class AuthCheckScreen extends ConsumerWidget {
  const AuthCheckScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return authState.when(
      data: (isLoggedIn) {
        if (isLoggedIn) {
          return const AttendanceScreen();
        } else {
          return const LoginScreen();
        }
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (err, stack) {
        debugPrint('Auth check failed: $err');
        return const LoginScreen();
      },
    );
  }
}

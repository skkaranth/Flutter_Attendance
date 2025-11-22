import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../viewmodel/login_viewmodel.dart';
import 'attendance_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _mobileController = TextEditingController();

  @override
  void dispose() {
    _mobileController.dispose();
    super.dispose();
  }

  void _onLoginPressed() {
    // Hide keyboard
    FocusScope.of(context).unfocus();

    if (_formKey.currentState!.validate()) {
      ref
          .read(loginViewModelProvider.notifier)
          .login(_mobileController.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    // Listen to the provider for side-effects like navigation or showing snackbars
    ref.listen(loginViewModelProvider, (previous, next) {
      // Use maybeWhen for cleaner state handling
      next.maybeWhen(
        data: (response) {
          if (response == null) return;
          if (response.success && response.token != null) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const AttendanceScreen()),
            );
          } else {
            // Handle unsuccessful login responses
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text(response.message), backgroundColor: Colors.red),
            );
          }
        },
        error: (err, _) {
          debugPrint('*****Login error: $err');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(err.toString()), backgroundColor: Colors.red),
          );
        },
        orElse: () {},
      );
    });

    // Watch the state here to get the isLoading value
    final loginState = ref.watch(loginViewModelProvider);
    final isLoading = loginState.isLoading;

    return Scaffold(
      // ✅ 1. Wrap the UI in a Stack to allow for an overlay
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    '',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  const SizedBox(height: 40),
                  TextFormField(
                    controller: _mobileController,
                    decoration: const InputDecoration(
                      labelText: 'Enter 10-digit Mobile Number',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.phone_android),
                    ),
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Mobile number is required';
                      }
                      if (!RegExp(r'^[0-9]{10}$').hasMatch(value)) {
                        return 'Enter a valid 10-digit number';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    // Use the _onLoginPressed helper function
                    onPressed: isLoading ? null : _onLoginPressed,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                      backgroundColor: Colors.deepPurpleAccent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    // ✅ 2. The button child is now just the simple Text widget
                    child: const Text('Login', style: TextStyle(fontSize: 18)),
                  ),
                ],
              ),
            ),
          ),
          // ✅ 3. Add the full-screen loading overlay
          if (isLoading)
            Container(
              // Semi-transparent black background
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                // Centered circular progress indicator
                child: CircularProgressIndicator(
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

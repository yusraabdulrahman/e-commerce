import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Auth Demo")),
      body: Center(
        child: Consumer<AuthProvider>(
          builder: (context, auth, child) {
            if (auth.status == AuthStatus.authenticated) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Welcome back!"),
                  ElevatedButton(
                    onPressed: () => auth.logout(),
                    child: const Text("Logout"),
                  ),
                ],
              );
            } else if (auth.isLoggingIn) {
              return const CircularProgressIndicator();
            } else {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(auth.loginError ?? "Please log in"),
                  ElevatedButton(
                    onPressed: () =>
                        auth.login(username: "demo", password: "password"),
                    child: const Text("Login"),
                  ),
                ],
              );
            }
          },
        ),
      ),
    );
  }
}

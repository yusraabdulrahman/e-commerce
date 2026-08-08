import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Login")),
      body: Center(
        child: Consumer<AuthProvider>(
          builder: (context, auth, child) {
            if (auth.status == AuthStatus.authenticated) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Welcome back!"),
                  ElevatedButton(
                    onPressed: () => auth.logout(),
                    child: const Text("Logout"),
                  ),
                ],
              );
            } else if (auth.isLoggingIn) {
              return const CircularProgressIndicator();
            } else {
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextField(
                      controller: _usernameController,
                      decoration: const InputDecoration(labelText: "Username"),
                    ),
                    TextField(
                      controller: _passwordController,
                      decoration: const InputDecoration(labelText: "Password"),
                      obscureText: true,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        auth.login(
                          username: _usernameController.text,
                          password: _passwordController.text,
                        );
                      },
                      child: const Text("Login"),
                    ),
                    if (auth.loginError != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        auth.loginError!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ],
                  ],
                ),
              );
            }
          },
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'task_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatelessWidget {
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final auth = AuthService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Login")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(controller: emailCtrl, decoration: InputDecoration(labelText: "Email")),
            SizedBox(height: 16),
            TextField(controller: passCtrl, decoration: InputDecoration(labelText: "Password"), obscureText: true),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: () async {
                print("Login button pressed");

                if (emailCtrl.text.isEmpty || passCtrl.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Please fill all fields")),
                  );
                  return;
                }

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Logging in...")),
                );

                final ok = await auth.login(emailCtrl.text, passCtrl.text);

                if (ok) {
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => TaskScreen()));
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Login failed. Check console for errors.")),
                  );
                }
              },
              child: Text("Login"),
            ),
            SizedBox(height: 8),
            TextButton(
              onPressed: () {
                print("Navigate to register");
                Navigator.push(context, MaterialPageRoute(builder: (_) => RegisterScreen()));
              },
              child: Text("Register"),
            )
          ],
        ),
      ),
    );
  }
}

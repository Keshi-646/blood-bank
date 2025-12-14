import 'package:flutter/material.dart';
import 'core/repo.dart';

class LoginDemo extends StatefulWidget {
  @override
  State<LoginDemo> createState() => _LoginDemoState();
}

class _LoginDemoState extends State<LoginDemo> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  bool _isValidEmail(String v) {
    final email = v.trim();
    final re = RegExp(r'^[\w\.-]+@[\w-]+\.[A-Za-z]{2,}$');
    return re.hasMatch(email);
  }

  bool _isStrongPassword(String v) {
    if (v.length < 8) return false;
    if (!RegExp(r'[A-Z]').hasMatch(v)) return false;
    if (!RegExp(r'[a-z]').hasMatch(v)) return false;
    if (!RegExp(r'[0-9]').hasMatch(v)) return false;
    return true;
  }

  void _login() {
    if (!_formKey.currentState!.validate()) return;

    final err = AppRepo.I.login(
      name: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      password: _passwordCtrl.text,
    );

    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(
        title: const Text("LOGIN PAGE", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFFFDFBFB),
      ),
      body: SingleChildScrollView(
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            children: <Widget>[
              const SizedBox(height: 16),
              Center(
                child: SizedBox(
                  width: 200, height: 100,
                  child: Image.network(
                    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRLKPfCULqTgstNGAtJiMEYUF1OofxE5tJpUw&s',
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              // Name
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 100, vertical: 6),
                child: TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Name (as registered)',
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null,
                ),
              ),

              // Email
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 100, vertical: 6),
                child: TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Email',
                    hintText: 'you@example.com',
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Email is required';
                    if (!_isValidEmail(v)) return 'Enter a valid email';
                    return null;
                  },
                ),
              ),

              // Password
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 100, vertical: 6),
                child: TextFormField(
                  controller: _passwordCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Password',
                    hintText: 'Min 8 chars, A-Z, a-z, 0-9',
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Password is required';
                    if (!_isStrongPassword(v)) return 'Use 8+ chars with A-Z, a-z, 0-9';
                    return null;
                  },
                ),
              ),

              const SizedBox(height: 10),
              SizedBox(
                height: 60, width: 200,
                child: Padding(
                  padding: const EdgeInsets.only(top: 10.0),
                  child: ElevatedButton(
                    onPressed: _login,
                    child: const Text('Log in', style: TextStyle(color: Colors.black, fontSize: 20)),
                  ),
                ),
              ),

              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Create new account? "),
                  TextButton(
                    onPressed: () => Navigator.pushReplacementNamed(context, '/register'),
                    child: const Text("Register here"),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_wisata_candi_2627_51/providers/auth_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _namaController = TextEditingController();

  String _errorText = "";
  bool _obscurePassword = true;

  void SignUp() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String nama = _namaController.text.trim();
    String userName = _usernameController.text.trim();
    String password = _passwordController.text.trim();

    // Validasi minimal panjang password dan karakter khusus
    if (password.length < 8 ||
        !password.contains(RegExp(r'[A-Z]')) ||
        !password.contains(RegExp(r'[0-9]')) ||
        !password.contains(RegExp(r'[a-z]')) ||
        !password.contains(RegExp(r'[!@#$%^&*(){}]'))) {
      setState(() {
        _errorText =
            "Password harus berisi 8 karakter (ada huruf kapital, huruf kecil dan karakter khusus)";
      });
      return;
    }

    setState(() {
      _errorText = "";
    });

    // print(
    //   "Sign Up dengan Nama: $nama, Username: $userName, Password: $password",
    // );
    prefs.setString('nama', nama);
    prefs.setString('username', userName);
    prefs.setString('password', password);

    Navigator.pushNamed(context, '/signin');
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _namaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign Up')),

      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),

            child: Form(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Input Nama
                  TextFormField(
                    controller: _namaController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Pengguna',
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Input Username
                  TextFormField(
                    controller: _usernameController,
                    decoration: const InputDecoration(
                      labelText: 'Username',
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Input Password
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      labelText: "Kata Sandi",
                      border: const OutlineInputBorder(),

                      errorText: _errorText.isNotEmpty ? _errorText : null,

                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },

                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Tombol Sign Up
                  ElevatedButton(
                    onPressed: SignUp,
                    child: const Text('Sign Up'),
                  ),

                  const SizedBox(height: 20),

                  // Navigasi Login
                  RichText(
                    text: TextSpan(
                      text: 'Belum punya akun? ',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.deepPurple,
                      ),

                      children: [
                        TextSpan(
                          text: 'Register di sini.',
                          style: const TextStyle(
                            color: Colors.blue,
                            decoration: TextDecoration.underline,
                          ),

                          recognizer:
                              TapGestureRecognizer()
                                ..onTap = () {
                                  Navigator.pushNamed(context, '/signin');
                                },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

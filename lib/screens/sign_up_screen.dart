import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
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

  Future<void> _signUp() async {
    final String nama = _namaController.text.trim();
    final String userName = _usernameController.text.trim();
    final String password = _passwordController.text.trim();

    if (nama.isEmpty || userName.isEmpty) {
      setState(() {
        _errorText = "Nama dan username tidak boleh kosong.";
      });
      return;
    }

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

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final EncryptedSharedPreferences encryptedPrefs =
        EncryptedSharedPreferences();

    // 1. Buat Key (32 byte) dan IV (16 byte) acak
    final encrypt.Key key = encrypt.Key.fromLength(32);
    final encrypt.IV iv = encrypt.IV.fromLength(16);
    final encrypter = encrypt.Encrypter(encrypt.AES(key));

    // 2. Enkripsi nama, username, dan password
    final encryptedNama = encrypter.encrypt(nama, iv: iv);
    final encryptedUsername = encrypter.encrypt(userName, iv: iv);
    final encryptedPassword = encrypter.encrypt(password, iv: iv);

    // 3. Simpan hasil enkripsi (Base64) ke EncryptedSharedPreferences
    await encryptedPrefs.setString('nama', encryptedNama.base64);
    await encryptedPrefs.setString('username', encryptedUsername.base64);
    await encryptedPrefs.setString('password', encryptedPassword.base64);

    // 4. Simpan Key dan IV (Base64) ke SharedPreferences biasa untuk dekripsi saat Sign In
    await prefs.setString('key', key.base64);
    await prefs.setString('iv', iv.base64);

    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/signin');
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
                    onPressed: _signUp,
                    child: const Text('Sign Up'),
                  ),
                  const SizedBox(height: 20),

                  // Navigasi Login
                  RichText(
                    text: TextSpan(
                      text: 'Sudah punya akun? ',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.deepPurple,
                      ),
                      children: [
                        TextSpan(
                          text: 'Login di sini.',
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

import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final EncryptedSharedPreferences _encryptedPrefs =
      EncryptedSharedPreferences();

  String _errorText = "";
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _loadAndDecryptCredentials();
  }

  Future<Map<String, String>> _retrieveEncryptedCredentials() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final String encryptedUsername = await _encryptedPrefs.getString(
      'username',
    );
    final String encryptedPassword = await _encryptedPrefs.getString(
      'password',
    );
    final String? keyString = prefs.getString('key');
    final String? ivString = prefs.getString('iv');

    if (encryptedUsername.isEmpty ||
        encryptedPassword.isEmpty ||
        keyString == null ||
        ivString == null) {
      return {};
    }

    final encrypt.Key key = encrypt.Key.fromBase64(keyString);
    final encrypt.IV iv = encrypt.IV.fromBase64(ivString);
    final encrypter = encrypt.Encrypter(encrypt.AES(key));

    final String decryptedUsername = encrypter.decrypt64(
      encryptedUsername,
      iv: iv,
    );
    final String decryptedPassword = encrypter.decrypt64(
      encryptedPassword,
      iv: iv,
    );

    return {'username': decryptedUsername, 'password': decryptedPassword};
  }

  Future<void> _loadAndDecryptCredentials() async {
    try {
      final credentials = await _retrieveEncryptedCredentials();
      if (credentials.isNotEmpty) {
        setState(() {
          _usernameController.text = credentials['username'] ?? '';
          _passwordController.text = credentials['password'] ?? '';
        });
      }
    } catch (e) {
      debugPrint('Gagal mendekripsi data: $e');
    }
  }

  Future<void> _signIn() async {
    final String enteredUsername = _usernameController.text.trim();
    final String enteredPassword = _passwordController.text.trim();

    if (enteredUsername.isEmpty || enteredPassword.isEmpty) {
      setState(() {
        _errorText = "Nama pengguna dan kata sandi tidak boleh kosong.";
      });
      return;
    }

    try {
      // Ambil kredensial asli yang sudah didekripsi
      final credentials = await _retrieveEncryptedCredentials();
      final String savedUsername = credentials['username'] ?? '';
      final String savedPassword = credentials['password'] ?? '';

      if (savedUsername == enteredUsername &&
          savedPassword == enteredPassword) {
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isSignedIn', true);

        if (!mounted) return;
        setState(() {
          _errorText = "";
        });

        // Cukup panggil satu rute tujuan saja
        Navigator.pushReplacementNamed(context, '/');
      } else {
        setState(() {
          _errorText = "Nama pengguna atau kata sandi salah.";
        });
      }
    } catch (e) {
      setState(() {
        _errorText = "Terjadi kesalahan saat memverifikasi akun.";
      });
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign In')),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  TextFormField(
                    controller: _usernameController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Pengguna',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _passwordController,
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
                    obscureText: _obscurePassword,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _signIn,
                    child: const Text('Sign In'),
                  ),
                  const SizedBox(height: 20),
                  RichText(
                    text: TextSpan(
                      text: 'Belum punya akun? ',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.deepPurple,
                      ),
                      children: [
                        TextSpan(
                          text: 'Daftar di sini.',
                          style: const TextStyle(
                            color: Colors.blue,
                            decoration: TextDecoration.underline,
                          ),
                          recognizer:
                              TapGestureRecognizer()
                                ..onTap = () {
                                  Navigator.pushNamed(context, '/signup');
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

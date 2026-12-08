// lib/ui/auth/login_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/bloom_theme.dart'; // Pakai tema Bloom
import '../../providers/auth_provider.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailCtrl = TextEditingController(text: 'owner@bloom.com'); // Default owner untuk test
  final _passCtrl = TextEditingController(text: 'rahasia123');
  bool _loading = false;

  Future<void> _handleLogin() async {
    setState(() => _loading = true);
    final auth = context.read<AuthProvider>();
    final success = await auth.login(_emailCtrl.text.trim(), _passCtrl.text);
    
    if (!mounted) return;
    setState(() => _loading = false);

    if (!success) {
      bloomToast(context, auth.error ?? 'Login gagal', error: true);
    }
    // Jika sukses, app.dart akan otomatis rebuild dan pindah ke Shell sesuai role
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: B.cream, // Background Cream
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 60),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Center(
                child: Column(children: [
                  Text('Bloom.', style: bSerif(size: 56, color: B.dark)),
                  const SizedBox(height: 8),
                  Text('FLORIST MANAGEMENT', style: bSans(size: 10, w: FontWeight.w700, color: B.gray, ls: 3)),
                ]),
              ),
              const SizedBox(height: 50),

              // Form
              _buildField('EMAIL ADDRESS', _emailCtrl),
              const SizedBox(height: 20),
              _buildField('PASSWORD', _passCtrl, obscure: true),
              const SizedBox(height: 32),

              // Button Login
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _loading ? null : _handleLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: B.dark,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  ),
                  child: _loading 
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text('SIGN IN', style: bSans(size: 12, w: FontWeight.w700, ls: 2)),
                ),
              ),
              const SizedBox(height: 24),

              // Link Register
              Center(
                child: GestureDetector(
                  onTap: () => Navigator.pushNamed(context, '/register'),
                  child: Text.rich(TextSpan(children: [
                    TextSpan(text: 'Belum punya akun? ', style: bSans(size: 12, color: B.gray)),
                    TextSpan(text: 'Daftar di sini', style: bSans(size: 12, w: FontWeight.w700, color: B.dark)),
                  ])),
                ),
              ),
              
              const SizedBox(height: 40),
              Center(child: Text('Akses untuk Owner, Kurir, & Client', style: bSans(size: 10, color: B.g400))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller, {bool obscure = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: bSans(size: 10, w: FontWeight.w700, color: B.gray, ls: 1.5)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscure,
          style: bSans(size: 14, w: FontWeight.w600, color: B.dark),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: B.g200)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: B.dark, width: 1.5)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }
}
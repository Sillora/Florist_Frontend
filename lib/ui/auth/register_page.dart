// lib/ui/auth/register_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/bloom_theme.dart'; // Menggunakan tema Bloom
import '../../providers/auth_provider.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _loading = false;

  Future<void> _handleRegister() async {
    setState(() => _loading = true);
    final auth = context.read<AuthProvider>();
    
    // Panggil method register di AuthProvider (perlu ditambahkan di provider)
    final success = await auth.register(
      name: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      password: _passCtrl.text,
    );

    if (!mounted) return;
    setState(() => _loading = false);

    if (success) {
      bloomToast(context, 'Akun berhasil dibuat! Silakan login.');
      Navigator.pop(context); // Kembali ke Login
    } else {
      bloomToast(context, auth.error ?? 'Registrasi gagal', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: B.cream, // Background Cream khas Owner
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Logo & Title
              Center(
                child: Column(children: [
                  Text('Bloom.', style: bSerif(size: 48, color: B.dark)),
                  const SizedBox(height: 8),
                  Text('DAFTAR AKUN BARU', style: bSans(size: 10, w: FontWeight.w700, color: B.gray, ls: 2)),
                ]),
              ),
              const SizedBox(height: 40),

              // Form Fields
              _buildField('NAMA LENGKAP', _nameCtrl),
              const SizedBox(height: 20),
              _buildField('EMAIL ADDRESS', _emailCtrl),
              const SizedBox(height: 20),
              _buildField('NOMOR TELEPON', _phoneCtrl, number: true),
              const SizedBox(height: 20),
              _buildField('PASSWORD', _passCtrl, obscure: true),
              const SizedBox(height: 32),

              // Button Daftar
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _loading ? null : _handleRegister,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: B.dark,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  ),
                  child: _loading 
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text('DAFTAR SEKARANG', style: bSans(size: 12, w: FontWeight.w700, ls: 1.5)),
                ),
              ),
              const SizedBox(height: 20),

              // Link ke Login
              Center(
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Text.rich(TextSpan(children: [
                    TextSpan(text: 'Sudah punya akun? ', style: bSans(size: 12, color: B.gray)),
                    TextSpan(text: 'Masuk di sini', style: bSans(size: 12, w: FontWeight.w700, color: B.dark)),
                  ])),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller, {bool obscure = false, bool number = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: bSans(size: 10, w: FontWeight.w700, color: B.gray, ls: 1.5)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscure,
          keyboardType: number ? TextInputType.phone : TextInputType.text,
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
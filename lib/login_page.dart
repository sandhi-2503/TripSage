import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'signup_page.dart';
import 'home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true, _loading = false;

  static const Color brand = Color(0xFF009688);

  Future<void> _loadAndCacheProfile(String uid) async {
    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      if (doc.exists) {
        final d = doc.data()!;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('profile_name', d['name'] ?? '');
        await prefs.setString('profile_phone', d['phone'] ?? '');
        await prefs.setString('profile_email', d['email'] ?? '');
        await prefs.setString('user_uid', uid);
        debugPrint('✅ Profile loaded: name=${d['name']}, phone=${d['phone']}');
      } else {
        debugPrint('⚠️ No Firestore profile found for $uid');
      }
    } catch (e) {
      debugPrint('Profile load error: $e');
    }
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text.trim(),
      );
      if (cred.user != null) await _loadAndCacheProfile(cred.user!.uid);
      if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomePage()));
    } on FirebaseAuthException catch (e) {
      String msg = e.message ?? "Login failed";
      if (e.code == 'user-not-found') msg = "No account found for this email";
      else if (e.code == 'wrong-password') msg = "Incorrect password";
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.redAccent));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF071B2E),
      body: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF071B2E), Color(0xFF0A2A46), Color(0xFF071B2E)], begin: Alignment.topCenter, end: Alignment.bottomCenter)),
        child: Center(child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            width: 380,
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(color: const Color(0xFF0E2438), borderRadius: BorderRadius.circular(28),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 40, offset: const Offset(0, 20))]),
            child: Form(key: _formKey, child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [Colors.white, brand, Colors.white])),
                child: ClipOval(child: Image.asset("assets/logo(1).jpeg", height: 70, width: 70, fit: BoxFit.cover))),
              const SizedBox(height: 14),
              const Text("TripSage", style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Colors.white)),
              const SizedBox(height: 4),
              const Text("Welcome back, explorer!", style: TextStyle(color: Colors.white54, fontSize: 13)),
              const SizedBox(height: 28),

              Align(alignment: Alignment.centerLeft, child: const Text("Email", style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600))),
              const SizedBox(height: 6),
              TextFormField(controller: _emailCtrl, keyboardType: TextInputType.emailAddress,
                validator: (v) => (v == null || v.isEmpty) ? "Enter email" : null,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(hintText: "you@email.com", hintStyle: const TextStyle(color: Colors.white38),
                  prefixIcon: const Icon(Icons.email_outlined, color: Colors.white54, size: 18),
                  filled: true, fillColor: const Color(0xFF122E4A),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none))),
              const SizedBox(height: 16),

              Align(alignment: Alignment.centerLeft, child: const Text("Password", style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600))),
              const SizedBox(height: 6),
              TextFormField(controller: _passCtrl, obscureText: _obscure,
                validator: (v) { if (v == null || v.isEmpty) return "Enter password"; if (v.length < 6) return "Min 6 characters"; return null; },
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(hintText: "••••••••", hintStyle: const TextStyle(color: Colors.white38),
                  prefixIcon: const Icon(Icons.lock_outline, color: Colors.white54, size: 18),
                  suffixIcon: IconButton(icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, color: Colors.white38, size: 18), onPressed: () => setState(() => _obscure = !_obscure)),
                  filled: true, fillColor: const Color(0xFF122E4A),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none))),
              const SizedBox(height: 28),

              SizedBox(width: double.infinity, height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: brand, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                  onPressed: _loading ? null : _login,
                  child: _loading ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text("Login", style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)))),
              const SizedBox(height: 16),

              TextButton(onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const SignupPage())),
                child: const Text("Don't have an account? Sign up", style: TextStyle(color: brand, fontWeight: FontWeight.w600))),
            ])),
          ),
        )),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_page.dart';
import 'login_page.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});
  @override State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  bool _obscure = true, _loading = false, _verificationSent = false;

  late AnimationController _anim;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _fade = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _anim, curve: Curves.easeIn));
    _slide = Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero).animate(CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic));
    _anim.forward();
  }

  @override
  void dispose() { _anim.dispose(); _nameCtrl.dispose(); _phoneCtrl.dispose(); _emailCtrl.dispose(); _passCtrl.dispose(); super.dispose(); }

  Future<void> _saveProfile(String uid, String name, String phone, String email) async {
    // 1. SharedPreferences — local cache
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_name', name.trim());
    await prefs.setString('profile_phone', phone.trim());
    await prefs.setString('profile_email', email.trim());
    await prefs.setString('user_uid', uid);

    // 2. Firestore — permanent cross-device storage
    await FirebaseFirestore.instance.collection('users').doc(uid).set({
      'name': name.trim(),
      'phone': phone.trim(),
      'email': email.trim(),
      'uid': uid,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    debugPrint('✅ Profile saved for $uid: name=$name, phone=$phone');
  }

  Future<void> _signup() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text.trim(),
      );
      if (cred.user != null) {
        await _saveProfile(cred.user!.uid, _nameCtrl.text, _phoneCtrl.text, _emailCtrl.text);
        if (!cred.user!.emailVerified) await cred.user!.sendEmailVerification();
      }
      setState(() => _verificationSent = true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text("✅ Account created! Check your email to verify."),
          backgroundColor: Color(0xFF009688),
        ));
      }
    } on FirebaseAuthException catch (e) {
      String msg = "Signup failed";
      if (e.code == 'email-already-in-use') msg = "Email already registered. Please login.";
      else if (e.code == 'weak-password') msg = "Password must be at least 6 characters";
      else if (e.code == 'invalid-email') msg = "Invalid email address";
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.redAccent));
    } catch (e) {
      debugPrint('Signup error: $e');
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e"), backgroundColor: Colors.redAccent));
    }
    setState(() => _loading = false);
  }

  Future<void> _checkVerification() async {
    await FirebaseAuth.instance.currentUser?.reload();
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && user.emailVerified) {
      if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomePage()));
    } else {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Email not verified yet. Please check your inbox.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF071B2E),
      body: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF071B2E), Color(0xFF0A2A46), Color(0xFF071B2E)], begin: Alignment.topCenter, end: Alignment.bottomCenter)),
        child: SafeArea(child: Center(child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: FadeTransition(opacity: _fade, child: SlideTransition(position: _slide,
            child: Container(
              width: 380,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(color: const Color(0xFF0E2438), borderRadius: BorderRadius.circular(26)),
              child: Form(key: _formKey, child: Column(children: [
                ClipOval(child: Image.asset("assets/logo(1).jpeg", height: 64, width: 64, fit: BoxFit.cover)),
                const SizedBox(height: 8),
                const Text("Create Account", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                const Text("Join TripSage to plan your adventures", style: TextStyle(color: Colors.white54, fontSize: 12)),
                const SizedBox(height: 24),
                _field(Icons.person_outline, "Full Name", _nameCtrl, hint: "Your full name",
                  validator: (v) => (v == null || v.trim().isEmpty) ? "Enter your name" : null),
                const SizedBox(height: 14),
                _field(Icons.phone_outlined, "Phone Number", _phoneCtrl, hint: "10-digit mobile number",
                  keyboard: TextInputType.phone, maxLen: 10,
                  validator: (v) => (v == null || v.trim().length < 10) ? "Enter valid 10-digit number" : null),
                const SizedBox(height: 14),
                _field(Icons.email_outlined, "Email Address", _emailCtrl, hint: "you@email.com",
                  keyboard: TextInputType.emailAddress,
                  validator: (v) => (v == null || !v.contains('@')) ? "Enter valid email" : null),
                const SizedBox(height: 14),
                _field(Icons.lock_outline, "Password", _passCtrl, hint: "Min 6 characters",
                  obscure: _obscure,
                  validator: (v) => (v == null || v.length < 6) ? "Minimum 6 characters" : null,
                  suffix: IconButton(icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, color: Colors.white54, size: 20), onPressed: () => setState(() => _obscure = !_obscure))),
                const SizedBox(height: 24),
                SizedBox(width: double.infinity, height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF009688), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                    onPressed: _loading ? null : _signup,
                    child: _loading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text("Create Account", style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)))),
                if (_verificationSent) ...[
                  const SizedBox(height: 12),
                  SizedBox(width: double.infinity, height: 48,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFF009688)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                      onPressed: _checkVerification,
                      child: const Text("I've Verified My Email ✓", style: TextStyle(color: Color(0xFF009688), fontWeight: FontWeight.w600)))),
                ],
                const SizedBox(height: 16),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Text("Already have an account? ", style: TextStyle(color: Colors.white60, fontSize: 13)),
                  GestureDetector(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginPage())),
                    child: const Text("Login", style: TextStyle(color: Color(0xFF009688), fontWeight: FontWeight.w700, fontSize: 13))),
                ]),
              ])),
            ),
          )),
        ))),
      ),
    );
  }

  Widget _field(IconData icon, String label, TextEditingController ctrl,
      {String hint = "", bool obscure = false, TextInputType keyboard = TextInputType.text,
       int? maxLen, Widget? suffix, String? Function(String?)? validator}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500)),
      const SizedBox(height: 6),
      TextFormField(controller: ctrl, obscureText: obscure, keyboardType: keyboard, maxLength: maxLen, validator: validator,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: InputDecoration(counterText: "", hintText: hint, hintStyle: const TextStyle(color: Colors.white30, fontSize: 13),
          prefixIcon: Icon(icon, color: Colors.white54, size: 18), suffixIcon: suffix,
          filled: true, fillColor: const Color(0xFF122E4A), contentPadding: const EdgeInsets.symmetric(vertical: 14),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          errorStyle: const TextStyle(fontSize: 11))),
    ]);
  }
}

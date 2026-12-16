import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../state.dart';
import '../widgets/nafas_widgets.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  String _role = 'Patient';
  bool _hide = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final email = _email.text.trim();
      final password = _pass.text.trim();
      final name = _name.text.trim();

      // 1. إنشاء الحساب في Firebase Auth
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);

      final user = credential.user;
      if (user == null) {
        throw Exception('Failed to create user account.');
      }

      // 2. حفظ بيانات المستخدم والـ role في Firestore
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'name': name,
        'email': email,
        'role': _role,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // 3. تحديث حالة التطبيق والانتقال
      appState.signIn(_role, name);

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => homeForRole(_role)),
        (_) => false,
      );
    } on FirebaseAuthException catch (e) {
      String message = 'حدث خطأ أثناء إنشاء الحساب';
      switch (e.code) {
        case 'email-already-in-use':
          message = 'هذا البريد الإلكتروني مسجل بالفعل';
          break;
        case 'invalid-email':
          message = 'البريد الإلكتروني غير صالح';
          break;
        case 'weak-password':
          message = 'كلمة المرور ضعيفة جدًا';
          break;
        default:
          message = e.message ?? message;
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تعذر حفظ البيانات: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.sizeOf(context).height;
    return Scaffold(
      backgroundColor: Colors.black,
      body: NafasBackground(
        child: SingleChildScrollView(
          child: Column(children: [
            SizedBox(height: h * .1),
            const NafasWordmark(),
            const SizedBox(height: 28),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: GlassCard(
                  child: Form(
                    key: _form,
                    child: Column(children: [
                      NafasField(
                          controller: _name,
                          hint: 'Full name',
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Enter your name'
                              : null),
                      const SizedBox(height: 14),
                      NafasField(
                          controller: _email,
                          hint: 'Email / User ID',
                          type: TextInputType.emailAddress,
                          validator: (v) => (v == null || !v.contains('@'))
                              ? 'Enter a valid email'
                              : null),
                      const SizedBox(height: 14),
                      NafasField(
                          controller: _pass,
                          hint: 'Password',
                          obscure: _hide,
                          onToggle: () => setState(() => _hide = !_hide),
                          validator: (v) => (v == null || v.length < 6)
                              ? 'Min 6 characters'
                              : null),
                      const SizedBox(height: 14),
                      NafasField(
                          controller: _confirm,
                          hint: 'Confirm password',
                          obscure: _hide,
                          validator: (v) => v != _pass.text
                              ? 'Passwords do not match'
                              : null),
                      const SizedBox(height: 18),
                      RolePills(
                          role: _role,
                          onChanged: (r) => setState(() => _role = r)),
                      const SizedBox(height: 26),
                      _isLoading
                          ? const Padding(
                              padding: EdgeInsets.all(12),
                              child: CircularProgressIndicator(
                                color: Colors.white,
                              ),
                            )
                          : GlowButton(label: 'Sign Up', onTap: _submit),
                    ]),
                  ),
                ),
              ),
            ),
            TextButton(
              onPressed: _isLoading
                  ? null
                  : () => Navigator.pushReplacement(context,
                      MaterialPageRoute(builder: (_) => const LoginScreen())),
              child: const Text('Have an account? Log in',
                  style: TextStyle(color: Colors.white60)),
            ),
            const SizedBox(height: 32),
          ]),
        ),
      ),
    );
  }
}
// import 'package:flutter/material.dart';
// import '../state.dart';
// import '../widgets/nafas_widgets.dart';
// import 'login_screen.dart';

// class RegisterScreen extends StatefulWidget {
//   const RegisterScreen({super.key});
//   @override
//   State<RegisterScreen> createState() => _RegisterScreenState();
// }

// class _RegisterScreenState extends State<RegisterScreen> {
//   final _form = GlobalKey<FormState>();
//   final _name = TextEditingController();
//   final _email = TextEditingController();
//   final _pass = TextEditingController();
//   final _confirm = TextEditingController();
//   String _role = 'Patient';
//   bool _hide = true;

//   @override
//   void dispose() {
//     _name.dispose();
//     _email.dispose();
//     _pass.dispose();
//     _confirm.dispose();
//     super.dispose();
//   }

//   void _submit() {
//     if (!_form.currentState!.validate()) return;
//     appState.signIn(_role, _name.text);
//     Navigator.pushAndRemoveUntil(context,
//         MaterialPageRoute(builder: (_) => homeForRole(_role)), (_) => false);
//   }

//   @override
//   Widget build(BuildContext context) {
//     final h = MediaQuery.sizeOf(context).height;
//     return Scaffold(
//       backgroundColor: Colors.black,
//       body: NafasBackground(
//         child: SingleChildScrollView(
//           child: Column(children: [
//             SizedBox(height: h * .1),
//             const NafasWordmark(),
//             const SizedBox(height: 28),
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 24),
//               child: ConstrainedBox(
//                 constraints: const BoxConstraints(maxWidth: 400),
//                 child: GlassCard(
//                   child: Form(
//                     key: _form,
//                     child: Column(children: [
//                       NafasField(
//                           controller: _name,
//                           hint: 'Full name',
//                           validator: (v) => (v == null || v.trim().isEmpty)
//                               ? 'Enter your name'
//                               : null),
//                       const SizedBox(height: 14),
//                       NafasField(
//                           controller: _email,
//                           hint: 'Email / User ID',
//                           type: TextInputType.emailAddress,
//                           validator: (v) => (v == null || !v.contains('@'))
//                               ? 'Enter a valid email'
//                               : null),
//                       const SizedBox(height: 14),
//                       NafasField(
//                           controller: _pass,
//                           hint: 'Password',
//                           obscure: _hide,
//                           onToggle: () => setState(() => _hide = !_hide),
//                           validator: (v) => (v == null || v.length < 6)
//                               ? 'Min 6 characters'
//                               : null),
//                       const SizedBox(height: 14),
//                       NafasField(
//                           controller: _confirm,
//                           hint: 'Confirm password',
//                           obscure: _hide,
//                           validator: (v) => v != _pass.text
//                               ? 'Passwords do not match'
//                               : null),
//                       const SizedBox(height: 18),
//                       RolePills(
//                           role: _role,
//                           onChanged: (r) => setState(() => _role = r)),
//                       const SizedBox(height: 26),
//                       GlowButton(label: 'Sign Up', onTap: _submit),
//                     ]),
//                   ),
//                 ),
//               ),
//             ),
//             TextButton(
//               onPressed: () => Navigator.pushReplacement(context,
//                   MaterialPageRoute(builder: (_) => const LoginScreen())),
//               child: const Text('Have an account? Log in',
//                   style: TextStyle(color: Colors.white60)),
//             ),
//             const SizedBox(height: 32),
//           ]),
//         ),
//       ),
//     );
//   }
// }

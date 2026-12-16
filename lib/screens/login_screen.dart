// import 'package:flutter/material.dart';
// import '../state.dart';
// import '../widgets/nafas_widgets.dart';
// import 'register_screen.dart';
// import 'home_screen.dart';
// import 'dashboard_screen.dart';

// Widget homeForRole(String role) =>
//     role == 'Patient' ? const HomeScreen() : const DashboardScreen();

// class LoginScreen extends StatefulWidget {
//   /// true when coming straight from the splash: the wordmark is already in place
//   /// and only the card animates in.
//   final bool fromSplash;
//   const LoginScreen({super.key, this.fromSplash = false});
//   @override
//   State<LoginScreen> createState() => _LoginScreenState();
// }

// class _LoginScreenState extends State<LoginScreen>
//     with SingleTickerProviderStateMixin {
//   late final AnimationController _c = AnimationController(
//       vsync: this, duration: const Duration(milliseconds: 1500))
//     ..forward();
//   final _form = GlobalKey<FormState>();
//   final _email = TextEditingController();
//   final _pass = TextEditingController();
//   String _role = 'Patient';
//   bool _hide = true;

//   @override
//   void dispose() {
//     _c.dispose();
//     _email.dispose();
//     _pass.dispose();
//     super.dispose();
//   }

//   void _submit() {
//     if (!_form.currentState!.validate()) return;
//     appState.signIn(_role, _email.text.split('@').first);
//     Navigator.pushAndRemoveUntil(context,
//         MaterialPageRoute(builder: (_) => homeForRole(_role)), (_) => false);
//   }

//   Widget _stag(int i, Widget child) {
//     final o =
//         Curves.easeOut.transform(seg(_c.value, .3 + i * .1, .55 + i * .1));
//     return Opacity(
//         opacity: o,
//         child:
//             Transform.translate(offset: Offset(0, 12 * (1 - o)), child: child));
//   }

//   @override
//   Widget build(BuildContext context) {
//     final h = MediaQuery.sizeOf(context).height;
//     return Scaffold(
//       backgroundColor: Colors.black,
//       body: NafasBackground(
//         child: SingleChildScrollView(
//           child: AnimatedBuilder(
//             animation: _c,
//             builder: (context, _) {
//               final rise = Curves.easeOutCubic.transform(seg(_c.value, 0, .6));
//               return Column(children: [
//                 SizedBox(height: h * .2 - 24),
//                 Opacity(
//                     opacity: widget.fromSplash ? 1 : seg(_c.value, 0, .3),
//                     child: const NafasWordmark()),
//                 const SizedBox(height: 34),
//                 Transform.translate(
//                   offset: Offset(0, (1 - rise) * h * .35),
//                   child: Opacity(
//                     opacity: seg(_c.value, 0, .45),
//                     child: Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 24),
//                       child: ConstrainedBox(
//                         constraints: const BoxConstraints(maxWidth: 400),
//                         child: GlassCard(
//                           child: Form(
//                             key: _form,
//                             child: Column(children: [
//                               _stag(
//                                   0,
//                                   NafasField(
//                                     controller: _email,
//                                     hint: 'Email / User ID',
//                                     type: TextInputType.emailAddress,
//                                     validator: (v) =>
//                                         (v == null || !v.contains('@'))
//                                             ? 'Enter a valid email'
//                                             : null,
//                                   )),
//                               const SizedBox(height: 14),
//                               _stag(
//                                   1,
//                                   NafasField(
//                                     controller: _pass,
//                                     hint: 'Password',
//                                     obscure: _hide,
//                                     onToggle: () =>
//                                         setState(() => _hide = !_hide),
//                                     validator: (v) =>
//                                         (v == null || v.length < 6)
//                                             ? 'Min 6 characters'
//                                             : null,
//                                   )),
//                               const SizedBox(height: 18),
//                               _stag(
//                                   2,
//                                   RolePills(
//                                       role: _role,
//                                       onChanged: (r) =>
//                                           setState(() => _role = r))),
//                               const SizedBox(height: 26),
//                               _stag(3,
//                                   GlowButton(label: 'Log in', onTap: _submit)),
//                             ]),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 12),
//                 Opacity(
//                   opacity: seg(_c.value, .7, 1),
//                   child: TextButton(
//                     onPressed: () => Navigator.pushReplacement(
//                         context,
//                         MaterialPageRoute(
//                             builder: (_) => const RegisterScreen())),
//                     child: const Text('No account? Sign up',
//                         style: TextStyle(color: Colors.white60)),
//                   ),
//                 ),
//                 const SizedBox(height: 32),
//               ]);
//             },
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../state.dart';
import '../widgets/nafas_widgets.dart';
import 'register_screen.dart';
import 'home_screen.dart';
import 'dashboard_screen.dart';

Widget homeForRole(String role) =>
    role == 'Patient' ? const HomeScreen() : const DashboardScreen();

class LoginScreen extends StatefulWidget {
  final bool fromSplash;
  const LoginScreen({super.key, this.fromSplash = false});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..forward();

  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();

  String _role = 'Patient';
  bool _hide = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _c.dispose();
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // 1. تسجيل الدخول من Firebase
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _email.text.trim(),
        password: _pass.text.trim(),
      );

      final user = credential.user;
      if (user == null) throw Exception('User is null');

      // 2. هنا تقدر تجيب الـ role من Firestore (مستحسن)
      // مثال:
      // final doc = await FirebaseFirestore.instance
      //     .collection('users')
      //     .doc(user.uid)
      //     .get();
      // final role = doc.data()?['role'] ?? 'Patient';

      // مؤقتًا بنستخدم الـ role اللي اختاره المستخدم
      // (يفضل تغييره بعدين عشان الأمان)
      final role = _role;

      // 3. تحديث الـ App State
      appState.signIn(role, user.email?.split('@').first ?? 'User');

      if (!mounted) return;

      // 4. الانتقال
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => homeForRole(role)),
        (_) => false,
      );
    } on FirebaseAuthException catch (e) {
      String message = 'حدث خطأ أثناء تسجيل الدخول';

      switch (e.code) {
        case 'user-not-found':
          message = 'لا يوجد حساب بهذا البريد الإلكتروني';
          break;
        case 'wrong-password':
          message = 'كلمة المرور غير صحيحة';
          break;
        case 'invalid-email':
          message = 'البريد الإلكتروني غير صالح';
          break;
        case 'user-disabled':
          message = 'هذا الحساب معطل';
          break;
        case 'too-many-requests':
          message = 'محاولات كثيرة جدًا، حاول لاحقًا';
          break;
        case 'invalid-credential':
          message = 'بيانات الدخول غير صحيحة';
          break;
        default:
          message = e.message ?? message;
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ غير متوقع: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _stag(int i, Widget child) {
    final o =
        Curves.easeOut.transform(seg(_c.value, .3 + i * .1, .55 + i * .1));
    return Opacity(
      opacity: o,
      child: Transform.translate(
        offset: Offset(0, 12 * (1 - o)),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.sizeOf(context).height;

    return Scaffold(
      backgroundColor: Colors.black,
      body: NafasBackground(
        child: SingleChildScrollView(
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final rise = Curves.easeOutCubic.transform(seg(_c.value, 0, .6));

              return Column(
                children: [
                  SizedBox(height: h * .2 - 24),
                  Opacity(
                    opacity: widget.fromSplash ? 1 : seg(_c.value, 0, .3),
                    child: const NafasWordmark(),
                  ),
                  const SizedBox(height: 34),
                  Transform.translate(
                    offset: Offset(0, (1 - rise) * h * .35),
                    child: Opacity(
                      opacity: seg(_c.value, 0, .45),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 400),
                          child: GlassCard(
                            child: Form(
                              key: _form,
                              child: Column(
                                children: [
                                  _stag(
                                    0,
                                    NafasField(
                                      controller: _email,
                                      hint: 'Email / User ID',
                                      type: TextInputType.emailAddress,
                                      validator: (v) {
                                        if (v == null || v.trim().isEmpty) {
                                          return 'أدخل البريد الإلكتروني';
                                        }
                                        if (!RegExp(
                                                r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                                            .hasMatch(v.trim())) {
                                          return 'بريد إلكتروني غير صالح';
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  _stag(
                                    1,
                                    NafasField(
                                      controller: _pass,
                                      hint: 'Password',
                                      obscure: _hide,
                                      onToggle: () =>
                                          setState(() => _hide = !_hide),
                                      validator: (v) {
                                        if (v == null || v.length < 6) {
                                          return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  _stag(
                                    2,
                                    RolePills(
                                      role: _role,
                                      onChanged: (r) =>
                                          setState(() => _role = r),
                                    ),
                                  ),
                                  const SizedBox(height: 26),
                                  _stag(
                                    3,
                                    _isLoading
                                        ? const Padding(
                                            padding: EdgeInsets.all(12),
                                            child: CircularProgressIndicator(
                                              color: Colors.white,
                                            ),
                                          )
                                        : GlowButton(
                                            label: 'Log in',
                                            onTap: _submit,
                                          ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Opacity(
                    opacity: seg(_c.value, .7, 1),
                    child: TextButton(
                      onPressed: _isLoading
                          ? null
                          : () => Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const RegisterScreen(),
                                ),
                              ),
                      child: const Text(
                        'No account? Sign up',
                        style: TextStyle(color: Colors.white60),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
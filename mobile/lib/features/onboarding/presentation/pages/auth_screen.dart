import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/wfash_popup.dart';
import '../../../auth/data/auth_service.dart';
import '../widgets/mascot_login_header.dart';

class WfashAuthScreen extends StatefulWidget {
  const WfashAuthScreen({
    super.key,
    required this.onEnter,
    this.register = false,
  });

  final VoidCallback onEnter;
  final bool register;

  @override
  State<WfashAuthScreen> createState() => _WfashAuthScreenState();
}

class _WfashAuthScreenState extends State<WfashAuthScreen> {
  final form = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final authService = AuthService();

  bool visible = false;
  bool loading = false;
  bool keepSignedIn = true;
  String? emailError;
  String? passwordError;

  static final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _validateEmailLive(String value) {
    final trimmed = value.trim();
    setState(() {
      if (trimmed.isEmpty) {
        emailError = null;
      } else if (!_emailRegex.hasMatch(trimmed)) {
        emailError = 'Format email belum terlihat benar';
      } else {
        emailError = null;
      }
    });
  }

  void _validatePasswordLive(String value) {
    setState(() {
      if (value.isEmpty) {
        passwordError = null;
      } else if (value.length < 6) {
        passwordError = 'Gunakan minimal 6 karakter';
      } else {
        passwordError = null;
      }
    });
  }

  Future<void> submit() async {
    final email = emailController.text.trim();
    final password = passwordController.text;
    setState(() {
      emailError = _emailRegex.hasMatch(email)
          ? null
          : 'Format email belum terlihat benar';
      passwordError =
          password.length >= 6 ? null : 'Gunakan minimal 6 karakter';
    });
    if (emailError != null ||
        passwordError != null ||
        (widget.register && nameController.text.trim().isEmpty)) {
      return;
    }

    setState(() => loading = true);

    try {
      if (widget.register) {
        await authService.registerWithEmail(
          name: nameController.text.trim(),
          email: email,
          password: password,
        );
        if (mounted) Navigator.of(context).pop(true);
      } else {
        await authService.signInWithEmail(email: email, password: password);
        if (mounted) widget.onEnter();
      }
    } catch (error) {
      if (mounted) {
        await showWfashFeedback(
          context: context,
          title: 'Login Gagal',
          message: _errorMessage(error),
          tone: WfashPopupTone.error,
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> signInGoogle() async {
    setState(() => loading = true);
    try {
      await authService.signInWithGoogle();
      if (mounted) widget.onEnter();
    } catch (error) {
      if (mounted) {
        await showWfashFeedback(
          context: context,
          title: 'Google Sign-In Gagal',
          message: _errorMessage(error),
          tone: WfashPopupTone.error,
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> resetPassword() async {
    final email = emailController.text.trim();
    if (!_emailRegex.hasMatch(email)) {
      await showWfashFeedback(
        context: context,
        title: 'Email Belum Valid',
        message: 'Isi alamat email yang valid terlebih dahulu.',
        tone: WfashPopupTone.warning,
      );
      return;
    }
    setState(() => loading = true);
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (mounted) {
        await showWfashFeedback(
          context: context,
          title: 'Tautan Terkirim',
          message: 'Tautan pemulihan kata sandi telah dikirim ke $email.',
          tone: WfashPopupTone.success,
        );
      }
    } catch (error) {
      if (mounted) {
        await showWfashFeedback(
          context: context,
          title: 'Gagal Mengirim',
          message: _errorMessage(error),
          tone: WfashPopupTone.error,
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  String _errorMessage(Object error) {
    if (error is FirebaseAuthException) {
      return switch (error.code) {
        'email-already-in-use' => 'Email sudah terdaftar.',
        'invalid-email' => 'Format email tidak valid.',
        'weak-password' => 'Kata sandi terlalu lemah.',
        'user-not-found' => 'Akun dengan email tersebut tidak ditemukan.',
        'wrong-password' => 'Kata sandi salah.',
        'invalid-credential' => 'Email atau kata sandi salah.',
        'user-disabled' => 'Akun ini dinonaktifkan.',
        _ => error.message ?? 'Autentikasi gagal.',
      };
    }
    return error.toString().replaceFirst('Exception: ', '');
  }

  Future<void> openRegister() async {
    final registered = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            WfashAuthScreen(onEnter: widget.onEnter, register: true),
      ),
    );
    if (registered == true && mounted) {
      await showWfashFeedback(
        context: context,
        title: 'Akun Berhasil Dibuat',
        message: 'Silakan masuk menggunakan email dan kata sandimu.',
        tone: WfashPopupTone.success,
      );
    }
  }

  Widget _stagger(int i, Widget child) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Duration(milliseconds: 340 + i * 70),
        curve: Curves.easeOutCubic,
        builder: (_, t, c) => Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1 - t) * 18),
            child: c,
          ),
        ),
        child: child,
      );

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    return Scaffold(
      backgroundColor: creamBg,
      body: LayoutBuilder(
        builder: (context, viewport) {
          final width = math.min(viewport.maxWidth, 500.0);
          final headerHeight = (viewport.maxHeight * .33).clamp(220.0, 290.0);

          return Center(
            child: SizedBox(
              width: width,
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Green gradient rounded-bottom header
                    SizedBox(
                      height: headerHeight,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: MascotLoginHeader(register: widget.register),
                          ),
                          if (widget.register)
                            SafeArea(
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: IconButton(
                                  onPressed: loading
                                      ? null
                                      : () => Navigator.pop(context),
                                  icon: const Icon(
                                    Icons.arrow_back_rounded,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        24,
                        28,
                        24,
                        24 + bottomInset,
                      ),
                      child: Form(
                        key: form,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _stagger(
                              0,
                              Text(
                                widget.register ? 'Buat Akun' : 'Selamat Datang',
                                style: const TextStyle(
                                  color: ink,
                                  fontSize: 27,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -.6,
                                ),
                              ),
                            ),
                            const SizedBox(height: 22),
                            if (widget.register) ...[
                              _stagger(
                                1,
                                TextFormField(
                                  controller: nameController,
                                  enabled: !loading,
                                  decoration: const InputDecoration(
                                    hintText: 'Nama lengkap',
                                    prefixIcon:
                                        Icon(Icons.person_outline_rounded),
                                  ),
                                  textInputAction: TextInputAction.next,
                                ),
                              ),
                              const SizedBox(height: 14),
                            ],
                            _stagger(
                              2,
                              TextFormField(
                                controller: emailController,
                                enabled: !loading,
                                onChanged: _validateEmailLive,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                decoration: InputDecoration(
                                  hintText: 'Email',
                                  prefixIcon:
                                      const Icon(Icons.mail_outline_rounded),
                                  errorText: emailError,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            _stagger(
                              3,
                              TextFormField(
                                controller: passwordController,
                                enabled: !loading,
                                obscureText: !visible,
                                onChanged: _validatePasswordLive,
                                onFieldSubmitted: (_) => submit(),
                                decoration: InputDecoration(
                                  hintText: 'Kata sandi',
                                  prefixIcon:
                                      const Icon(Icons.lock_outline_rounded),
                                  errorText: passwordError,
                                  suffixIcon: IconButton(
                                    onPressed: loading
                                        ? null
                                        : () =>
                                            setState(() => visible = !visible),
                                    icon: Icon(
                                      visible
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      color: muted,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (!widget.register)
                              _stagger(
                                4,
                                Row(
                                  children: [
                                    SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: Checkbox(
                                        value: keepSignedIn,
                                        activeColor: limeAccent,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        onChanged: (v) => setState(
                                          () => keepSignedIn = v ?? true,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const Text(
                                      'Tetap masuk',
                                      style: TextStyle(
                                        color: ink,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const Spacer(),
                                    TextButton(
                                      onPressed: loading ? null : resetPassword,
                                      child: const Text('Lupa Kata Sandi?'),
                                    ),
                                  ],
                                ),
                              ),
                            const SizedBox(height: 18),
                            _stagger(
                              5,
                              WfashGradientButton(
                                label: widget.register ? 'Daftar' : 'Masuk',
                                loading: loading,
                                onPressed: submit,
                              ),
                            ),
                            if (!widget.register) ...[
                              const SizedBox(height: 22),
                              _stagger(
                                6,
                                const Row(
                                  children: [
                                    Expanded(child: Divider(color: line)),
                                    Padding(
                                      padding:
                                          EdgeInsets.symmetric(horizontal: 12),
                                      child: Text(
                                        'Atau lanjut dengan',
                                        style: TextStyle(
                                          color: muted,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                    Expanded(child: Divider(color: line)),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              _stagger(
                                7,
                                OutlinedButton.icon(
                                  onPressed: loading ? null : signInGoogle,
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size.fromHeight(52),
                                    backgroundColor: paper,
                                    side: const BorderSide(color: line),
                                  ),
                                  icon: const Text(
                                    'G',
                                    style: TextStyle(
                                      color: Color(0xff4285f4),
                                      fontSize: 20,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  label: const Text(
                                    'Google',
                                    style: TextStyle(
                                      color: ink,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  const Text(
                                    'Belum punya akun? ',
                                    style: TextStyle(color: muted),
                                  ),
                                  GestureDetector(
                                    onTap: loading ? null : openRegister,
                                    child: const Text(
                                      'Daftar',
                                      style: TextStyle(
                                        color: greenMid,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

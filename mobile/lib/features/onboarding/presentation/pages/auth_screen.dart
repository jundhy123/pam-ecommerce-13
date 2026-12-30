import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/glass_surface.dart';
import '../widgets/mascot_login_header.dart';

/// Authentication UI preview. Account services can be connected here.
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
  bool visible = false;

  void submit() {
    if (!(form.currentState?.validate() ?? false)) return;
    if (widget.register) {
      Navigator.of(context).pop(true);
    } else {
      widget.onEnter();
    }
  }

  Future<void> providerPreview(String provider) async {
    final proceed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Masuk dengan $provider'),
        content: Text(
          'Ini pratinjau. Login $provider belum terhubung ke layanan akun tim.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Kembali'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Lanjut demo'),
          ),
        ],
      ),
    );
    if (proceed == true && mounted) widget.onEnter();
  }

  Future<void> resetPreview() => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Pemulihan kata sandi'),
      content: const Text(
        'Pemulihan akun belum terhubung ke layanan tim. Email pemulihan belum dapat dikirim.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Kembali'),
        ),
      ],
    ),
  );

  Future<void> openRegister() async {
    final registered = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            WfashAuthScreen(onEnter: widget.onEnter, register: true),
      ),
    );
    if (registered == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pratinjau pendaftaran selesai. Silakan masuk.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    return Scaffold(
      backgroundColor: mascotHeader,
      body: WfashBackdrop(
        child: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, viewport) {
              final width = math.min(viewport.maxWidth, 480.0);
              final headerHeight = (width * .60).clamp(185.0, 260.0);
              return Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: width,
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    child: Stack(
                      children: [
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          height: headerHeight,
                          child: MascotLoginHeader(register: widget.register),
                        ),
                        Padding(
                          padding: EdgeInsets.only(top: headerHeight - 18),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: math.max(
                                0,
                                viewport.maxHeight - headerHeight + 18,
                              ),
                            ),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: .82),
                                border: Border.all(color: Colors.white),
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(28),
                                ),
                              ),
                              child: Padding(
                                padding: EdgeInsets.fromLTRB(
                                  24,
                                  26,
                                  24,
                                  24 + bottomInset,
                                ),
                                child: _formContent(),
                              ),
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
        ),
      ),
    );
  }

  Widget _formContent() => Theme(
    data: Theme.of(context).copyWith(
      colorScheme: Theme.of(context).colorScheme.copyWith(
        primary: mascotNavy,
        onPrimary: Colors.white,
        secondary: mascotPurple,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: mascotField,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 17,
        ),
        prefixIconColor: mascotPurple,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: mascotPurple, width: 1.5),
        ),
      ),
    ),
    child: Form(
      key: form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.register)
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                tooltip: 'Kembali',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
            ),
          Text(
            widget.register ? 'Buat akun' : 'Masuk ke WFASH',
            style: const TextStyle(
              color: mascotNavy,
              fontSize: 27,
              fontWeight: FontWeight.w800,
              letterSpacing: -.7,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            widget.register
                ? 'Daftar untuk mulai menjelajahi koleksi.'
                : 'Selamat datang kembali.',
            style: const TextStyle(color: Color(0xff625c70), fontSize: 15),
          ),
          const SizedBox(height: 22),
          if (widget.register) ...[
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Nama',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              textInputAction: TextInputAction.next,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Nama wajib diisi' : null,
            ),
            const SizedBox(height: 12),
          ],
          TextFormField(
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.mail_outline_rounded),
            ),
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: (v) => v == null || !v.contains('@')
                ? 'Masukkan email yang valid'
                : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            obscureText: !visible,
            decoration: InputDecoration(
              labelText: 'Kata sandi',
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                tooltip: visible ? 'Sembunyikan' : 'Tampilkan',
                onPressed: () => setState(() => visible = !visible),
                icon: Icon(
                  visible
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
              ),
            ),
            validator: (v) =>
                v == null || v.length < 6 ? 'Minimal 6 karakter' : null,
            onFieldSubmitted: (_) => submit(),
          ),
          if (!widget.register)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: resetPreview,
                child: const Text('Lupa kata sandi?'),
              ),
            )
          else
            const SizedBox(height: 20),
          FilledButton(
            onPressed: submit,
            style: FilledButton.styleFrom(
              backgroundColor: mascotNavy,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            child: Text(widget.register ? 'Daftar' : 'Masuk'),
          ),
          if (!widget.register) ...[
            const SizedBox(height: 19),
            const Row(
              children: [
                Expanded(child: Divider(color: Color(0xffe0dce9))),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'Atau lanjut dengan',
                    style: TextStyle(color: Color(0xff625c70), fontSize: 13),
                  ),
                ),
                Expanded(child: Divider(color: Color(0xffe0dce9))),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => providerPreview('Google'),
                    icon: const Text(
                      'G',
                      style: TextStyle(
                        color: Color(0xff4285f4),
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    label: const Text('Google'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => providerPreview('Apple'),
                    icon: const Icon(Icons.apple, size: 20),
                    label: const Text('Apple'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  'Belum punya akun?',
                  style: TextStyle(color: Color(0xff625c70)),
                ),
                TextButton(
                  onPressed: openRegister,
                  child: const Text('Daftar'),
                ),
              ],
            ),
          ],
          const SizedBox(height: 4),
          const Text(
            'Mode demo · layanan akun belum terhubung',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xff625c70), fontSize: 12),
          ),
        ],
      ),
    ),
  );
}

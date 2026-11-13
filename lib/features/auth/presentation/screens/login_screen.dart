import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/config/app_theme.dart';
import '../providers/auth_provider.dart';

/// Recorta la parte baja del hero con la curva del mockup
/// (equivalente al SVG de 390 x 56 px).
class _HeroWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final sx = size.width / 390;
    final top = size.height - 56; // la ola ocupa los últimos 56 px
    final path = Path()
      ..moveTo(0, top + 34)
      ..cubicTo(80 * sx, top, 170 * sx, top + 6, 250 * sx, top + 30)
      ..cubicTo(330 * sx, top + 54, 350 * sx, top + 52, size.width, top + 22)
      ..lineTo(size.width, 0)
      ..lineTo(0, 0)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  // Versión morado principal. Para la versión naranja usa:
  //   _cta = AppTheme.accentOrange, _ctaText = AppTheme.textDark,
  //   _link = AppTheme.orangeDeep
  static const Color _cta = AppTheme.accentOrange;
  static const Color _ctaText = AppTheme.textDark;
  static const Color _link = Color(0xFFC2410C);

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, ingresa tus credenciales')),
      );
      return;
    }

    final success = await ref.read(authProvider.notifier).login(email, password);

    if (success && mounted) {
      context.go('/encargado/home');
    } else if (mounted) {
      final error = ref.read(authProvider).error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error ?? 'Error al iniciar sesión')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: Colors.white, // evita la franja morada bajo la ola
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHero(),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('Correo'),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    style: const TextStyle(fontSize: 16, color: AppTheme.textDark),
                    decoration: _inputDecoration(
                      hint: 'carolina.perez@correo.cl',
                      icon: Icons.mail_outline,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _label('Contraseña'),
                  TextField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    style: const TextStyle(fontSize: 16, color: AppTheme.textDark),
                    decoration: _inputDecoration(
                      hint: '••••••••••',
                      icon: Icons.lock_outline,
                      suffix: IconButton(
                        tooltip: 'Mostrar u ocultar contraseña',
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: AppTheme.textGrey,
                        ),
                        onPressed: () =>
                            setState(() => _obscurePassword = !_obscurePassword),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {},
                      child: const Text(
                        '¿Olvidaste tu acceso?',
                        style: TextStyle(
                          color: _link,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          decoration: TextDecoration.underline,
                          decorationColor: _link
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Botón Ingresar con sombra de color, como en el mockup
                  DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: _cta.withOpacity(0.35),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: authState.isLoading ? null : _handleLogin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _cta,
                        foregroundColor: _ctaText,
                        elevation: 0,
                        minimumSize: const Size.fromHeight(54),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: authState.isLoading
                          ? SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                  color: _ctaText, strokeWidth: 2),
                            )
                          : const Text(
                              'Ingresar',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w700),
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Center(
                    child: Text(
                      'Método de acceso por confirmar.',
                      style: TextStyle(color: AppTheme.textGrey, fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHero() {
    return ClipPath(
      clipper: _HeroWaveClipper(),
      child: Container(
        width: double.infinity,
        height: 410,
        // Base morada + resplandor naranja arriba a la derecha
        decoration: const BoxDecoration(color: AppTheme.primaryPurple),
        child: Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0.9, -0.84),
              radius: 0.62,
              colors: [
                AppTheme.accentOrange,
                AppTheme.orangeDeep,
                Color(0x00EA580C),
              ],
              stops: [0.0, 0.35, 1.0],
            ),
          ),
          padding: const EdgeInsets.fromLTRB(24, 56, 24, 56),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(
                        color: Colors.white, shape: BoxShape.circle),
                    child: const Icon(Icons.sports_soccer,
                        color: AppTheme.orangeDeep, size: 26),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'VolgAthletics',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 18),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              const Text(
                'Bienvenido',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 38,
                  fontWeight: FontWeight.w900,
                  height: 1.05,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Un club para cada deporte.\nInicia sesión para continuar.',
                style: TextStyle(
                    color: Color(0xFFE5E7EB), fontSize: 17, height: 1.35),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 8,
                children: const [
                  _SportIcon(Icons.sports_soccer),
                  _SportIcon(Icons.sports_basketball),
                  _SportIcon(Icons.sports_tennis),
                  _SportIcon(Icons.sports_volleyball),
                  _SportIcon(Icons.pool),
                  _SportIcon(Icons.directions_run),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Fútbol · Básquetbol · Tenis · Vóleibol · Natación · Atletismo y más',
                style: TextStyle(color: Color(0xFFD1D5DB), fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(text,
            style: const TextStyle(fontSize: 13, color: AppTheme.textGrey)),
      );

  InputDecoration _inputDecoration(
      {required String hint, required IconData icon, Widget? suffix}) {
    OutlineInputBorder border(Color c) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c),
        );
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
      prefixIcon: Icon(icon, color: AppTheme.textGrey),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 15),
      enabledBorder: border(AppTheme.border),
      focusedBorder: border(AppTheme.buttonPurple),
    );
  }
}

class _SportIcon extends StatelessWidget {
  final IconData icon;
  const _SportIcon(this.icon);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(0.14),
      ),
      child: Icon(icon, color: Colors.white, size: 24),
    );
  }
}
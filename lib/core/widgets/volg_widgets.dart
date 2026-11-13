import 'package:flutter/material.dart';
import '../config/app_theme.dart';

/// Widgets compartidos por todas las pantallas (mismo look en todos los roles).
/// Guárdalo como lib/core/widgets/volg_widgets.dart

BoxDecoration volgCardDecoration({Color color = Colors.white}) => BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(22),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF0B0F14).withValues(alpha: 0.07),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ],
    );

/// Cabecera morada con resplandor naranjo y bordes inferiores redondeados.
class VolgHeader extends StatelessWidget {
  final Widget child;
  const VolgHeader({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      child: Container(
        color: AppTheme.deepPurple,
        child: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.topRight,
              radius: 1.0,
              colors: [
                AppTheme.accentOrange,
                AppTheme.orangeDark,
                Color(0x00C2410C),
              ],
              stops: [0.0, 0.39, 1.0],
            ),
          ),
          padding: EdgeInsets.fromLTRB(20, topInset + 24, 20, 24),
          child: child,
        ),
      ),
    );
  }
}

class VolgAvatar extends StatelessWidget {
  final String initials;
  const VolgAvatar(this.initials, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
          color: AppTheme.accentOrange, shape: BoxShape.circle),
      child: Text(initials,
          style: const TextStyle(
              color: AppTheme.textDark, fontWeight: FontWeight.w900)),
    );
  }
}

/// Botón cuadrado translúcido de la cabecera (campana, volver).
class VolgHeaderButton extends StatelessWidget {
  final IconData icon;
  final String semanticLabel;
  final VoidCallback onTap;
  const VolgHeaderButton(
      {super.key,
      required this.icon,
      required this.semanticLabel,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Icon(icon, color: Colors.white, semanticLabel: semanticLabel),
        ),
      ),
    );
  }
}

/// Chip de estado: siempre icono + texto, nunca solo color.
class VolgChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color background;
  final Color foreground;

  const VolgChip({
    super.key,
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
  });

  const VolgChip.success({super.key, required this.label, this.icon = Icons.check})
      : background = const Color(0xFFDCFCE7),
        foreground = const Color(0xFF14532D);

  const VolgChip.warning(
      {super.key, required this.label, this.icon = Icons.schedule})
      : background = const Color(0xFFFEF3C7),
        foreground = const Color(0xFF78350F);

  const VolgChip.neutral(
      {super.key, required this.label, this.icon = Icons.schedule})
      : background = const Color(0xFFE5E7EB),
        foreground = const Color(0xFF1F2937);

  const VolgChip.danger({super.key, required this.label, this.icon = Icons.close})
      : background = const Color(0xFFFEE2E2),
        foreground = const Color(0xFF7F1D1D);

  const VolgChip.scheduled(
      {super.key, required this.label, this.icon = Icons.schedule})
      : background = const Color(0xFFFFE4D1),
        foreground = const Color(0xFF7C2D12);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: foreground),
          const SizedBox(width: 4),
          Text(label,
              style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w500, color: foreground)),
        ],
      ),
    );
  }
}

class VolgPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  const VolgPrimaryButton(
      {super.key, required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final activo = onPressed != null;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: activo
            ? [
                BoxShadow(
                  color: AppTheme.accentOrange.withValues(alpha: 0.35),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.accentOrange,
          foregroundColor: AppTheme.textDark,
          disabledBackgroundColor: const Color(0xFFE5E7EB),
          disabledForegroundColor: const Color(0xFF6B7280),
          elevation: 0,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        child: Text(label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      ),
    );
  }
}

class VolgNavItem {
  final IconData icon;
  final String label;
  const VolgNavItem(this.icon, this.label);
}

class VolgBottomNav extends StatelessWidget {
  final List<VolgNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  const VolgBottomNav(
      {super.key,
      required this.items,
      required this.currentIndex,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppTheme.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 76,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => onTap(i),
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            width: 3,
                            color: i == currentIndex
                                ? AppTheme.accentOrange
                                : Colors.transparent,
                          ),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            items[i].icon,
                            size: 24,
                            color: i == currentIndex
                                ? AppTheme.orangeDeep
                                : AppTheme.textGrey,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            items[i].label,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: i == currentIndex
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              color: i == currentIndex
                                  ? AppTheme.textDark
                                  : AppTheme.textGrey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import '../../../../core/config/app_theme.dart';

class EncargadoHomeScreen extends StatelessWidget {
  const EncargadoHomeScreen({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      body: Column(
        children: [
          const _Header(),
          Expanded(
            child: CustomScrollView(
              slivers: [
                // Rellena el alto restante: el botón queda abajo y, si la
                // pantalla es baja, todo hace scroll sin overflow.
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: const [
                              Expanded(
                                  child: _StatTile(
                                      value: '4', label: 'Clases hoy', dark: true)),
                              SizedBox(width: 12),
                              Expanded(
                                  child: _StatTile(
                                      value: '7', label: 'Pagos pendientes')),
                              SizedBox(width: 12),
                              Expanded(
                                  child: _StatTile(value: '2', label: 'Reservas')),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Próximas clases',
                              style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textDark),
                            ),
                            TextButton(
                              onPressed: () {},
                              child: const Text(
                                'Ver agenda',
                                style: TextStyle(
                                  color: AppTheme.orangeDark,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  decoration: TextDecoration.underline,
                                  decorationColor: AppTheme.orangeDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const _ClassCard(
                          leading: _TimeBlock(start: '17:30', end: '19:00'),
                          title: 'Fútbol Sub-12',
                          subtitle: 'Nicolás Rojas · Cancha 2',
                        ),
                        const SizedBox(height: 16),
                        const _ClassCard(
                          leading: _IconTile(Icons.waves),
                          title: 'Natación Nivel 2',
                          subtitle: '18:00 – 19:00 · Piscina 1',
                        ),
                        const Spacer(),
                        const SizedBox(height: 16),
                        _PrimaryButton(
                          label: 'Programar clase',
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _BottomNav(
        currentIndex: 0,
        onTap: (i) {
          // TODO: navegar con go_router (Inicio, Clases, Canchas, Pagos)
        },
      ),
    );
  }
}

// ---------------------------------------------------------------- Cabecera

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      child: Container(
        color: AppTheme.deepPurple,
        child: Container(
          width: double.infinity,
          // Resplandor naranja arriba a la derecha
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                        color: AppTheme.accentOrange, shape: BoxShape.circle),
                    child: const Text('CM',
                        style: TextStyle(
                            color: AppTheme.textDark,
                            fontWeight: FontWeight.w900)),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text('Encargado de sucursal',
                        style: TextStyle(
                            color: Color(0xFFE5E7EB), fontSize: 14)),
                  ),
                  Material(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {},
                      child: const SizedBox(
                        width: 48,
                        height: 48,
                        child: Icon(Icons.notifications_none,
                            color: Colors.white, semanticLabel: 'Notificaciones'),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Text('Sucursal Centro',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              const Text('Viernes 6 de noviembre',
                  style: TextStyle(color: Color(0xFFE5E7EB), fontSize: 15)),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------- Componentes

BoxDecoration _cardDecoration({Color color = Colors.white}) => BoxDecoration(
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

class _StatTile extends StatelessWidget {
  final String value;
  final String label;
  final bool dark;
  const _StatTile({required this.value, required this.label, this.dark = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration:
          _cardDecoration(color: dark ? AppTheme.deepPurple : Colors.white),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: dark ? AppTheme.accentOrange : AppTheme.orangeDark,
              )),
          Text(label,
              style: TextStyle(
                fontSize: 13,
                color: dark ? const Color(0xFFE5E7EB) : AppTheme.textGrey,
              )),
        ],
      ),
    );
  }
}

class _ClassCard extends StatelessWidget {
  final Widget leading;
  final String title;
  final String subtitle;
  const _ClassCard(
      {required this.leading, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          leading,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textDark)),
                Text(subtitle,
                    style: const TextStyle(
                        fontSize: 14, color: AppTheme.textGrey)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const _StatusChip(label: 'Programada'),
        ],
      ),
    );
  }
}

class _TimeBlock extends StatelessWidget {
  final String start;
  final String end;
  const _TimeBlock({required this.start, required this.end});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.accentOrange,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(start,
              style: const TextStyle(
                  color: AppTheme.textDark,
                  fontSize: 20,
                  fontWeight: FontWeight.w900)),
          Text(end,
              style: const TextStyle(color: AppTheme.textDark, fontSize: 12)),
        ],
      ),
    );
  }
}

class _IconTile extends StatelessWidget {
  final IconData icon;
  const _IconTile(this.icon);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: AppTheme.orangeTint,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, color: AppTheme.orangeDark),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  const _StatusChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE4D1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.schedule, size: 16, color: Color(0xFF7C2D12)),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF7C2D12))),
        ],
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  const _PrimaryButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppTheme.accentOrange.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.accentOrange,
          foregroundColor: AppTheme.textDark,
          elevation: 0,
          minimumSize: const Size.fromHeight(54),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        child: Text(label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      ),
    );
  }
}

// ------------------------------------------------------- Navegación inferior

class _BottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  const _BottomNav({required this.currentIndex, required this.onTap});

  static const _items = [
    (Icons.home_outlined, 'Inicio'),
    (Icons.calendar_today_outlined, 'Clases'),
    (Icons.stadium_outlined, 'Canchas'),
    (Icons.credit_card_outlined, 'Pagos'),
  ];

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
              for (var i = 0; i < _items.length; i++)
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
                            _items[i].$1,
                            size: 24,
                            color: i == currentIndex
                                ? AppTheme.orangeDeep
                                : AppTheme.textGrey,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _items[i].$2,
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
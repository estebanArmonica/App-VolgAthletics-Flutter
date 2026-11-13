import 'package:flutter/material.dart';
import '../../../../core/config/app_theme.dart';
import '../../../../core/widgets/volg_widgets.dart';

class _Pago {
  final String id;
  final String concepto;
  final String periodo;
  final String? vence; // solo pagos pendientes
  final int importe;
  final bool pagado;
  const _Pago({
    required this.id,
    required this.concepto,
    required this.periodo,
    this.vence,
    required this.importe,
    required this.pagado,
  });
}

class _AlumnoACargo {
  final String nombre;
  final String grupo;
  final List<_Pago> pagos;
  const _AlumnoACargo(this.nombre, this.grupo, this.pagos);
}

class PagosScreen extends StatefulWidget {
  const PagosScreen({Key? key}) : super(key: key);

  @override
  State<PagosScreen> createState() => _PagosScreenState();
}

class _PagosScreenState extends State<PagosScreen> {
  // TODO: reemplazar por los alumnos vinculados y sus pagos reales.
  // Los importes son ilustrativos; la moneda está por definir.
  static const _alumnos = [
    _AlumnoACargo('Martina Pérez', 'Fútbol Sub-12', [
      _Pago(
          id: 'm-nov',
          concepto: 'Mensualidad',
          periodo: 'Noviembre 2026',
          vence: '10 nov',
          importe: 25000,
          pagado: false),
      _Pago(
          id: 'm-oct',
          concepto: 'Mensualidad',
          periodo: 'Octubre 2026',
          importe: 25000,
          pagado: true),
    ]),
    _AlumnoACargo('Tomás Pérez', 'Fútbol Sub-12', [
      _Pago(
          id: 't-nov',
          concepto: 'Mensualidad',
          periodo: 'Noviembre 2026',
          vence: '10 nov',
          importe: 25000,
          pagado: false),
      _Pago(
          id: 't-oct',
          concepto: 'Mensualidad',
          periodo: 'Octubre 2026',
          importe: 25000,
          pagado: true),
    ]),
  ];

  int _indice = 0;
  String? _seleccionado;

  _AlumnoACargo get _actual => _alumnos[_indice];
  List<_Pago> get _pendientes =>
      _actual.pagos.where((p) => !p.pagado).toList();
  List<_Pago> get _historial => _actual.pagos.where((p) => p.pagado).toList();

  @override
  void initState() {
    super.initState();
    _seleccionado = _pendientes.firstOrNull?.id;
  }

  void _cambiarAlumno(int i) {
    setState(() {
      _indice = i;
      // Todo se actualiza con el alumno; el concepto vuelve al primero pendiente.
      _seleccionado = _pendientes.firstOrNull?.id;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pendientes = _pendientes;
    final historial = _historial;

    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${_actual.nombre} · ${_actual.grupo}',
                            style: const TextStyle(
                                fontSize: 14, color: AppTheme.textGrey)),
                        const SizedBox(height: 16),
                        const _SectionTitle('Pendiente'),
                        const SizedBox(height: 16),
                        if (pendientes.isEmpty)
                          const _EmptyCard('No hay pagos pendientes')
                        else
                          for (final p in pendientes) ...[
                            _PendienteCard(
                              pago: p,
                              selected: p.id == _seleccionado,
                              onTap: () => setState(() => _seleccionado = p.id),
                            ),
                            const SizedBox(height: 16),
                          ],
                        if (historial.isNotEmpty) ...[
                          const _SectionTitle('Historial'),
                          const SizedBox(height: 16),
                          for (final p in historial) ...[
                            _HistorialCard(pago: p),
                            const SizedBox(height: 16),
                          ],
                        ],
                        const Spacer(),
                        const SizedBox(height: 16),
                        VolgPrimaryButton(
                          label: 'Continuar al resumen',
                          onPressed: _seleccionado == null
                              ? null
                              : () {
                                  // TODO: abrir el resumen de pago con
                                  // _actual y el pago _seleccionado.
                                },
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
      bottomNavigationBar: VolgBottomNav(
        currentIndex: 2,
        items: const [
          VolgNavItem(Icons.home_outlined, 'Inicio'),
          VolgNavItem(Icons.calendar_today_outlined, 'Asistencia'),
          VolgNavItem(Icons.credit_card_outlined, 'Pagos'),
        ],
        onTap: (i) {
          // TODO: navegar con go_router (Inicio, Asistencia, Pagos)
        },
      ),
    );
  }

  Widget _buildHeader() {
    return VolgHeader(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const VolgAvatar('CP'),
              const SizedBox(width: 12),
              const Expanded(
                child: Text('Apoderada · Carolina Pérez',
                    style: TextStyle(color: Color(0xFFE5E7EB), fontSize: 14)),
              ),
              VolgHeaderButton(
                icon: Icons.notifications_none,
                semanticLabel: 'Notificaciones',
                onTap: () {},
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text('Pagos',
              style: TextStyle(
                  color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          const Text('Alumno a cargo',
              style: TextStyle(color: Color(0xFFE5E7EB), fontSize: 15)),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < _alumnos.length; i++)
                _AlumnoPill(
                  label: _alumnos[i].nombre,
                  selected: i == _indice,
                  onTap: () => _cambiarAlumno(i),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------- Componentes

String _importe(int n) {
  final miles = n
      .toString()
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');
  return '\$ $miles';
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(
          fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textDark));
}

class _AlumnoPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _AlumnoPill(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: 'Alumno $label',
      child: Material(
        color: selected ? AppTheme.accentOrange : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Container(
            height: 48,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: selected
                  ? null
                  : Border.all(color: const Color(0xFF9CA3AF), width: 1.5),
            ),
            child: Text(label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? AppTheme.textDark : Colors.white,
                )),
          ),
        ),
      ),
    );
  }
}

class _PendienteCard extends StatelessWidget {
  final _Pago pago;
  final bool selected;
  final VoidCallback onTap;
  const _PendienteCard(
      {required this.pago, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: volgCardDecoration().copyWith(
            border: Border.all(
              color: selected ? AppTheme.accentOrange : Colors.transparent,
              width: 2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppTheme.orangeTint,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.credit_card_outlined,
                        color: AppTheme.orangeDark),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(pago.concepto,
                        style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textDark)),
                  ),
                  const VolgChip.warning(label: 'Pendiente'),
                ],
              ),
              const SizedBox(height: 6),
              Text('${pago.periodo} · vence ${pago.vence}',
                  style: const TextStyle(fontSize: 14, color: AppTheme.textGrey)),
              const SizedBox(height: 6),
              Text(_importe(pago.importe),
                  style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.textDark)),
              const SizedBox(height: 6),
              const Text('Importe ilustrativo · moneda por definir',
                  style: TextStyle(fontSize: 14, color: AppTheme.textGrey)),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistorialCard extends StatelessWidget {
  final _Pago pago;
  const _HistorialCard({required this.pago});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: volgCardDecoration(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(pago.concepto,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, color: AppTheme.textDark)),
              Text(pago.periodo,
                  style: const TextStyle(fontSize: 14, color: AppTheme.textGrey)),
            ],
          ),
          const VolgChip.success(label: 'Pagado'),
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  final String text;
  const _EmptyCard(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: volgCardDecoration(),
      child: Text(text,
          style: const TextStyle(fontSize: 14, color: AppTheme.textGrey)),
    );
  }
}
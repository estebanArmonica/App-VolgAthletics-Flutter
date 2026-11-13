import 'package:flutter/material.dart';
import '../../../../core/config/app_theme.dart';
import '../../../../core/widgets/volg_widgets.dart';

enum Asistencia { presente, ausente }

class _Alumno {
  final String id;
  final String nombre;
  final String iniciales;
  const _Alumno(this.id, this.nombre, this.iniciales);
}

class ProfesorAsistenciaScreen extends StatefulWidget {
  const ProfesorAsistenciaScreen({Key? key}) : super(key: key);

  @override
  State<ProfesorAsistenciaScreen> createState() =>
      _ProfesorAsistenciaScreenState();
}

class _ProfesorAsistenciaScreenState extends State<ProfesorAsistenciaScreen> {
  // TODO: reemplazar por los datos reales de la clase y sus alumnos.
  static const _grupo = 'Fútbol Sub-12';
  static const _detalleClase = 'Vie 6 nov · 17:30 – 19:00 · Cancha 2';
  static const _alumnos = [
    _Alumno('1', 'Martina Pérez', 'MP'),
    _Alumno('2', 'Tomás Pérez', 'TP'),
  ];

  // null = "Sin registrar". Nunca se convierte solo en ausente.
  final Map<String, Asistencia?> _estado = {
    '1': Asistencia.presente,
    '2': null,
  };
  bool _guardando = false;

  int get _pendientes => _alumnos.where((a) => _estado[a.id] == null).length;
  int get _registrados => _alumnos.length - _pendientes;

  void _marcar(String id, Asistencia valor) {
    setState(() {
      // Tocar de nuevo el estado elegido lo devuelve a "Sin registrar".
      _estado[id] = _estado[id] == valor ? null : valor;
    });
  }

  Future<void> _guardar() async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _guardando = true);
    try {
      await _guardarEnServidor(Map.of(_estado));
      messenger.showSnackBar(const SnackBar(content: Text('Asistencia guardada')));
    } catch (_) {
      // Los cambios se conservan para reintentar.
      messenger.showSnackBar(const SnackBar(
          content: Text('No se pudo guardar. Tus cambios se conservaron.')));
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Future<void> _guardarEnServidor(Map<String, Asistencia?> estado) async {
    // TODO: enviar a tu API. Los alumnos en null se envían como
    // "sin registrar", no como ausentes.
    await Future<void>.value();
  }

  @override
  Widget build(BuildContext context) {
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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Alumnos',
                                style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textDark)),
                            _pendientes == 0
                                ? const VolgChip.success(label: 'Todo registrado')
                                : VolgChip.warning(
                                    label: '$_pendientes sin registrar'),
                          ],
                        ),
                        const SizedBox(height: 16),
                        for (final a in _alumnos) ...[
                          _AlumnoCard(
                            alumno: a,
                            estado: _estado[a.id],
                            onChanged: (v) => _marcar(a.id, v),
                          ),
                          const SizedBox(height: 16),
                        ],
                        Center(
                          child: TextButton(
                            // TODO: abrir la observación de salud del alumno
                            onPressed: () {},
                            child: const Text(
                              'Agregar observación de salud',
                              style: TextStyle(
                                color: AppTheme.orangeDark,
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                decoration: TextDecoration.underline,
                                decorationColor: AppTheme.orangeDark,
                              ),
                            ),
                          ),
                        ),
                        const Spacer(),
                        const SizedBox(height: 16),
                        VolgPrimaryButton(
                          label: _guardando ? 'Guardando…' : 'Guardar asistencia',
                          onPressed: _guardando ? null : _guardar,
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
        currentIndex: 1,
        items: const [
          VolgNavItem(Icons.home_outlined, 'Inicio'),
          VolgNavItem(Icons.calendar_today_outlined, 'Clases'),
          VolgNavItem(Icons.person_outline, 'Grupos'),
        ],
        onTap: (i) {
          // TODO: navegar con go_router (Inicio, Clases, Grupos)
        },
      ),
    );
  }

  Widget _buildHeader() {
    final progreso = _alumnos.isEmpty ? 0.0 : _registrados / _alumnos.length;
    return VolgHeader(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const VolgAvatar('NR'),
              const SizedBox(width: 12),
              const Expanded(
                child: Text('Profesor · Sucursal Centro',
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
          const Text(_grupo,
              style: TextStyle(
                  color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          const Text(_detalleClase,
              style: TextStyle(color: Color(0xFFE5E7EB), fontSize: 15)),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progreso,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              valueColor: const AlwaysStoppedAnimation(AppTheme.accentOrange),
            ),
          ),
          const SizedBox(height: 8),
          Text('$_registrados de ${_alumnos.length} registrados',
              style: const TextStyle(color: Color(0xFFE5E7EB), fontSize: 13)),
        ],
      ),
    );
  }
}

class _AlumnoCard extends StatelessWidget {
  final _Alumno alumno;
  final Asistencia? estado;
  final ValueChanged<Asistencia> onChanged;
  const _AlumnoCard(
      {required this.alumno, required this.estado, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final Widget chip = switch (estado) {
      Asistencia.presente => const VolgChip.success(label: 'Presente'),
      Asistencia.ausente => const VolgChip.danger(label: 'Ausente'),
      null => const VolgChip.neutral(label: 'Sin registrar'),
    };
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: volgCardDecoration(),
      child: Column(
        children: [
          Row(
            children: [
              VolgAvatar(alumno.iniciales),
              const SizedBox(width: 12),
              Expanded(
                child: Text(alumno.nombre,
                    style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textDark)),
              ),
              chip,
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _EstadoButton(
                  label: 'Presente',
                  selected: estado == Asistencia.presente,
                  onTap: () => onChanged(Asistencia.presente),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _EstadoButton(
                  label: 'Ausente',
                  selected: estado == Asistencia.ausente,
                  onTap: () => onChanged(Asistencia.ausente),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EstadoButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _EstadoButton(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? AppTheme.deepPurple : Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: selected
                  ? null
                  : Border.all(color: AppTheme.border, width: 1.5),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (selected) ...[
                  const Icon(Icons.check, size: 16, color: Colors.white),
                  const SizedBox(width: 4),
                ],
                Text(label,
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: selected ? Colors.white : AppTheme.textDark)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
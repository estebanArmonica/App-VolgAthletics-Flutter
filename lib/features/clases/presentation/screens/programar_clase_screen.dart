import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/config/app_theme.dart';
import '../../data/clases_provider.dart';

class ProgramarClaseScreen extends ConsumerStatefulWidget {
  const ProgramarClaseScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ProgramarClaseScreen> createState() =>
      _ProgramarClaseScreenState();
}

class _ProgramarClaseScreenState extends ConsumerState<ProgramarClaseScreen> {
  // Grupos y profesores siguen fijos; cámbialos por providers cuando
  // estén en la base de datos.
  static const _grupos = ['Fútbol Sub-12', 'Natación Nivel 2', 'Básquet Juvenil'];
  static const _profesores = ['Nicolás Rojas', 'María Silva'];

  String _grupo = 'Fútbol Sub-12';
  String _profesor = 'Nicolás Rojas';
  String? _espacioId;
  DateTime _fecha = DateTime.now();
  TimeOfDay _inicio = const TimeOfDay(hour: 17, minute: 30);
  TimeOfDay _fin = const TimeOfDay(hour: 19, minute: 0);
  bool _guardando = false;

  static int _min(TimeOfDay t) => t.hour * 60 + t.minute;
  bool get _horarioValido => _min(_fin) > _min(_inicio);

  @override
  Widget build(BuildContext context) {
    final espacios = ref.watch(espaciosProvider).valueOrNull ?? const <Espacio>[];

    // Espacio efectivo: el elegido o, por defecto, el primero registrado.
    final espacioId = espacios.any((e) => e.id == _espacioId)
        ? _espacioId
        : (espacios.isEmpty ? null : espacios.first.id);
    final espacioActual = espacios.where((e) => e.id == espacioId).firstOrNull;

    // Solo se consulta si hay espacios registrados y el horario es válido.
    final consulta = (espacioId != null && _horarioValido)
        ? ConsultaDisponibilidad(
            espacioId: espacioId, fecha: _fecha, inicio: _inicio, fin: _fin)
        : null;
    final disp = consulta == null ? null : ref.watch(disponibilidadProvider(consulta));
    final resultado = disp?.valueOrNull;
    final conflicto = resultado?.conflicto;
    final alternativa = resultado?.alternativas.firstOrNull;

    // Botón: con conflicto y alternativa, la usa; sin alternativa, deshabilitado.
    final String etiqueta;
    final VoidCallback? accion;
    if (_guardando) {
      etiqueta = 'Guardando…';
      accion = null;
    } else if (conflicto != null && alternativa != null) {
      etiqueta = 'Usar ${alternativa.nombre} y confirmar';
      accion = () => _confirmar(alternativa.id);
    } else if (conflicto != null || resultado == null) {
      etiqueta = 'Programar clase';
      accion = null;
    } else {
      etiqueta = 'Programar clase';
      accion = () => _confirmar(espacioId!);
    }

    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      body: Column(
        children: [
          _Header(onBack: () => context.canPop() ? context.pop() : null),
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
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF0B0F14)
                                    .withValues(alpha: 0.07),
                                blurRadius: 16,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _Dropdown(
                                label: 'Grupo',
                                value: _grupo,
                                items: {for (final g in _grupos) g: g},
                                onChanged: (v) => setState(() => _grupo = v),
                              ),
                              const SizedBox(height: 10),
                              _Dropdown(
                                label: 'Profesor',
                                value: _profesor,
                                items: {for (final p in _profesores) p: p},
                                onChanged: (v) => setState(() => _profesor = v),
                              ),
                              const SizedBox(height: 10),
                              _Field(
                                label: 'Fecha',
                                child: _ValueBox(
                                  text: _fechaLarga(_fecha),
                                  onTap: _elegirFecha,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: _Field(
                                      label: 'Inicio',
                                      child: _ValueBox(
                                        text: _hhmm(_inicio),
                                        onTap: () => _elegirHora(true),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _Field(
                                      label: 'Término',
                                      child: _ValueBox(
                                        text: _hhmm(_fin),
                                        onTap: () => _elegirHora(false),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (!_horarioValido)
                                const Padding(
                                  padding: EdgeInsets.only(top: 6),
                                  child: Text(
                                    'El término debe ser posterior al inicio.',
                                    style: TextStyle(
                                        fontSize: 13, color: Color(0xFF7F1D1D)),
                                  ),
                                ),
                              const SizedBox(height: 10),
                              _Dropdown(
                                label: 'Cancha o espacio',
                                value: espacioId,
                                items: {for (final e in espacios) e.id: e.nombre},
                                hint: 'Sin espacios registrados',
                                onChanged: (v) => setState(() => _espacioId = v),
                              ),
                            ],
                          ),
                        ),
                        // Solo aparece si hay espacios, el horario es válido
                        // y la base de datos devolvió un conflicto real.
                        if (conflicto != null) ...[
                          const SizedBox(height: 14),
                          _ConflictAlert(
                            titulo: '${espacioActual?.nombre ?? 'El espacio'} ocupada',
                            detalle:
                                '${conflicto.descripcion} de ${_hhmm(conflicto.inicio)} '
                                'a ${_hhmm(conflicto.fin)}.'
                                '${alternativa != null ? ' ${alternativa.nombre} está disponible.' : ''}',
                          ),
                        ],
                        const Spacer(),
                        const SizedBox(height: 16),
                        _PrimaryButton(label: etiqueta, onPressed: accion),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _elegirFecha() async {
    final hoy = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime(hoy.year, hoy.month, hoy.day),
      lastDate: DateTime(hoy.year + 1, hoy.month, hoy.day),
    );
    if (d != null) setState(() => _fecha = d);
  }

  Future<void> _elegirHora(bool esInicio) async {
    final t = await showTimePicker(
      context: context,
      initialTime: esInicio ? _inicio : _fin,
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (t != null) setState(() => esInicio ? _inicio = t : _fin = t);
  }

  /// Revalida justo antes de guardar, para evitar choques simultáneos.
  Future<void> _confirmar(String espacioId) async {
    final repo = ref.read(clasesRepositoryProvider);
    final franja = ConsultaDisponibilidad(
        espacioId: espacioId, fecha: _fecha, inicio: _inicio, fin: _fin);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _guardando = true);
    try {
      final r = await repo.consultarDisponibilidad(franja);
      if (r.conflicto != null) throw const EspacioNoDisponibleException();
      await repo.programarClase(grupo: _grupo, profesor: _profesor, franja: franja);
      if (!mounted) return;
      messenger.showSnackBar(const SnackBar(content: Text('Clase programada')));
      if (context.canPop()) context.pop(true);
    } on EspacioNoDisponibleException {
      // Se conservan los datos del formulario para elegir otra franja.
      ref.invalidate(disponibilidadProvider);
      messenger.showSnackBar(const SnackBar(
          content: Text('La franja dejó de estar disponible. Elige otra.')));
    } catch (_) {
      messenger.showSnackBar(const SnackBar(
          content: Text('No se pudo guardar. Intenta nuevamente.')));
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }
}

// ---------------------------------------------------------------- Formato

String _hhmm(TimeOfDay t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

String _fechaLarga(DateTime d) {
  const dias = ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo'];
  const meses = ['enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio',
    'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'];
  return '${dias[d.weekday - 1]} ${d.day} de ${meses[d.month - 1]}';
}

// ---------------------------------------------------------------- Cabecera

class _Header extends StatelessWidget {
  final VoidCallback onBack;
  const _Header({required this.onBack});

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
          child: Row(
            children: [
              Material(
                color: Colors.white.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: onBack,
                  child: const SizedBox(
                    width: 48,
                    height: 48,
                    child: Icon(Icons.chevron_left,
                        color: Colors.white, size: 28, semanticLabel: 'Volver'),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Programar clase',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900)),
                  Text('Sucursal Centro',
                      style: TextStyle(color: Color(0xFFE5E7EB), fontSize: 14)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------- Componentes

class _Field extends StatelessWidget {
  final String label;
  final Widget child;
  const _Field({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 13, color: AppTheme.textGrey)),
        const SizedBox(height: 4),
        child,
      ],
    );
  }
}

class _ValueBox extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  const _ValueBox({required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        height: 50,
        width: double.infinity,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.border),
        ),
        child: Text(text,
            style: const TextStyle(fontSize: 16, color: AppTheme.textDark)),
      ),
    );
  }
}

class _Dropdown extends StatelessWidget {
  final String label;
  final String? value;
  final Map<String, String> items; // valor -> texto
  final String? hint;
  final ValueChanged<String> onChanged;
  const _Dropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color c) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c),
        );
    return _Field(
      label: label,
      child: DropdownButtonFormField<String>(
        // La key fuerza a reconstruir el campo si el valor cambia por código.
        key: ValueKey('$label-$value-${items.length}'),
        initialValue: items.containsKey(value) ? value : null,
        isExpanded: true,
        icon: const Icon(Icons.keyboard_arrow_down, color: AppTheme.textGrey),
        style: const TextStyle(fontSize: 16, color: AppTheme.textDark),
        hint: hint == null
            ? null
            : Text(hint!,
                style: const TextStyle(fontSize: 16, color: Color(0xFF9CA3AF))),
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          enabledBorder: border(AppTheme.border),
          disabledBorder: border(AppTheme.border),
          focusedBorder: border(AppTheme.accentOrange),
        ),
        items: [
          for (final e in items.entries)
            DropdownMenuItem(value: e.key, child: Text(e.value)),
        ],
        onChanged: items.isEmpty ? null : (v) => v == null ? null : onChanged(v),
      ),
    );
  }
}

class _ConflictAlert extends StatelessWidget {
  final String titulo;
  final String detalle;
  const _ConflictAlert({required this.titulo, required this.detalle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFEE2E2),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded, color: Color(0xFF7F1D1D)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, color: Color(0xFF7F1D1D))),
                Text(detalle,
                    style: const TextStyle(fontSize: 14, color: Color(0xFF7F1D1D))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  const _PrimaryButton({required this.label, required this.onPressed});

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
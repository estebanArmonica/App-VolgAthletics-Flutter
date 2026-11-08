class AlumnoAsistencia {
  final String id;
  final String nombre;
  final String iniciales;
  final bool? asistio; // null = sin registrar, true = presente, false = ausente

  AlumnoAsistencia({
    required this.id,
    required this.nombre,
    required this.iniciales,
    this.asistio,
  });
}
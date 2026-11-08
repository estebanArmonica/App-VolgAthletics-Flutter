import 'package:flutter/material.dart';
import '../../../../core/config/app_theme.dart';
import '../../domain/models/alumno_asistencia.dart';

class AsistenciaScreen extends StatefulWidget {
  const AsistenciaScreen({Key? key}) : super(key: key);

  @override
  State<AsistenciaScreen> createState() => _AsistenciaScreenState();
}

class _AsistenciaScreenState extends State<AsistenciaScreen> {
  // Datos simulados basados en el mockup
  final List<AlumnoAsistencia> alumnos = [
    AlumnoAsistencia(id: '1', nombre: 'Martina Pérez', iniciales: 'MP', asistio: true),
    AlumnoAsistencia(id: '2', nombre: 'Tomás Pérez', iniciales: 'TP', asistio: null),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Profesor · Sucursal Centro', style: TextStyle(fontSize: 12, color: AppTheme.textGrey)),
            Text('Fútbol Sub-12', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      body: Column(
        children: [
          // Sub-header con detalles de la clase
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                const Text('Vie 6 nov · 17:30 - 19:00 · Cancha 2', style: TextStyle(color: AppTheme.textGrey, fontSize: 14)),
                const SizedBox(height: 24),
                
                // Contador de registrados
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Alumnos', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    Text(
                      '${alumnos.where((a) => a.asistio != null).length} de ${alumnos.length} registrados',
                      style: const TextStyle(color: AppTheme.textGrey, fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.info_outline, size: 16, color: AppTheme.accentOrange),
                    const SizedBox(width: 4),
                    Text(
                      '${alumnos.where((a) => a.asistio == null).length} sin registrar',
                      style: const TextStyle(color: AppTheme.accentOrange, fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
          
          // Lista de Alumnos
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              itemCount: alumnos.length,
              itemBuilder: (context, index) {
                final alumno = alumnos[index];
                return _buildAlumnoCard(alumno, index);
              },
            ),
          ),
          
          // Botones inferiores
          Container(
            padding: const EdgeInsets.all(24.0),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 20,
                  offset: const Offset(0, -5),
                )
              ],
            ),
            child: Column(
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    // TODO: Abrir modal de observación de salud
                  },
                  icon: const Icon(Icons.medical_services_outlined, color: AppTheme.textDark),
                  label: const Text('Agregar observación de salud', style: TextStyle(color: AppTheme.textDark)),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    side: BorderSide(color: Colors.grey.withOpacity(0.3)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {
                    // TODO: Guardar asistencia en el backend
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Asistencia guardada correctamente')),
                    );
                  },
                  child: const Text('Guardar asistencia'),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildAlumnoCard(AlumnoAsistencia alumno, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: alumno.asistio == null 
              ? Colors.grey.withOpacity(0.2) 
              : alumno.asistio! 
                  ? Colors.green.withOpacity(0.3) 
                  : Colors.red.withOpacity(0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Avatar con iniciales
              CircleAvatar(
                radius: 24,
                backgroundColor: AppTheme.primaryPurple.withOpacity(0.1),
                child: Text(
                  alumno.iniciales,
                  style: const TextStyle(color: AppTheme.primaryPurple, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 16),
              // Nombre y estado textual
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(alumno.nombre, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(
                      alumno.asistio == null 
                          ? 'Sin registrar' 
                          : alumno.asistio! 
                              ? 'Presente' 
                              : 'Ausente',
                      style: TextStyle(
                        color: alumno.asistio == null 
                            ? AppTheme.textGrey 
                            : alumno.asistio! 
                                ? Colors.green 
                                : Colors.red,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Botones de acción (Presente / Ausente)
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  label: 'Presente',
                  isSelected: alumno.asistio == true,
                  color: Colors.green,
                  onTap: () => setState(() => alumnos[index] = AlumnoAsistencia(
                    id: alumno.id, nombre: alumno.nombre, iniciales: alumno.iniciales, asistio: true,
                  )),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  label: 'Ausente',
                  isSelected: alumno.asistio == false,
                  color: Colors.red,
                  onTap: () => setState(() => alumnos[index] = AlumnoAsistencia(
                    id: alumno.id, nombre: alumno.nombre, iniciales: alumno.iniciales, asistio: false,
                  )),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required bool isSelected,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? color : Colors.grey.withOpacity(0.3),
            width: 1.5,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? color : AppTheme.textGrey,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
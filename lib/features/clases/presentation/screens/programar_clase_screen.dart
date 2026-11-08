import 'package:flutter/material.dart';
import '../../../../core/config/app_theme.dart';

class ProgramarClaseScreen extends StatefulWidget {
  const ProgramarClaseScreen({Key? key}) : super(key: key);

  @override
  State<ProgramarClaseScreen> createState() => _ProgramarClaseScreenState();
}

class _ProgramarClaseScreenState extends State<ProgramarClaseScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Controladores simulados
  String? _grupoSeleccionado = 'Fútbol Sub-12';
  String? _profesorSeleccionado = 'Nicolás Rojas';
  String? _canchaSeleccionada = 'Cancha 2';
  TimeOfDay _horaInicio = const TimeOfDay(hour: 17, minute: 30);
  TimeOfDay _horaFin = const TimeOfDay(hour: 19, minute: 0);

  bool _canchaOcupada = true; // Simulando la validación de disponibilidad

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sucursal Centro', style: TextStyle(fontSize: 12, color: AppTheme.textGrey)),
            Text('Programar clase', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDropdown(
                label: 'Grupo',
                value: _grupoSeleccionado,
                items: ['Fútbol Sub-12', 'Natación Nivel 2', 'Básquet Juvenil'],
                onChanged: (val) => setState(() => _grupoSeleccionado = val),
              ),
              const SizedBox(height: 16),
              _buildDropdown(
                label: 'Profesor',
                value: _profesorSeleccionado,
                items: ['Nicolás Rojas', 'María Silva'],
                onChanged: (val) => setState(() => _profesorSeleccionado = val),
              ),
              const SizedBox(height: 16),
              
              // Fecha
              const Text('Fecha', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textGrey)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.withOpacity(0.3)),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Viernes 13 de noviembre', style: TextStyle(fontSize: 16)),
                    Icon(Icons.calendar_today, color: AppTheme.textGrey, size: 20),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              
              // Horas
              Row(
                children: [
                  Expanded(
                    child: _buildTimePicker(
                      label: 'Inicio',
                      time: _horaInicio,
                      onTap: () async {
                        final time = await showTimePicker(context: context, initialTime: _horaInicio);
                        if (time != null) setState(() => _horaInicio = time);
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildTimePicker(
                      label: 'Término',
                      time: _horaFin,
                      onTap: () async {
                        final time = await showTimePicker(context: context, initialTime: _horaFin);
                        if (time != null) setState(() => _horaFin = time);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              _buildDropdown(
                label: 'Cancha o espacio',
                value: _canchaSeleccionada,
                items: ['Cancha 1', 'Cancha 2', 'Piscina 1'],
                onChanged: (val) => setState(() => _canchaSeleccionada = val),
              ),

              // Alerta de Cancha Ocupada (Mockup)
              if (_canchaOcupada) ...[
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.withOpacity(0.2)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.warning_amber_rounded, color: Colors.red),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$_canchaSeleccionada ocupada',
                              style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Reserva de competencia de 17:30 a 18:30. Cancha 1 está disponible.',
                              style: TextStyle(color: Colors.red, fontSize: 13),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: _canchaOcupada ? null : () {
                  if (_formKey.currentState!.validate()) {
                    // Guardar
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _canchaOcupada ? Colors.grey : AppTheme.primaryPurple,
                ),
                child: const Text('Programar clase'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown({required String label, required String? value, required List<String> items, required Function(String?) onChanged}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textGrey)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.withOpacity(0.3)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.withOpacity(0.3)),
            ),
          ),
          items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildTimePicker({required String label, required TimeOfDay time, required VoidCallback onTap}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textGrey)),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(time.format(context), style: const TextStyle(fontSize: 16)),
                const Icon(Icons.access_time, color: AppTheme.textGrey, size: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
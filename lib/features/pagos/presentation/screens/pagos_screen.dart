import 'package:flutter/material.dart';
import '../../../../core/config/app_theme.dart';

class PagosScreen extends StatefulWidget {
  const PagosScreen({Key? key}) : super(key: key);

  @override
  State<PagosScreen> createState() => _PagosScreenState();
}

class _PagosScreenState extends State<PagosScreen> {
  int _selectedAlumnoIndex = 0;
  final List<String> alumnos = ['Martina Pérez', 'Tomás Pérez'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('CP Apoderada · Carolina Pérez', style: TextStyle(fontSize: 12, color: AppTheme.textGrey)),
            Text('Pagos', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Alumno a cargo', style: TextStyle(color: AppTheme.textGrey, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            
            // Selector de Alumnos
            Row(
              children: List.generate(alumnos.length, (index) {
                final isSelected = _selectedAlumnoIndex == index;
                return Padding(
                  padding: const EdgeInsets.only(right: 12.0),
                  child: ChoiceChip(
                    label: Text(alumnos[index]),
                    selected: isSelected,
                    onSelected: (selected) => setState(() => _selectedAlumnoIndex = index),
                    selectedColor: AppTheme.primaryPurple.withOpacity(0.1),
                    labelStyle: TextStyle(
                      color: isSelected ? AppTheme.primaryPurple : AppTheme.textGrey,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(color: isSelected ? AppTheme.primaryPurple : Colors.grey.withOpacity(0.3)),
                    ),
                  ),
                );
              }),
            ),
            
            const SizedBox(height: 24),
            Text('${alumnos[_selectedAlumnoIndex]} · Fútbol Sub-12', style: const TextStyle(color: AppTheme.textGrey)),
            const SizedBox(height: 16),

            // Tarjeta Pendiente
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.red.withOpacity(0.2)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Mensualidad', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text('Pendiente', style: TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold)),
                      )
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text('Noviembre 2026 · vence 10 nov', style: TextStyle(color: AppTheme.textGrey, fontSize: 14)),
                  const SizedBox(height: 16),
                  const Text('\$ 25.000', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.textDark)),
                  const SizedBox(height: 4),
                  const Text('Importe ilustrativo · moneda por definir', style: TextStyle(color: AppTheme.textGrey, fontSize: 12)),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            const Text('Historial', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 16),

            // Tarjeta Historial
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('Mensualidad', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      SizedBox(height: 4),
                      Text('Octubre 2026', style: TextStyle(color: AppTheme.textGrey, fontSize: 14)),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text('Pagado', style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold)),
                  )
                ],
              ),
            ),

            const SizedBox(height: 48),
            ElevatedButton(
              onPressed: () {},
              child: const Text('Continuar al resumen'),
            ),
          ],
        ),
      ),
      // Bottom Navigation Bar simulada
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: AppTheme.primaryPurple,
        unselectedItemColor: AppTheme.textGrey,
        currentIndex: 2, // Pagos seleccionado
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
          BottomNavigationBarItem(icon: Icon(Icons.fact_check), label: 'Asistencia'),
          BottomNavigationBarItem(icon: Icon(Icons.payment), label: 'Pagos'),
        ],
      ),
    );
  }
}
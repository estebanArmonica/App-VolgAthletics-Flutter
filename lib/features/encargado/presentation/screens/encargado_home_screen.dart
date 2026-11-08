import 'package:flutter/material.dart';
import '../../../../core/config/app_theme.dart';

class EncargadoHomeScreen extends StatelessWidget {
  const EncargadoHomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('CM Encargado de sucursal', style: TextStyle(fontSize: 12, color: AppTheme.textGrey)),
            Text('Sucursal Centro', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          CircleAvatar(
            backgroundColor: AppTheme.primaryPurple.withOpacity(0.1),
            child: const Icon(Icons.person, color: AppTheme.primaryPurple),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Viernes 6 de noviembre', style: TextStyle(color: AppTheme.textGrey)),
            const SizedBox(height: 24),
            
            // Fila de Tarjetas (Horizontal Scroll)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildStatCard(
                    title: 'Clases hoy',
                    value: '4',
                    isPrimary: true,
                  ),
                  const SizedBox(width: 16),
                  _buildStatCard(
                    title: 'Pagos pendientes',
                    value: '7',
                    isPrimary: false,
                  ),
                  const SizedBox(width: 16),
                  _buildStatCard(
                    title: 'Reservas',
                    value: '2',
                    isPrimary: false,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Próximas clases', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                TextButton(
                  onPressed: () {},
                  child: const Text('Ver agenda', style: TextStyle(color: AppTheme.accentOrange)),
                )
              ],
            ),
            const SizedBox(height: 16),
            
            // Tarjeta de próxima clase
            _buildClaseCard(
              timeStart: '17:30',
              timeEnd: '19:00',
              title: 'Fútbol Sub-12',
              subtitle: 'Nicolás Rojas · Cancha 2',
              status: 'Programada',
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        backgroundColor: AppTheme.primaryPurple,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Programar clase', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildStatCard({required String title, required String value, required bool isPrimary}) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isPrimary ? AppTheme.primaryPurple : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          if (!isPrimary) BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: isPrimary ? Colors.white : AppTheme.accentOrange,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              color: isPrimary ? Colors.white70 : AppTheme.textGrey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClaseCard({
    required String timeStart,
    required String timeEnd,
    required String title,
    required String subtitle,
    required String status,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [
          // Bloque de hora
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(
              color: AppTheme.accentOrange,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Text(timeStart, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                Text(timeEnd, style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Detalles
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(color: AppTheme.textGrey, fontSize: 14)),
              ],
            ),
          ),
          // Estado
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.accentOrange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.access_time, size: 14, color: AppTheme.accentOrange),
                const SizedBox(width: 4),
                Text(status, style: const TextStyle(color: AppTheme.accentOrange, fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
          )
        ],
      ),
    );
  }
}
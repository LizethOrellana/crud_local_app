import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Agenda Local'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _MenuCard(
              icon: Icons.event,
              color: Colors.indigo,
              title: 'Eventos',
              onTap: () => Navigator.pushNamed(context, '/'),
            ),
            _MenuCard(
              icon: Icons.category,
              color: Colors.green,
              title: 'Categorías',
              onTap: () => Navigator.pushNamed(context, '/categories'),
            ),
            _MenuCard(
              icon: Icons.notifications,
              color: Colors.orange,
              title: 'Recordatorios',
              onTap: () => Navigator.pushNamed(context, '/reminders'),
            ),
            _MenuCard(
              icon: Icons.note,
              color: Colors.purple,
              title: 'Notas',
              onTap: () => Navigator.pushNamed(context, '/notes'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final VoidCallback onTap;

  const _MenuCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 48, color: color),
              const SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

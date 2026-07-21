import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  final String user;
  final int favoritesCount;
  final int visitedCount;
  final int? ecoPointsOverride; // viene del backend cuando está disponible
  final VoidCallback onLogout;

  const ProfileScreen({
    super.key,
    required this.user,
    required this.favoritesCount,
    required this.visitedCount,
    required this.onLogout,
    this.ecoPointsOverride,
  });

  @override
  Widget build(BuildContext context) {
    final ecoPoints = ecoPointsOverride ?? (visitedCount * 15 + favoritesCount * 5);
    final medals = [
      {'label': 'Explorador Novato', 'earned': visitedCount >= 1},
      {'label': 'Guardián del Agua', 'earned': favoritesCount >= 2},
      {'label': 'Eco Viajero', 'earned': visitedCount >= 3},
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFF3F4F6))),
          child: Column(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(color: Color(0xFFCCFBF1), shape: BoxShape.circle),
                child: const Icon(Icons.person, color: Color(0xFF0D9488), size: 32),
              ),
              const SizedBox(height: 10),
              Text(user, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.emoji_events, size: 16, color: Color(0xFF059669)),
                  const SizedBox(width: 4),
                  Text('$ecoPoints Eco-Puntos', style: const TextStyle(color: Color(0xFF059669), fontWeight: FontWeight.w600, fontSize: 13)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _StatCard(value: favoritesCount, label: 'Rutas guardadas', color: const Color(0xFF0D9488))),
            const SizedBox(width: 12),
            Expanded(child: _StatCard(value: visitedCount, label: 'Cenotes visitados', color: const Color(0xFF059669))),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFF3F4F6))),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Medallas', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 10),
              ...medals.map((m) {
                final earned = m['earned'] as bool;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(color: earned ? const Color(0xFFD1FAE5) : const Color(0xFFF9FAFB), shape: BoxShape.circle),
                        child: Icon(Icons.emoji_events, size: 16, color: earned ? const Color(0xFF059669) : const Color(0xFFD1D5DB)),
                      ),
                      const SizedBox(width: 12),
                      Text(m['label'] as String,
                          style: TextStyle(fontSize: 13, color: earned ? const Color(0xFF374151) : const Color(0xFFD1D5DB), fontWeight: earned ? FontWeight.w600 : FontWeight.normal)),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: onLogout,
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFEF4444),
              side: const BorderSide(color: Color(0xFFFECACA)),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            icon: const Icon(Icons.logout, size: 16),
            label: const Text('Cerrar sesión', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final int value;
  final String label;
  final Color color;
  const _StatCard({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFF3F4F6))),
      child: Column(
        children: [
          Text('$value', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        ],
      ),
    );
  }
}

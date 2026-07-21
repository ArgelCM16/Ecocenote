import 'package:flutter/material.dart';
import '../models/cenote.dart';

class RoutesScreen extends StatelessWidget {
  final List<Cenote> favorites;
  final ValueChanged<Cenote> onRemove;
  final ValueChanged<Cenote> goToGPS;

  const RoutesScreen({
    super.key,
    required this.favorites,
    required this.onRemove,
    required this.goToGPS,
  });

  @override
  Widget build(BuildContext context) {
    if (favorites.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.map_outlined, size: 32, color: Color(0xFFE5E7EB)),
            SizedBox(height: 8),
            Text('Aún no guardas ningún cenote favorito.', style: TextStyle(fontSize: 13, color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: favorites.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final c = favorites[index];
        return Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFF3F4F6)),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(c.img, width: 54, height: 54, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(width: 54, height: 54, color: const Color(0xFFF3F4F6))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    Text('${c.distanceKm} km · ${c.type}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => goToGPS(c),
                icon: const Icon(Icons.navigation, size: 18, color: Color(0xFF0D9488)),
                style: IconButton.styleFrom(backgroundColor: const Color(0xFFF0FDFA)),
              ),
              const SizedBox(width: 4),
              IconButton(
                onPressed: () => onRemove(c),
                icon: const Icon(Icons.delete_outline, size: 18, color: Color(0xFFF43F5E)),
                style: IconButton.styleFrom(backgroundColor: const Color(0xFFFEF2F2)),
              ),
            ],
          ),
        );
      },
    );
  }
}

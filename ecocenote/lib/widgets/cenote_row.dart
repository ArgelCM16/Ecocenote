import 'package:flutter/material.dart';
import '../models/cenote.dart';
import 'common_widgets.dart';

class CenoteRow extends StatelessWidget {
  final Cenote cenote;
  final VoidCallback onSelect;
  final bool isFavorite;
  final ValueChanged<Cenote>? onToggleFavorite;

  const CenoteRow({
    super.key,
    required this.cenote,
    required this.onSelect,
    required this.isFavorite,
    this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onSelect,
      borderRadius: BorderRadius.circular(16),
      child: Container(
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
              child: Image.network(
                cenote.img,
                width: 60,
                height: 60,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 60,
                  height: 60,
                  color: const Color(0xFFF3F4F6),
                  child: const Icon(Icons.water, color: Colors.grey),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cenote.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF1F2937)),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      TypeBadge(type: cenote.type),
                      Text('${cenote.distanceKm} km', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                      if (cenote.kidsFriendly) const Icon(Icons.child_care, size: 14, color: Color(0xFF34D399)),
                      if (cenote.restaurant) const Icon(Icons.restaurant, size: 14, color: Color(0xFF34D399)),
                    ],
                  ),
                ],
              ),
            ),
            if (onToggleFavorite != null)
              IconButton(
                onPressed: () => onToggleFavorite!(cenote),
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? const Color(0xFFF43F5E) : const Color(0xFFD1D5DB),
                  size: 20,
                ),
              ),
            const Icon(Icons.chevron_right, color: Color(0xFFD1D5DB)),
          ],
        ),
      ),
    );
  }
}

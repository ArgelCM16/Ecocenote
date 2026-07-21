import 'package:flutter/material.dart';
import '../models/cenote.dart';
import '../widgets/cenote_row.dart';
import '../widgets/common_widgets.dart';

class ExploreScreen extends StatefulWidget {
  final List<Cenote> cenotes;
  final bool isLoading;
  final String? error;
  final VoidCallback onRetry;
  final List<Cenote> favorites;
  final ValueChanged<Cenote> onToggleFavorite;
  final ValueChanged<Cenote> onSelect;

  const ExploreScreen({
    super.key,
    required this.cenotes,
    required this.isLoading,
    required this.error,
    required this.onRetry,
    required this.favorites,
    required this.onToggleFavorite,
    required this.onSelect,
  });

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading) return const AppSpinner(label: 'Cargando catálogo de cenotes...');
    if (widget.error != null) {
      return Padding(
        padding: const EdgeInsets.only(top: 24),
        child: ErrorBanner(message: widget.error!, onRetry: widget.onRetry),
      );
    }

    final filtered = widget.cenotes
        .where((c) => c.name.toLowerCase().contains(query.toLowerCase()))
        .toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(color: const Color(0xFFF9FAFB), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFF3F4F6))),
            child: Row(
              children: [
                const Icon(Icons.search, size: 18, color: Colors.grey),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Buscar por nombre...',
                      border: InputBorder.none,
                      filled: false,
                      isDense: true,
                    ),
                    onChanged: (v) => setState(() => query = v),
                  ),
                ),
                if (query.isNotEmpty)
                  GestureDetector(
                    onTap: () => setState(() => query = ''),
                    child: const Icon(Icons.close, size: 16, color: Colors.grey),
                  ),
              ],
            ),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Text('No hay resultados para "$query"', style: const TextStyle(fontSize: 13, color: Colors.grey)),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final c = filtered[index];
                    return CenoteRow(
                      cenote: c,
                      onSelect: () => widget.onSelect(c),
                      isFavorite: widget.favorites.any((f) => f.id == c.id),
                      onToggleFavorite: widget.onToggleFavorite,
                    );
                  },
                ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import '../models/cenote.dart';
import '../utils/ipo_algorithm.dart';
import '../widgets/common_widgets.dart';
import '../widgets/congestion_gauge.dart';

class HomeScreen extends StatefulWidget {
  final List<Cenote> cenotes;
  final bool isLoading;
  final String? error;
  final VoidCallback onRetry;
  final List<Cenote> favorites;
  final ValueChanged<Cenote> onToggleFavorite;
  final ValueChanged<Cenote> goToGPS;

  const HomeScreen({
    super.key,
    required this.cenotes,
    required this.isLoading,
    required this.error,
    required this.onRetry,
    required this.favorites,
    required this.onToggleFavorite,
    required this.goToGPS,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Filters filters = Filters();
  final _distanceController = TextEditingController(text: '20');

  bool searching = false;
  bool searched = false;
  IpoResult result = const IpoResult();

  Future<void> _runSearch() async {
    setState(() => searching = true);
    await Future.delayed(const Duration(milliseconds: 600)); // simula procesamiento
    final r = runIpoAlgorithm(widget.cenotes, filters);
    setState(() {
      result = r;
      searched = true;
      searching = false;
    });
  }

  void _resetFilters() {
    setState(() {
      filters = Filters();
      _distanceController.text = '20';
      searched = false;
      result = const IpoResult();
    });
  }

  @override
  void dispose() {
    _distanceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading) return const AppSpinner(label: 'Cargando cenotes cercanos...');
    if (widget.error != null) {
      return Padding(
        padding: const EdgeInsets.only(top: 24),
        child: ErrorBanner(message: widget.error!, onRetry: widget.onRetry),
      );
    }

    final isFav = result.winner != null && widget.favorites.any((f) => f.id == result.winner!.id);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        const Text('Encuentra tu cenote', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1F2937))),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFF3F4F6)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Distancia máxima (km)', style: TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextField(
                controller: _distanceController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
                onChanged: (v) => filters.maxDistance = sanitizeNumberInput(v, filters.maxDistance),
              ),
              const SizedBox(height: 14),
              const Text('Tipo de cenote', style: TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Row(
                children: ['all', 'Abierto', 'Caverna'].map((t) {
                  final active = filters.type == t;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: OutlinedButton(
                        onPressed: () => setState(() => filters = filters.copyWith(type: t)),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: active ? const Color(0xFF0D9488) : const Color(0xFFF9FAFB),
                          foregroundColor: active ? Colors.white : const Color(0xFF6B7280),
                          side: BorderSide(color: active ? const Color(0xFF0D9488) : const Color(0xFFF3F4F6)),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        child: Text(t == 'all' ? 'Todos' : t, style: const TextStyle(fontSize: 12)),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              const Text('Actividad', style: TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: activityOptions.map((a) {
                  final active = filters.activity == a;
                  return ChoiceChip(
                    label: Text(a, style: const TextStyle(fontSize: 12)),
                    selected: active,
                    onSelected: (_) => setState(() => filters = filters.copyWith(activity: a)),
                    selectedColor: const Color(0xFF059669),
                    labelStyle: TextStyle(color: active ? Colors.white : const Color(0xFF6B7280)),
                    backgroundColor: const Color(0xFFF9FAFB),
                    shape: const StadiumBorder(side: BorderSide(color: Color(0xFFF3F4F6))),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: CheckboxListTile(
                      value: filters.kidsFriendly,
                      onChanged: (v) => setState(() => filters = filters.copyWith(kidsFriendly: v ?? false)),
                      title: const Text('Apto para niños', style: TextStyle(fontSize: 12)),
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      activeColor: const Color(0xFF0D9488),
                    ),
                  ),
                ],
              ),
              CheckboxListTile(
                value: filters.restaurant,
                onChanged: (v) => setState(() => filters = filters.copyWith(restaurant: v ?? false)),
                title: const Text('Con restaurante', style: TextStyle(fontSize: 12)),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                dense: true,
                activeColor: const Color(0xFF0D9488),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _runSearch,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0D9488),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.search, size: 18),
                  label: const Text('Buscar cenote ideal', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (searching) const AppSpinner(label: 'Calculando el cenote menos concurrido...'),
        if (!searching && searched && result.winner == null) EmptyStateView(onReset: _resetFilters),
        if (!searching && result.winner != null) _WinnerCard(
          cenote: result.winner!,
          predictedCapacity: result.predictedCapacity!,
          isFavorite: isFav,
          onToggleFavorite: widget.onToggleFavorite,
          onGoToGPS: widget.goToGPS,
        ),
      ],
    );
  }
}

class _WinnerCard extends StatelessWidget {
  final Cenote cenote;
  final int predictedCapacity;
  final bool isFavorite;
  final ValueChanged<Cenote> onToggleFavorite;
  final ValueChanged<Cenote> onGoToGPS;

  const _WinnerCard({
    required this.cenote,
    required this.predictedCapacity,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onGoToGPS,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD1FAE5)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.network(cenote.img, height: 140, width: double.infinity, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(height: 140, color: const Color(0xFFF3F4F6))),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(cenote.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          const SizedBox(height: 4),
                          Row(children: [
                            TypeBadge(type: cenote.type),
                            const SizedBox(width: 8),
                            Text('${cenote.distanceKm} km · ${cenote.activity}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                          ]),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => onToggleFavorite(cenote),
                      icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: isFavorite ? const Color(0xFFF43F5E) : const Color(0xFFE5E7EB)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                CongestionGauge(capacity: predictedCapacity),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: const Color(0xFFECFDF5), borderRadius: BorderRadius.circular(12)),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.flag, size: 16, color: Color(0xFF10B981)),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '¡Gracias por ayudar a evitar puntos turísticos sobrecontaminados!',
                          style: TextStyle(fontSize: 11, color: Color(0xFF047857)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => onToggleFavorite(cenote),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: const Color(0xFFF9FAFB),
                          foregroundColor: const Color(0xFF4B5563),
                          side: BorderSide.none,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        icon: const Icon(Icons.favorite_border, size: 16),
                        label: Text(isFavorite ? 'Guardado' : 'Favoritos', style: const TextStyle(fontSize: 12)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => onGoToGPS(cenote),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0D9488),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        icon: const Icon(Icons.navigation, size: 16),
                        label: const Text('Ir al cenote', style: TextStyle(fontSize: 12)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

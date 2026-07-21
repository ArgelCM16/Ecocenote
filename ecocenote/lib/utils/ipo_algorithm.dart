import 'package:flutter/material.dart';
import '../models/cenote.dart';

const List<String> activityOptions = ['Cualquiera', 'Nado', 'Snorkel', 'Buceo', 'Rappel'];

class Filters {
  double maxDistance;
  String type; // 'all' | 'Abierto' | 'Caverna'
  bool kidsFriendly;
  bool restaurant;
  String activity;

  Filters({
    this.maxDistance = 20,
    this.type = 'all',
    this.kidsFriendly = false,
    this.restaurant = false,
    this.activity = 'Cualquiera',
  });

  Filters copyWith({
    double? maxDistance,
    String? type,
    bool? kidsFriendly,
    bool? restaurant,
    String? activity,
  }) {
    return Filters(
      maxDistance: maxDistance ?? this.maxDistance,
      type: type ?? this.type,
      kidsFriendly: kidsFriendly ?? this.kidsFriendly,
      restaurant: restaurant ?? this.restaurant,
      activity: activity ?? this.activity,
    );
  }
}

class IpoResult {
  final Cenote? winner;
  final int? predictedCapacity;
  const IpoResult({this.winner, this.predictedCapacity});
}

/// ============================================================================
/// ALGORITMO IPO
/// Input: filtros del usuario + lista de cenotes desde la API
/// Process: filtra por coincidencia EXACTA, calcula predicted_capacity
/// Output: el cenote elegible con la menor predicted_capacity
/// ============================================================================
IpoResult runIpoAlgorithm(List<Cenote> cenotes, Filters filters) {
  final eligible = cenotes.where((c) {
    if (c.distanceKm > filters.maxDistance) return false;
    if (filters.type != 'all' && c.type != filters.type) return false;
    if (filters.kidsFriendly && !c.kidsFriendly) return false;
    if (filters.restaurant && !c.restaurant) return false;
    if (filters.activity != 'Cualquiera' && c.activity != filters.activity) return false;
    return true;
  }).toList();

  if (eligible.isEmpty) return const IpoResult();

  Cenote winner = eligible.first;
  int winnerCapacity = (winner.historyVisit * 1.2).round();

  for (final c in eligible.skip(1)) {
    final capacity = (c.historyVisit * 1.2).round();
    if (capacity < winnerCapacity) {
      winner = c;
      winnerCapacity = capacity;
    }
  }

  return IpoResult(winner: winner, predictedCapacity: winnerCapacity);
}

/// Sanitiza una entrada numérica de texto: devuelve [fallback] si no es válida.
double sanitizeNumberInput(String value, double fallback) {
  if (value.trim().isEmpty) return fallback;
  final cleaned = value.replaceAll(RegExp(r'[^0-9.]'), '');
  final parsed = double.tryParse(cleaned);
  return parsed ?? fallback;
}

class CongestionLevel {
  final String label;
  final Color color;
  final double ratio; // 0..1, qué tan lleno se ve el gauge
  const CongestionLevel(this.label, this.color, this.ratio);
}

CongestionLevel congestionLevel(int capacity) {
  if (capacity < 100) return const CongestionLevel('Baja', Color(0xFF0D9488), 0.28);
  if (capacity < 250) return const CongestionLevel('Media', Color(0xFFD97706), 0.6);
  return const CongestionLevel('Alta', Color(0xFFDC2626), 0.92);
}

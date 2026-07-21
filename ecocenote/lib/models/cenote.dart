// Modelo de datos esperado desde la API para cada cenote.
class Cenote {
  final String id;
  final String name;
  final int distanceKm;
  final String type; // 'Abierto' | 'Caverna'
  final int historyVisit;
  final bool kidsFriendly;
  final bool restaurant;
  final String activity;
  final bool recommended;
  final String img;

  const Cenote({
    required this.id,
    required this.name,
    required this.distanceKm,
    required this.type,
    required this.historyVisit,
    required this.kidsFriendly,
    required this.restaurant,
    required this.activity,
    required this.recommended,
    required this.img,
  });

  factory Cenote.fromJson(Map<String, dynamic> json) {
    return Cenote(
      id: json['_id'] as String,
      name: json['name'] as String,
      distanceKm: (json['distance_km'] as num).toInt(),
      type: json['type'] as String,
      historyVisit: (json['history_visit'] as num).toInt(),
      kidsFriendly: json['kidsFriendly'] as bool? ?? false,
      restaurant: json['restaurant'] as bool? ?? false,
      activity: json['activity'] as String? ?? 'Cualquiera',
      recommended: json['recommended'] as bool? ?? false,
      img: json['img'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'name': name,
        'distance_km': distanceKm,
        'type': type,
        'history_visit': historyVisit,
        'kidsFriendly': kidsFriendly,
        'restaurant': restaurant,
        'activity': activity,
        'recommended': recommended,
        'img': img,
      };
}

// Datos de demostración usados SOLO como respaldo cuando la API real
// (Firebase Firestore / MongoDB Atlas / Supabase) no está disponible.
final List<Cenote> demoCenotes = [
  const Cenote(
    id: 'cn-01',
    name: 'Cenote Azul Profundo',
    distanceKm: 8,
    type: 'Abierto',
    historyVisit: 320,
    kidsFriendly: true,
    restaurant: true,
    activity: 'Nado',
    recommended: true,
    img: 'https://images.unsplash.com/photo-1544552866-d3ed42536cfd?w=600',
  ),
  const Cenote(
    id: 'cn-02',
    name: 'Caverna del Silencio',
    distanceKm: 15,
    type: 'Caverna',
    historyVisit: 90,
    kidsFriendly: false,
    restaurant: false,
    activity: 'Buceo',
    recommended: true,
    img: 'https://images.unsplash.com/photo-1602002418082-a4443e081dd1?w=600',
  ),
  const Cenote(
    id: 'cn-03',
    name: 'Cenote Raíz Sagrada',
    distanceKm: 5,
    type: 'Abierto',
    historyVisit: 410,
    kidsFriendly: true,
    restaurant: true,
    activity: 'Snorkel',
    recommended: false,
    img: 'https://images.unsplash.com/photo-1559825481-12a05cc00344?w=600',
  ),
  const Cenote(
    id: 'cn-04',
    name: 'Gruta Esmeralda',
    distanceKm: 22,
    type: 'Caverna',
    historyVisit: 60,
    kidsFriendly: false,
    restaurant: false,
    activity: 'Rappel',
    recommended: true,
    img: 'https://images.unsplash.com/photo-1516815231560-8f41ec531527?w=600',
  ),
  const Cenote(
    id: 'cn-05',
    name: 'Cenote Luz del Alba',
    distanceKm: 12,
    type: 'Abierto',
    historyVisit: 150,
    kidsFriendly: true,
    restaurant: false,
    activity: 'Nado',
    recommended: false,
    img: 'https://images.unsplash.com/photo-1580537659466-0a9bfa916a54?w=600',
  ),
  const Cenote(
    id: 'cn-06',
    name: 'Caverna Jaguar Blanco',
    distanceKm: 30,
    type: 'Caverna',
    historyVisit: 40,
    kidsFriendly: false,
    restaurant: true,
    activity: 'Buceo',
    recommended: false,
    img: 'https://images.unsplash.com/photo-1590055531615-f16d36ffe8ec?w=600',
  ),
  const Cenote(
    id: 'cn-07',
    name: 'Cenote Flor de Ceiba',
    distanceKm: 3,
    type: 'Abierto',
    historyVisit: 260,
    kidsFriendly: true,
    restaurant: true,
    activity: 'Snorkel',
    recommended: true,
    img: 'https://images.unsplash.com/photo-1544551763-46a013bb70d5?w=600',
  ),
  const Cenote(
    id: 'cn-08',
    name: 'Gruta del Eco',
    distanceKm: 18,
    type: 'Caverna',
    historyVisit: 75,
    kidsFriendly: true,
    restaurant: false,
    activity: 'Rappel',
    recommended: false,
    img: 'https://images.unsplash.com/photo-1518709268805-4e9042af2176?w=600',
  ),
];

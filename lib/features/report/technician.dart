class Technician {
  final String name;
  final String specialty;
  final double rating;
  final int reviews;
  final double distanceKm;
  final int etaMinutes;
  final bool bestMatch;

  const Technician({
    required this.name,
    required this.specialty,
    required this.rating,
    required this.reviews,
    required this.distanceKm,
    required this.etaMinutes,
    this.bestMatch = false,
  });
}

/// Placeholder suggestions until a real matching service exists.
const kNearbyTechnicians = [
  Technician(
    name: 'أحمد المنصور',
    specialty: 'سباك كشف تسريبات معتمد',
    rating: 4.9,
    reviews: 128,
    distanceKm: 1.2,
    etaMinutes: 15,
    bestMatch: true,
  ),
  Technician(
    name: 'أحمد المنصور',
    specialty: 'سباك كشف تسريبات معتمد',
    rating: 4.9,
    reviews: 128,
    distanceKm: 1.2,
    etaMinutes: 15,
  ),
  Technician(
    name: 'أحمد المنصور',
    specialty: 'سباك كشف تسريبات معتمد',
    rating: 4.9,
    reviews: 128,
    distanceKm: 1.2,
    etaMinutes: 15,
  ),
];

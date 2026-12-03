/// Availability shown as a badge on a technician card.
class Availability {
  /// `null` means available right now; otherwise minutes until arrival.
  final int? minutes;
  const Availability.now() : minutes = null;
  const Availability.inMinutes(int this.minutes);

  bool get isNow => minutes == null;
  String get label => isNow ? 'متاح الآن' : 'خلال $minutes د';
}

class ServiceItem {
  final String name, description;
  final int price;
  const ServiceItem(this.name, this.description, this.price);
}

class CustomerReview {
  final String author, text;
  final double rating;
  const CustomerReview(this.author, this.rating, this.text);
}

class TechnicianProfile {
  final String name;
  final String trade; // e.g. تكييف
  final String title; // e.g. فني تكييف وتبريد
  final double rating;
  final int reviewCount;
  final int years;
  final double distanceKm;
  final Availability availability;
  final String bio;
  final List<String> skills;
  final List<ServiceItem> services;
  final List<CustomerReview> reviews;
  final int inspectionFee;

  const TechnicianProfile({
    required this.name,
    required this.trade,
    required this.title,
    required this.rating,
    required this.reviewCount,
    required this.years,
    required this.distanceKm,
    required this.availability,
    required this.bio,
    required this.skills,
    required this.services,
    required this.reviews,
    required this.inspectionFee,
  });
}

const kTradeFilters = ['الكل', 'تكييف', 'سباكة', 'كهرباء', 'إلكترونيات'];

const _acBio =
    'متخصص في صيانة أجهزة التكييف المركزي والسبليت، كشف التسريبات، وتعبئة الفريون مع ضمان 90 يوماً على جميع أعمال الصيانة.';

const _acServices = [
  ServiceItem('فحص وتشخيص العطل', 'تخصم من التكلفة عند الموافقة على الإصلاح', 75),
  ServiceItem('تنظيف وصيانة دورية', 'غسيل الوحدة الداخلية والخارجية', 150),
  ServiceItem('تعبئة فريون وإصلاح', 'شامل فحص الضغط والتأكد من عدم التسريب', 220),
];

const _reviews = [
  CustomerReview('سارة الشهري', 5.0,
      'دقيق في الموعد وأصلح عطل التكييف بسرعة ونظافة تامة. أنصح بالتعامل معه.'),
  CustomerReview('سارة الشهري', 5.0,
      'دقيق في الموعد وأصلح عطل التكييف بسرعة ونظافة تامة. أنصح بالتعامل معه.'),
];

/// Placeholder directory until a real search API exists. The first four
/// entries mirror the design; the rest only make the trade filters usable.
const kDemoTechnicians = [
  TechnicianProfile(
    name: 'خالد العتيبي',
    trade: 'تكييف',
    title: 'فني تكييف وتبريد',
    rating: 4.9,
    reviewCount: 128,
    years: 7,
    distanceKm: 1.4,
    availability: Availability.now(),
    bio: _acBio,
    skills: ['تكييف سبليت', 'تكييف مركزي', 'كشف تسربات', 'تعبئة فريون'],
    services: _acServices,
    reviews: _reviews,
    inspectionFee: 75,
  ),
  TechnicianProfile(
    name: 'خالد العتيبي',
    trade: 'تكييف',
    title: 'فني تكييف وتبريد',
    rating: 4.9,
    reviewCount: 128,
    years: 7,
    distanceKm: 1.4,
    availability: Availability.now(),
    bio: _acBio,
    skills: ['تكييف سبليت', 'تكييف مركزي', 'كشف تسربات', 'تعبئة فريون'],
    services: _acServices,
    reviews: _reviews,
    inspectionFee: 75,
  ),
  TechnicianProfile(
    name: 'خالد العتيبي',
    trade: 'تكييف',
    title: 'فني تكييف وتبريد',
    rating: 4.9,
    reviewCount: 128,
    years: 7,
    distanceKm: 1.4,
    availability: Availability.inMinutes(20),
    bio: _acBio,
    skills: ['تكييف سبليت', 'تكييف مركزي', 'كشف تسربات', 'تعبئة فريون'],
    services: _acServices,
    reviews: _reviews,
    inspectionFee: 75,
  ),
  TechnicianProfile(
    name: 'خالد العتيبي',
    trade: 'تكييف',
    title: 'فني تكييف وتبريد',
    rating: 4.9,
    reviewCount: 128,
    years: 7,
    distanceKm: 1.4,
    availability: Availability.inMinutes(20),
    bio: _acBio,
    skills: ['تكييف سبليت', 'تكييف مركزي', 'كشف تسربات', 'تعبئة فريون'],
    services: _acServices,
    reviews: _reviews,
    inspectionFee: 75,
  ),
  TechnicianProfile(
    name: 'أحمد المنصور',
    trade: 'سباكة',
    title: 'سباك كشف تسريبات معتمد',
    rating: 4.9,
    reviewCount: 128,
    years: 7,
    distanceKm: 1.2,
    availability: Availability.inMinutes(15),
    bio: 'سباك معتمد متخصص في كشف التسريبات الخفية وإصلاح المواسير الداخلية.',
    skills: ['كشف تسربات', 'إصلاح مواسير', 'تركيب محابس'],
    services: _acServices,
    reviews: _reviews,
    inspectionFee: 75,
  ),
];

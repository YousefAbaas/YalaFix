// Mock data for the UI. Replace with the Django/OpenAPI client when ready.

class ServiceItem {
  final String title, price;
  const ServiceItem(this.title, this.price);
}

class ReviewItem {
  final String author, text;
  final double rating;
  const ReviewItem(this.author, this.rating, this.text);
}

class Technician {
  final String id, name, specialty, category, bio, eta;
  final double rating, km;
  final int reviews, years;
  final bool availableNow;
  final List<String> tags;
  final List<ServiceItem> services;
  final List<ReviewItem> reviewList;
  const Technician({
    required this.id,
    required this.name,
    required this.specialty,
    required this.category,
    required this.bio,
    required this.eta,
    required this.rating,
    required this.km,
    required this.reviews,
    required this.years,
    required this.availableNow,
    required this.tags,
    required this.services,
    required this.reviewList,
  });
}

const _reviews = [
  ReviewItem(
    'سارة الشهري',
    5.0,
    'دقيق في المواعيد وعالج العطل بسرعة واحترافية عالية.',
  ),
  ReviewItem(
    'سارة الشهري',
    5.0,
    'دقيق في المواعيد وعالج العطل بسرعة واحترافية عالية.',
  ),
];

const kTechnicians = <Technician>[
  Technician(
    id: 'khaled',
    name: 'خالد العتيبي',
    specialty: 'فني تكييف وتبريد معتمد',
    category: 'تكييف',
    bio: 'متخصص في صيانة أجهزة التكييف المركزي والسبليت، كشف التسريبات، وتعبئة الفريون مع ضمان 90 يوماً على الخدمة.',
    eta: 'متاح الآن',
    rating: 4.9,
    km: 1.4,
    reviews: 128,
    years: 7,
    availableNow: true,
    tags: ['سبليت', 'مركزي', 'كشف تسريبات'],
    services: [
      ServiceItem('فحص وتشخيص العطل', '75 ر.س'),
      ServiceItem('تنظيف وصيانة دورية', '150 ر.س'),
      ServiceItem('تعبئة فريون وإصلاح', '220 ر.س'),
    ],
    reviewList: _reviews,
  ),
  Technician(
    id: 'ahmed',
    name: 'أحمد المنصور',
    specialty: 'سباك كشف تسريبات معتمد',
    category: 'سباكة',
    bio: 'خبرة واسعة في كشف تسريبات المياه بالأجهزة الحرارية وإصلاح الأنابيب الداخلية دون تكسير.',
    eta: 'متاح الآن',
    rating: 4.9,
    km: 1.2,
    reviews: 128,
    years: 9,
    availableNow: true,
    tags: ['كشف تسريبات', 'تمديدات', 'سخانات'],
    services: [
      ServiceItem('فحص وكشف التسريب', '75 ر.س'),
      ServiceItem('إصلاح أنبوب داخلي', '180 ر.س'),
      ServiceItem('تركيب وصيانة سخان', '200 ر.س'),
    ],
    reviewList: _reviews,
  ),
  Technician(
    id: 'saeed',
    name: 'سعيد الحداد',
    specialty: 'فني كهرباء منزلية',
    category: 'كهرباء',
    bio: 'صيانة اللوحات الكهربائية، تمديدات الإنارة، ومعالجة الأعطال الكهربائية مع إجراءات السلامة الكاملة.',
    eta: 'خلال 20 د',
    rating: 4.9,
    km: 1.4,
    reviews: 128,
    years: 6,
    availableNow: false,
    tags: ['لوحات', 'إنارة', 'قواطع'],
    services: [
      ServiceItem('فحص الأعطال الكهربائية', '75 ر.س'),
      ServiceItem('تبديل قواطع ولوحة', '160 ر.س'),
      ServiceItem('تمديد نقطة كهرباء', '120 ر.س'),
    ],
    reviewList: _reviews,
  ),
];

const kTechCategories = ['الكل', 'تكييف', 'سباكة', 'كهرباء', 'الإلكترونيات'];

class Conversation {
  final Technician tech;
  final String last, time;
  final bool unread;
  const Conversation(this.tech, this.last, this.time, this.unread);
}

const kConversations = <Conversation>[
  Conversation(
    _ahmed,
    'ممتاز جداً، سأتصل بك فور وصولي للبوابة.',
    '11:46 ص',
    true,
  ),
  Conversation(
    _ahmed,
    'ممتاز جداً، سأتصل بك فور وصولي للبوابة.',
    '11:46 ص',
    false,
  ),
  Conversation(
    _ahmed,
    'ممتاز جداً، سأتصل بك فور وصولي للبوابة.',
    '11:46 ص',
    false,
  ),
  Conversation(_ahmed, 'ممتاز جداً، سأتصل بك فور وصولي للبوابة.', 'أمس', false),
  Conversation(
    _ahmed,
    'ممتاز جداً، سأتصل بك فور وصولي للبوابة.',
    '14 نوفمبر',
    false,
  ),
];
const _ahmed = Technician(
  id: 'ahmed',
  name: 'أحمد المنصور',
  specialty: 'سباك كشف تسريبات معتمد',
  category: 'سباكة',
  bio: '',
  eta: 'متاح الآن',
  rating: 4.9,
  km: 1.2,
  reviews: 128,
  years: 9,
  availableNow: true,
  tags: [],
  services: [],
  reviewList: [],
);

// ---- AI assistant -------------------------------------------------------

enum Severity { simple, complex, danger }

class Diagnosis {
  final Severity severity;
  final String heading, note;
  final List<String> steps;
  const Diagnosis(this.severity, this.heading, this.steps, this.note);
}

/// Keyword-based stand-in for the real diagnosis endpoint.
Diagnosis mockDiagnose(String text) {
  if (RegExp('شرار|حريق|غاز|دخان|صعق|تماس|رائحة').hasMatch(text)) {
    return const Diagnosis(
      Severity.danger,
      'تعليمات الأمان العاجلة (ممنوع التدخل الذاتي):',
      [
        'الابتعاد فوراً عن لوحة القواطع أو الاقتراب منها وتجنب لمس القواطع.',
        'فصل القاطع الكهربائي الرئيسي إن كان لديك قاطع عداد آمن، وإلا اتصل بأقرب شخص مؤهل.',
        'عدم استخدام الماء نهائياً: يمنع سكب الماء أو استخدام طفاية غير مخصصة للكهرباء.',
      ],
      'تحذير شديد الأهمية: إياك منعاً باتاً لمس اللوحة أو الأسلاك، وانتظر وصول فني الطوارئ أو الدفاع المدني.',
    );
  }
  if (RegExp('تسريب|تسرب|ماسورة|مكيف|سخان|ثلاج|انسداد').hasMatch(text)) {
    return const Diagnosis(
      Severity.complex,
      'توصيات السلامة والخطوات الوقائية:',
      [
        'إغلاق المحبس الرئيسي فوراً لوقف تدفق المياه داخل الجدران.',
        'تجنب تشغيل الكهرباء أو لمس القواطع والمقابس المجاورة للمكان الرطب.',
        'التقاط صورة واضحة للتسريب لإرفاقها مباشرة في التقرير للفني المختص.',
      ],
      'تنبيه: محاولة كسر السيراميك أو فك المواسير الداخلية دون معدات خاصة قد تفاقم الضرر وتسبب التماساً كهربائياً.',
    );
  }
  return const Diagnosis(Severity.simple, 'جرّب الخطوات التالية:', [
    'سكّر المحبس الفرعي أسفل الحنفية لوقف تدفق المياه مؤقتاً.',
    'فك المقبض بحذر وافحص حلقة الوردة المطاطية (الجوان).',
    'بدّلها إذا كانت متآكلة بمقاس مطابق، ثم أعد تركيب المقبض وشغّل المحبس للتجربة.',
  ], 'تحتاج مفتاح إنجليزي ومفك عادي لتنفيذ ذلك بسهولة.');
}

class HistoryGroup {
  final String title;
  final List<List<String>> items; // [title, time]
  const HistoryGroup(this.title, this.items);
}

const kHistory = <HistoryGroup>[
  HistoryGroup('اليوم', [
    ['تصليح حنفية', '12:40'],
    ['تصليح حنفية', '09:15'],
  ]),
  HistoryGroup('أمس', [
    ['تصليح حنفية', 'أمس'],
    ['تصليح حنفية', 'أمس'],
  ]),
  HistoryGroup('الأسبوع الماضي', [
    ['تصليح حنفية', '22/11'],
    ['تصليح حنفية', '22/11'],
  ]),
];

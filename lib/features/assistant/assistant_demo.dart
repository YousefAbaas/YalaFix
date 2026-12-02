import 'assistant_models.dart';

/// Local stand-in for the AI backend. Replace [classifyComplaint] and
/// [adviceFor] with a real service call when the API is available.
Severity classifyComplaint(String text) {
  const danger = ['شرار', 'حريق', 'دخان', 'صعق', 'ماس كهربائي', 'رائحة غاز'];
  const moderate = ['تسريب', 'تسرب', 'مياه', 'ماء', 'تنقط', 'تنقّط', 'رطوبة'];
  if (danger.any(text.contains)) return Severity.danger;
  if (moderate.any(text.contains)) return Severity.moderate;
  return Severity.safe;
}

Advice adviceFor(Severity severity) => switch (severity) {
  Severity.safe => const Advice(
    severity: Severity.safe,
    assessment: 'بسيط وآمن للإصلاح الذاتي',
    title: 'جرّب هالخطوات التالية:',
    steps: [
      AdviceStep('سكّر المحبس الفرعي', 'أسفل المغسلة لوقف تدفق المياه مؤقتاً.'),
      AdviceStep('فكّ المقبض', 'بحذر وافحص حالة الوردة المطاطية (الجوان).'),
      AdviceStep(
        'بدّلها إذا كانت متآكلة',
        'بمقاس مطابق، ثم أعد تركيب المقبض وشغّل المحبس للتجربة.',
      ),
    ],
    footnote: 'تحتاج مفتاح إنجليزي ومفك عادي لتنفيذ ذلك بسهولة.',
    ctaLabel: 'ما هي النتيجة بعد تطبيق الخطوات؟',
  ),
  Severity.moderate => const Advice(
    severity: Severity.moderate,
    assessment: 'معقّد - يتطلب فنياً مختصاً',
    title: 'توصيات السلامة والخطوات الوقائية:',
    steps: [
      AdviceStep(
        'إغلاق المحبس الرئيسي للمنزل',
        'فوراً لوقف تغلغل المياه داخل الجدران.',
      ),
      AdviceStep(
        'تجنب تشغيل الكهرباء',
        'أو لمس القواطع والمقابس المجاورة للمكان الرطب.',
      ),
      AdviceStep(
        'التقاط صورة واضحة للتسريب',
        'لمشاركتها فوراً في التقرير الفني المخصص للسباك.',
      ),
    ],
    warning: 'تنبيه: محاولة كسر السيراميك أو فك المواسير الداخلية دون معدات خاصة قد تُفاقم الضرر وتسبب التماساً كهربائياً.',
    ctaLabel: 'الخطوة الموصى بها:',
  ),
  Severity.danger => const Advice(
    severity: Severity.danger,
    assessment: 'خطر داهم — لا تتدخل يدوياً',
    title: 'تعليمات الأمان العاجلة (ممنوع التدخل الذاتي):',
    steps: [
      AdviceStep(
        'الابتعاد فوراً عن اللوحة:',
        'تجنب لمس القواطع أو الاقتراب منها لتفادي الصعق الكهربائي الشديد.',
      ),
      AdviceStep(
        'فصل القاطع الخارجي الآمن:',
        'إذا كان لديك قاطع عداد رئيسي خارجي بعيد وآمن، افصله، أو أخلِ المكان فوراً.',
      ),
      AdviceStep(
        'عدم استخدام الماء نهائياً:',
        'يُحظر سكب الماء؛ استخدم مطفأة غازية (CO2) جافة فقط إذا حدث لهب سطحي.',
      ),
    ],
    warning: 'تحذير شديد الأهمية: يُمنع منعاً باتاً فتح اللوحة أو لمس الأسلاك. انتظر وصول فني الطوارئ أو الدفاع المدني.',
    ctaLabel: 'الخطوة التالية الموصى بها:',
  ),
};

import 'package:flutter/material.dart';

import '../../motion/fade_slide_in.dart';
import '../../motion/motion.dart';
import '../../motion/pressable.dart';
import '../../theme.dart';
import '../../widgets.dart';
import 'tech_avatar.dart';
import 'technician.dart';

/// Bottom sheet "أقرب الفنيين المقترحين". Pops with the chosen [Technician].
class NearestTechniciansSheet extends StatefulWidget {
  const NearestTechniciansSheet({super.key});

  @override
  State<NearestTechniciansSheet> createState() =>
      _NearestTechniciansSheetState();
}

class _NearestTechniciansSheetState extends State<NearestTechniciansSheet> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final selected = kNearbyTechnicians[_selected];
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 18, 14, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'أقرب الفنيين المقترحين',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'اختيار الذكاء الاصطناعي بناءً على تخصص سباكة التسريبات وقرب الموقع',
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.5,
                            color: AppColors.slate600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Semantics(
                    button: true,
                    label: 'إغلاق',
                    child: Material(
                      color: AppColors.slate100,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => Navigator.of(context).pop(),
                        child: const SizedBox(
                          width: 44,
                          height: 44,
                          child: Icon(
                            Icons.close,
                            size: 20,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const _AttachNotice(),
              const SizedBox(height: 12),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: kNearbyTechnicians.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => Staggered(
                    index: i,
                    baseDelay: const Duration(milliseconds: 120),
                    child: _TechnicianTile(
                    technician: kNearbyTechnicians[i],
                    selected: i == _selected,
                    onTap: () => setState(() => _selected = i),
                  ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 50,
                child: FilledButton.icon(
                  onPressed: () => Navigator.of(context).pop(selected),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.send_outlined, size: 20),
                  label: Text(
                    'إرسال التقرير الى ${selected.name}',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AttachNotice extends StatelessWidget {
  const _AttachNotice();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.slate200,
      borderRadius: BorderRadius.all(Radius.circular(12)),
    ),
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Icon(
            Icons.picture_as_pdf_outlined,
            size: 18,
            color: AppColors.primary,
          ),
          SizedBox(width: 8),
          Text(
            'سيتم إرفاق التقرير الفني تلقائياً',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    ),
  );
}

class _TechnicianTile extends StatelessWidget {
  final Technician technician;
  final bool selected;
  final VoidCallback onTap;
  const _TechnicianTile({
    required this.technician,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = technician;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: AnimatedContainer(
            duration: Motion.base,
            curve: Motion.standard,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? AppColors.primary : const Color(0xFFBECAE4),
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
                  child: Row(
                    children: [
                      const TechAvatar(size: 48),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    t.name,
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                ),
                                if (t.bestMatch) const _BestBadge(),
                              ],
                            ),
                            Text(
                              t.specialty,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.slate600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            _Meta(t),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      _RadioDot(selected: selected),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFECEEEE)),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: InkWell(
                    onTap: () => showMsg(context, 'قريباً: الملف الشخصي للفني'),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.person_outline,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'عرض تفاصيل الملف الشخصي',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  final Technician t;
  const _Meta(this.t);

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontSize: 13, color: AppColors.slate600);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 14,
      runSpacing: 2,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star_rounded, size: 16, color: AppColors.amber),
            const SizedBox(width: 3),
            Text('${t.rating} (${t.reviews})', style: style),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.navigation_outlined,
              size: 14,
              color: AppColors.primary,
            ),
            const SizedBox(width: 4),
            Text('${t.distanceKm} كم • ${t.etaMinutes} د', style: style),
          ],
        ),
      ],
    );
  }
}

class _BestBadge extends StatelessWidget {
  const _BestBadge();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.safePill,
      borderRadius: BorderRadius.all(Radius.circular(10)),
    ),
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: Text(
        'الأنسب',
        style: TextStyle(fontSize: 13, color: Color(0xFF166534)),
      ),
    ),
  );
}

/// Custom radio dot (avoids the Radio widget's API churn between versions).
class _RadioDot extends StatelessWidget {
  final bool selected;
  const _RadioDot({required this.selected});

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 150),
    width: 24,
    height: 24,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: selected ? AppColors.primary : Colors.transparent,
      border: Border.all(
        color: selected ? AppColors.primary : const Color(0xFFBECAE4),
        width: 1.5,
      ),
    ),
    child: AnimatedScale(
      duration: Motion.base,
      curve: Motion.pop,
      scale: selected ? 1 : 0,
      child: const Icon(Icons.check, size: 15, color: Colors.white),
    ),
  );
}

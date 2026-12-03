import 'package:flutter/material.dart';

import '../animations.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'technician_profile_screen.dart';

class TechniciansScreen extends StatefulWidget {
  const TechniciansScreen({super.key});
  @override
  State<TechniciansScreen> createState() => _TechniciansScreenState();
}

class _TechniciansScreenState extends State<TechniciansScreen> {
  final _search = TextEditingController();
  String _category = kTechCategories.first;

  List<Technician> get _visible {
    final q = _search.text.trim();
    return kTechnicians.where((t) {
      final okCat =
          _category == kTechCategories.first || t.category == _category;
      final okQuery =
          q.isEmpty ||
          t.specialty.contains(q) ||
          t.category.contains(q) ||
          t.tags.any((x) => x.contains(q));
      return okCat && okQuery;
    }).toList();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final list = _visible;
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      body: SafeArea(
        child: Column(
          children: [
            const AppTopBar('الفنيون المتاحون'),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
              child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'ابحث بنوع العطل',
                  hintStyle: const TextStyle(
                    color: AppColors.hint,
                    fontSize: 13,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.hint,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 13),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.line),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.line),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: kTechCategories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final c = kTechCategories[i];
                  final on = c == _category;
                  return Pressable(
                    onTap: () => setState(() => _category = c),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: on ? AppColors.primary : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: on ? AppColors.primary : AppColors.line,
                        ),
                      ),
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 220),
                        style: TextStyle(
                          fontFamily: DefaultTextStyle.of(context)
                              .style
                              .fontFamily,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: on ? Colors.white : AppColors.navy,
                        ),
                        child: Text(c),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: AnimatedSwitcher(
                duration: reduceMotion(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 250),
                child: list.isEmpty
                    ? const Center(
                        key: ValueKey('empty'),
                        child: Text(
                          'لا يوجد فنيون مطابقون',
                          style: TextStyle(color: AppColors.hint, fontSize: 15),
                        ),
                      )
                    : ListView.builder(
                        key: ValueKey('$_category|${_search.text.trim()}'),
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                        itemCount: list.length,
                        itemBuilder: (_, i) => FadeSlideIn(
                          index: i,
                          child: _TechCard(tech: list[i]),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TechCard extends StatelessWidget {
  final Technician tech;
  const _TechCard({required this.tech});

  void _open(BuildContext c) =>
      Navigator.of(c).push(appRoute(TechnicianProfileScreen(tech: tech)));

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Pressable(
      onTap: () => _open(context),
      child: InfoCard(
        child: Column(
          children: [
            Row(
              children: [
                Hero(tag: 'tech-${tech.id}', child: const TechAvatar(size: 50)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              tech.name,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.verified_rounded,
                            size: 16,
                            color: AppColors.primary,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        tech.specialty,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.hint,
                        ),
                      ),
                    ],
                  ),
                ),
                tech.availableNow
                    ? const Pill(
                        'متاح الآن',
                        icon: Icons.check_circle_outline,
                        fg: AppColors.success,
                        bg: AppColors.okBg,
                        fontSize: 11.5,
                      )
                    : Pill(
                        tech.eta,
                        icon: Icons.schedule_rounded,
                        fg: AppColors.navy,
                        bg: AppColors.field,
                        fontSize: 11.5,
                      ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: AppColors.field,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.star_rounded,
                    size: 16,
                    color: AppColors.orange,
                  ),
                  Text(
                    ' ${tech.rating} (${tech.reviews} تقييم)',
                    style: const TextStyle(fontSize: 12),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.near_me_outlined,
                    size: 14,
                    color: AppColors.hint,
                  ),
                  Text(' ${tech.km} كم', style: const TextStyle(fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 10),
            PrimaryButton('عرض التفاصيل', onPressed: () => _open(context)),
          ],
        ),
      ),
    ),
  );
}

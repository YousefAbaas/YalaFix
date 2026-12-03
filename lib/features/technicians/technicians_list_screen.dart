import 'package:flutter/material.dart';

import '../../motion/fade_slide_in.dart';
import '../../motion/motion.dart';
import '../../motion/pressable.dart';
import '../../theme.dart';
import '../report/tech_avatar.dart';
import 'technician_models.dart';
import 'technician_profile_screen.dart';

/// "الفنيون المتاحون": searchable, filterable list of technicians.
class TechniciansListScreen extends StatefulWidget {
  const TechniciansListScreen({super.key});

  @override
  State<TechniciansListScreen> createState() => _TechniciansListScreenState();
}

class _TechniciansListScreenState extends State<TechniciansListScreen> {
  final _search = TextEditingController();
  String _trade = kTradeFilters.first;

  List<TechnicianProfile> get _visible {
    final q = _search.text.trim();
    return kDemoTechnicians.where((t) {
      final tradeOk = _trade == kTradeFilters.first || t.trade == _trade;
      final textOk = q.isEmpty || t.name.contains(q) || t.title.contains(q);
      return tradeOk && textOk;
    }).toList();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = _visible;
    return Scaffold(
      backgroundColor: AppColors.chatBg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            ColoredBox(
              color: Colors.white,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                    child: Row(
                      children: [
                        const SizedBox(width: 6),
                        const Expanded(
                          child: Text('الفنيون المتاحون',
                              style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.ink)),
                        ),
                        IconButton(
                          tooltip: 'رجوع',
                          onPressed: () => Navigator.of(context).maybePop(),
                          icon: const Icon(Icons.arrow_back,
                              color: AppColors.ink,
                              textDirection: TextDirection.ltr),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
                    child: TextField(
                      controller: _search,
                      onChanged: (_) => setState(() {}),
                      style: const TextStyle(fontSize: 15),
                      decoration: InputDecoration(
                        hintText: 'ابحث بنوع العطل',
                        hintStyle: const TextStyle(
                            fontSize: 15, color: AppColors.slate400),
                        prefixIcon: const Icon(Icons.search,
                            size: 22, color: AppColors.slate500),
                        filled: true,
                        fillColor: const Color(0xFFF1F5F9),
                        isDense: true,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 14),
                        border: _round(BorderSide.none),
                        enabledBorder: _round(BorderSide.none),
                        focusedBorder: _round(const BorderSide(
                            color: AppColors.primary, width: 1.2)),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 44,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      itemCount: kTradeFilters.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, i) => _FilterChip(
                        label: kTradeFilters[i],
                        selected: kTradeFilters[i] == _trade,
                        onTap: () => setState(() => _trade = kTradeFilters[i]),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: Motion.base,
                child: items.isEmpty
                    ? const _NoTechnicians(key: ValueKey('empty'))
                    : ListView.builder(
                        // Re-keyed per trade so the cards re-enter when the
                        // filter changes (but not on every search keystroke).
                        key: ValueKey(_trade),
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
                        itemCount: items.length,
                        itemBuilder: (_, i) => Staggered(
                          index: i,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _TechnicianCard(
                              technician: items[i],
                              onDetails: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      TechnicianProfileScreen(technician: items[i]),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  OutlineInputBorder _round(BorderSide side) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16), borderSide: side);
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _FilterChip(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Pressable(
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: Motion.base,
            curve: Motion.standard,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? AppColors.navy : AppColors.slate100,
              borderRadius: BorderRadius.circular(22),
            ),
            child: AnimatedDefaultTextStyle(
              duration: Motion.base,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : AppColors.ink),
              child: Text(label),
            ),
          ),
        ),
      ),
    );
  }
}

class AvailabilityBadge extends StatelessWidget {
  final Availability availability;
  const AvailabilityBadge(this.availability, {super.key});

  @override
  Widget build(BuildContext context) {
    final now = availability.isNow;
    final fg = now ? const Color(0xFF15803D) : AppColors.primary;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: now ? AppColors.safePill : AppColors.slate200,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(now ? Icons.check_circle_outline : Icons.schedule,
                size: 15, color: fg),
            const SizedBox(width: 5),
            Text(availability.label,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: fg)),
          ],
        ),
      ),
    );
  }
}

class _TechnicianCard extends StatelessWidget {
  final TechnicianProfile technician;
  final VoidCallback onDetails;
  const _TechnicianCard({required this.technician, required this.onDetails});

  @override
  Widget build(BuildContext context) {
    final t = technician;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFD9DDE8)),
        boxShadow: const [
          BoxShadow(color: Color(0x0D000000), blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const TechAvatar(size: 52),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(t.name,
                                style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.ink)),
                          ),
                          const SizedBox(width: 6),
                          const Icon(Icons.verified,
                              size: 18, color: AppColors.navy),
                        ],
                      ),
                      Text(t.title,
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.slate600)),
                    ],
                  ),
                ),
                AvailabilityBadge(t.availability),
              ],
            ),
            const SizedBox(height: 12),
            DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFFF3F3FB),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                child: Row(
                  children: [
                    const Icon(Icons.star_rounded,
                        size: 18, color: AppColors.navy),
                    const SizedBox(width: 4),
                    Text('${t.rating} (${t.reviewCount} تقييم)',
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.ink)),
                    const Spacer(),
                    const Icon(Icons.navigation_outlined,
                        size: 15, color: AppColors.slate600),
                    const SizedBox(width: 4),
                    Text('${t.distanceKm} كم',
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.ink)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Pressable(
              child: SizedBox(
                height: 44,
                child: FilledButton(
                  onPressed: onDetails,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('عرض التفاصيل',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoTechnicians extends StatelessWidget {
  const _NoTechnicians({super.key});

  @override
  Widget build(BuildContext context) => const Center(
        child: Text('لا يوجد فنيون مطابقون',
            style: TextStyle(fontSize: 15, color: AppColors.slate500)),
      );
}

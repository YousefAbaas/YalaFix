import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../motion/fade_slide_in.dart';
import '../../motion/motion.dart';
import '../../motion/pressable.dart';
import '../../theme.dart';
import '../report/tech_avatar.dart';
import 'technician_models.dart';
import 'technician_profile_screen.dart';

// Figma colours used by this screen.
const _cardBorder = Color(0xFFD5D7E4);
const _stripBg = Color(0xFFF4F3FB);
const _nameColor = Color(0xFF1A1B21);
const _subColor = Color(0xFF434652);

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
      body: Column(
        children: [
          _TopBar(
            search: _search,
            trade: _trade,
            onSearch: () => setState(() {}),
            onTrade: (t) => setState(() => _trade = t),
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
                      padding: const EdgeInsets.fromLTRB(19, 13, 19, 24),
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
    );
  }
}

/// Header: title + back arrow, search field and filter chips on a 95% white
/// bar with a hairline bottom border and a soft shadow.
class _TopBar extends StatelessWidget {
  final TextEditingController search;
  final String trade;
  final VoidCallback onSearch;
  final ValueChanged<String> onTrade;
  const _TopBar({
    required this.search,
    required this.trade,
    required this.onSearch,
    required this.onTrade,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Color(0xF2FFFFFF),
        border: Border(bottom: BorderSide(color: AppColors.slate100)),
        boxShadow: [
          BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1)),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'الفنيون المتاحون',
                      style: TextStyle(
                        fontSize: 18,
                        height: 30 / 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 40,
                    height: 40,
                    child: IconButton(
                      tooltip: 'رجوع',
                      padding: EdgeInsets.zero,
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(
                        Icons.arrow_back,
                        size: 24,
                        color: AppColors.ink,
                        textDirection: TextDirection.ltr,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 42,
                child: TextField(
                  controller: search,
                  onChanged: (_) => onSearch(),
                  style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w500),
                  decoration: InputDecoration(
                    hintText: 'ابحث بنوع العطل',
                    hintStyle: GoogleFonts.cairo(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.slate400,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      size: 20,
                      color: AppColors.slate500,
                    ),
                    filled: true,
                    fillColor: AppColors.slate100,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    border: _round(BorderSide.none),
                    enabledBorder: _round(BorderSide.none),
                    focusedBorder: _round(
                      const BorderSide(color: AppColors.primary, width: 1.2),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 30,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: kTradeFilters.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 4),
                  itemBuilder: (_, i) => _FilterChip(
                    label: kTradeFilters[i],
                    selected: kTradeFilters[i] == trade,
                    onTap: () => onTrade(kTradeFilters[i]),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  OutlineInputBorder _round(BorderSide side) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: side,
      );
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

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
            padding: EdgeInsets.symmetric(horizontal: selected ? 16 : 14),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? const Color(0xFF1E3A8A) : AppColors.slate100,
              borderRadius: BorderRadius.circular(9999),
            ),
            child: AnimatedDefaultTextStyle(
              duration: Motion.base,
              style: TextStyle(
                fontSize: 12,
                height: 16 / 12,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : AppColors.slate600,
              ),
              child: Text(label),
            ),
          ),
        ),
      ),
    );
  }
}

/// Green "available now" / blue "within N minutes" pill (Figma green/200 +
/// green/700, blue/100 + blue/600; 12pt regular).
class AvailabilityBadge extends StatelessWidget {
  final Availability availability;
  const AvailabilityBadge(this.availability, {super.key});

  @override
  Widget build(BuildContext context) {
    final now = availability.isNow;
    final fg = now ? const Color(0xFF15803D) : AppColors.primary;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: now ? AppColors.safePill : AppColors.blue100,
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              availability.label,
              style: TextStyle(fontSize: 12, height: 16 / 12, color: fg),
            ),
            const SizedBox(width: 4),
            Icon(now ? Icons.check_circle_outline : Icons.schedule,
                size: 14, color: fg),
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
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const TechAvatar(size: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              t.name,
                              style: const TextStyle(
                                fontSize: 16,
                                height: 24 / 16,
                                fontWeight: FontWeight.w700,
                                color: _nameColor,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.verified,
                              size: 16, color: AppColors.navy),
                        ],
                      ),
                      Text(
                        t.title,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 18 / 12,
                          color: _subColor,
                        ),
                      ),
                    ],
                  ),
                ),
                AvailabilityBadge(t.availability),
              ],
            ),
            const SizedBox(height: 12),
            DecoratedBox(
              decoration: BoxDecoration(
                color: _stripBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    const Icon(Icons.star_rounded, size: 16, color: AppColors.navy),
                    const SizedBox(width: 4),
                    Text('${t.rating}',
                        style: const TextStyle(
                            fontSize: 12, height: 16 / 12, color: _nameColor)),
                    const SizedBox(width: 4),
                    Text('(${t.reviewCount} تقييم)',
                        style: const TextStyle(
                            fontSize: 12, height: 18 / 12, color: _subColor)),
                    const Spacer(),
                    const Icon(Icons.navigation_outlined,
                        size: 16, color: _subColor),
                    const SizedBox(width: 4),
                    Text('${t.distanceKm} كم',
                        style: const TextStyle(
                            fontSize: 12, height: 18 / 12, color: _subColor)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Pressable(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: FilledButton(
                  onPressed: onDetails,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    minimumSize: const Size.fromHeight(44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'عرض التفاصيل',
                    style: TextStyle(fontSize: 14, height: 20 / 14),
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

class _NoTechnicians extends StatelessWidget {
  const _NoTechnicians({super.key});

  @override
  Widget build(BuildContext context) => const Center(
        child: Text('لا يوجد فنيون مطابقون',
            style: TextStyle(fontSize: 14, color: AppColors.slate500)),
      );
}

import 'package:material_ui/material_ui.dart';

import '../animations.dart';
import '../data/data.dart';
import '../l10n/l10n.dart';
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
  TechCategory? _category; // null = all

  List<Technician> _visible(AppLocalizations l) {
    final q = _search.text.trim().toLowerCase();
    return SampleData(l).technicians.where((t) {
      final okCat = _category == null || t.category == _category;
      final okQuery =
          q.isEmpty ||
          t.specialty.toLowerCase().contains(q) ||
          t.category.label(l).toLowerCase().contains(q) ||
          t.tags.any((x) => x.toLowerCase().contains(q));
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
    final list = _visible(context.l10n);
    return Scaffold(
      backgroundColor: AppColors.backgroundSecondary,
      body: SafeArea(
        child: Column(
          children: [
            AppTopBar(context.l10n.techniciansTitle),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 16, 10),
              child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: context.l10n.techSearchHint,
                  hintStyle: const TextStyle(color: AppColors.slate400, fontSize: 14),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: AppColors.slate500,
                  ),
                  filled: true,
                  fillColor: AppColors.slate100,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 11),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.2,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 32,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: TechCategory.values.length + 1,
                separatorBuilder: (_, __) => const SizedBox(width: 4),
                itemBuilder: (_, i) {
                  final TechCategory? c = i == 0
                      ? null
                      : TechCategory.values[i - 1];
                  final on = c == _category;
                  return Pressable(
                    onTap: () => setState(() => _category = c),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                      alignment: Alignment.center,
                      padding: EdgeInsets.symmetric(horizontal: on ? 16 : 14),
                      decoration: BoxDecoration(
                        color: on ? const Color(0xFF1E3A8A) : AppColors.slate100,
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 220),
                        style: TextStyle(
                          fontFamily: DefaultTextStyle.of(context)
                              .style
                              .fontFamily,
                          fontSize: 12,
                          height: 16 / 12,
                          fontWeight: FontWeight.w700,
                          color: on ? Colors.white : AppColors.slate600,
                        ),
                        child: Text(
                          c == null
                              ? context.l10n.categoryAll
                              : c.label(context.l10n),
                        ),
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
                    ? Center(
                        key: const ValueKey('empty'),
                        child: Text(
                          context.l10n.noMatchingTechs,
                          style: const TextStyle(color: AppColors.hint, fontSize: 15),
                        ),
                      )
                    : ListView.builder(
                        key: ValueKey('$_category|${_search.text.trim()}'),
                        padding: const EdgeInsetsDirectional.fromSTEB(19, 12, 19, 16),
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

// Figma colours for the technician card.
const _cardBorder = Color(0xFFD5D7E4);
const _stripBg = Color(0xFFF4F3FB);
const _nameColor = Color(0xFF1A1B21);
const _subColor = Color(0xFF434652);

class _TechCard extends StatelessWidget {
  final Technician tech;
  const _TechCard({required this.tech});

  void _open(BuildContext c) =>
      Navigator.of(c).push(appRoute(TechnicianProfileScreen(tech: tech)));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Pressable(
        onTap: () => _open(context),
        child: DecoratedBox(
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
                    Hero(tag: 'tech-${tech.id}', child: const TechAvatar(size: 48)),
                    const SizedBox(width: 12),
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
                                    fontSize: 16,
                                    height: 24 / 16,
                                    fontWeight: FontWeight.w700,
                                    color: _nameColor,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.verified_rounded,
                                size: 16,
                                color: AppColors.navy,
                              ),
                            ],
                          ),
                          Text(
                            tech.specialty,
                            style: const TextStyle(
                              fontSize: 12,
                              height: 18 / 12,
                              color: _subColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _AvailabilityBadge(
                      label: tech.availableNow
                          ? l.availableNow
                          : l.etaWithinMinutes(tech.etaMinutes),
                      now: tech.availableNow,
                    ),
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
                        const Icon(
                          Icons.star_rounded,
                          size: 16,
                          color: AppColors.navy,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          l.ratingWithReviews(tech.rating, tech.reviews),
                          style: const TextStyle(
                            fontSize: 12,
                            height: 18 / 12,
                            color: _nameColor,
                          ),
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.near_me_outlined,
                          size: 16,
                          color: _subColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          l.distanceKm(tech.km),
                          style: const TextStyle(
                            fontSize: 12,
                            height: 18 / 12,
                            color: _subColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Pressable(
                  onTap: () => _open(context),
                  child: Container(
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      l.viewDetails,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 20 / 14,
                        color: Colors.white,
                      ),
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

/// Green "available now" / blue "within N minutes" pill (12pt regular).
class _AvailabilityBadge extends StatelessWidget {
  final String label;
  final bool now;
  const _AvailabilityBadge({required this.label, required this.now});

  @override
  Widget build(BuildContext context) {
    final fg = now ? const Color(0xFF15803D) : AppColors.primary;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: now ? const Color(0xFFBBF7D0) : AppColors.blue100,
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: TextStyle(fontSize: 12, height: 16 / 12, color: fg)),
            const SizedBox(width: 4),
            Icon(
              now ? Icons.check_circle_outline : Icons.schedule_rounded,
              size: 14,
              color: fg,
            ),
          ],
        ),
      ),
    );
  }
}

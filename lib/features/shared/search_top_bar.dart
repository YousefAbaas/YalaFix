import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../motion/motion.dart';
import '../../motion/pressable.dart';
import '../../theme.dart';

/// Header shared by list screens (Figma "Header - TopBar"): bold title with a
/// back arrow, a 42pt search field and a row of filter chips, on a 95% white
/// bar with a hairline bottom border and a soft shadow.
class SearchTopBar extends StatelessWidget {
  final String title;
  final String hint;
  final TextEditingController searchController;
  final VoidCallback onSearchChanged;
  final List<String> filters;
  final String selectedFilter;
  final ValueChanged<String> onFilter;

  const SearchTopBar({
    super.key,
    required this.title,
    required this.hint,
    required this.searchController,
    required this.onSearchChanged,
    required this.filters,
    required this.selectedFilter,
    required this.onFilter,
  });

  OutlineInputBorder _round(BorderSide side) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: side,
      );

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
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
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
                  controller: searchController,
                  onChanged: (_) => onSearchChanged(),
                  style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w500),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: GoogleFonts.cairo(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.slate400,
                    ),
                    prefixIcon: const Icon(Icons.search,
                        size: 20, color: AppColors.slate500),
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
                height: 32,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: filters.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 4),
                  itemBuilder: (_, i) => FilterPill(
                    label: filters[i],
                    selected: filters[i] == selectedFilter,
                    onTap: () => onFilter(filters[i]),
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

/// Filter chip: 12pt bold; the selected one is deep blue with a subtle shadow.
class FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const FilterPill({
    super.key,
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

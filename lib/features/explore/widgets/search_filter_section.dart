import 'package:flutter/material.dart';

import '../../../core/constants/colors.dart';
import '../../../core/constants/styles.dart';


class SearchFilterSection extends StatefulWidget {
  final TextEditingController searchController;
  final Function(String) onSearchChanged;
  final Function(String) onCitySelected;
  final Function(String) onSkillSelected;
  final Function() onClearFilters;
  final Function(List<String>)? onLoadSkillMatches;

  const SearchFilterSection({
    Key? key,
    required this.searchController,
    required this.onSearchChanged,
    required this.onCitySelected,
    required this.onSkillSelected,
    required this.onClearFilters,
    this.onLoadSkillMatches,
  }) : super(key: key);

  @override
  State<SearchFilterSection> createState() => _SearchFilterSectionState();
}

class _SearchFilterSectionState extends State<SearchFilterSection> {
  String? selectedCity;
  String? selectedSkill;
  bool showFilters = false;

  @override
  void initState() {
    super.initState();
    // Rebuild when the external controller text changes so suffix/clear button updates
    widget.searchController.addListener(_onControllerChanged);
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.searchController.removeListener(_onControllerChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 5,
                spreadRadius: 1,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: TextField(
            controller: widget.searchController,
            onChanged: widget.onSearchChanged,
            onSubmitted: widget.onSearchChanged,
            decoration: InputDecoration(
              hintText: 'Search by name',
              hintStyle: AppStyles.bodyMedium.copyWith(color: AppColors.grey),
              border: InputBorder.none,
              prefixIcon: Icon(Icons.search, color: AppColors.primaryColor),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.searchController.text.isNotEmpty ||
                      selectedCity != null ||
                      selectedSkill != null)
                    IconButton(
                      icon: Icon(Icons.clear, color: AppColors.grey),
                      onPressed: _clearAll,
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }


  void _clearFilters() {
    setState(() {
      selectedCity = null;
      selectedSkill = null;
    });
    widget.onCitySelected('');
    widget.onSkillSelected('');
  }

  void _clearAll() {
    widget.searchController.clear();
    _clearFilters();
    // Notify parent that name search was cleared as well
    widget.onSearchChanged('');
    widget.onClearFilters();
  }
}
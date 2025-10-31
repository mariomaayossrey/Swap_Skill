import 'package:flutter/material.dart';

import '../../../core/constants/colors.dart';
import '../../../core/constants/styles.dart';


class SearchFilterSection extends StatefulWidget {
  final TextEditingController searchController;
  final Function(String) onSearchChanged;
  final Function(String) onCitySelected;
  final Function(String) onSkillSelected;
  final Function() onClearFilters;
  final Function(List<String>)? onLoadSkillMatches; // Make this optional

  const SearchFilterSection({
    Key? key,
    required this.searchController,
    required this.onSearchChanged,
    required this.onCitySelected,
    required this.onSkillSelected,
    required this.onClearFilters,
    this.onLoadSkillMatches, // Add this as optional
  }) : super(key: key);

  @override
  State<SearchFilterSection> createState() => _SearchFilterSectionState();
}

class _SearchFilterSectionState extends State<SearchFilterSection> {
  String? selectedCity;
  String? selectedSkill;
  bool showFilters = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search Bar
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
            decoration: InputDecoration(
              hintText: 'Search by name, skill, or city...',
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
                  IconButton(
                    icon: Icon(
                      showFilters ? Icons.filter_alt : Icons.filter_alt_outlined,
                      color: AppColors.primaryColor,
                    ),
                    onPressed: _toggleFilters,
                  ),
                ],
              ),
            ),
          ),
        ),

        // Filters Section
        if (showFilters) ...[
          const SizedBox(height: 16),
          _buildFiltersSection(),
        ],
      ],
    );
  }

  Widget _buildFiltersSection() {
    return Container(
      decoration: AppStyles.cardDecoration,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Filters',
                style: AppStyles.bodyLarge.copyWith(color: AppColors.darkBlue),
              ),
              if (selectedCity != null || selectedSkill != null)
                TextButton(
                  onPressed: _clearFilters,
                  child: Text(
                    'Clear Filters',
                    style: AppStyles.bodySmall.copyWith(color: AppColors.primaryColor),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),

          // City Filter
          _buildFilterField(
            'City',
            selectedCity,
            Icons.location_on,
            _showCitySelection,
          ),
          const SizedBox(height: 12),

          // Skill Filter
          _buildFilterField(
            'Skill',
            selectedSkill,
            Icons.construction,
            _showSkillSelection,
          ),

          // Skill Matches Button (only show if callback is provided)
          if (widget.onLoadSkillMatches != null) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loadSkillMatches,
                style: AppStyles.elevatedButtonStyle(AppColors.secondaryColor),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.auto_awesome, size: 18, color: AppColors.darkBlue),
                    const SizedBox(width: 8),
                    Text(
                      'Find Skill Matches',
                      style: AppStyles.bodySmall.copyWith(color: AppColors.darkBlue),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFilterField(
      String label,
      String? value,
      IconData icon,
      VoidCallback onTap,
      ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.lightGrey,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.grey.withOpacity(0.3)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.primaryColor),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                value ?? 'Select $label',
                style: value != null
                    ? AppStyles.bodyMedium.copyWith(color: AppColors.darkBlue)
                    : AppStyles.bodyMedium.copyWith(color: AppColors.grey),
              ),
            ),
            Icon(
              Icons.arrow_drop_down,
              color: AppColors.primaryColor,
            ),
          ],
        ),
      ),
    );
  }

  void _loadSkillMatches() {
    // This would typically get the current user's skills from somewhere
    // For now, using a placeholder
    final mySkills = ['Flutter', 'Dart', 'UI/UX Design']; // Replace with actual user skills
    if (widget.onLoadSkillMatches != null) {
      widget.onLoadSkillMatches!(mySkills);
    }
  }

  void _showCitySelection() {
    // TODO: Show city selection dialog with available cities
    // For now, using a simple dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Select City', style: AppStyles.bodyLarge),
        content: Text('City selection will be implemented', style: AppStyles.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK', style: AppStyles.bodyMedium),
          ),
        ],
      ),
    );
  }

  void _showSkillSelection() {
    // TODO: Show skill selection dialog with available skills
    // For now, using a simple dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Select Skill', style: AppStyles.bodyLarge),
        content: Text('Skill selection will be implemented', style: AppStyles.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK', style: AppStyles.bodyMedium),
          ),
        ],
      ),
    );
  }

  void _toggleFilters() {
    setState(() {
      showFilters = !showFilters;
    });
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
    widget.onClearFilters();
  }
}
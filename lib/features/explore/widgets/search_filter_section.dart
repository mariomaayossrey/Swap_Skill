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

enum _SearchMode { name, skill }

class _SearchFilterSectionState extends State<SearchFilterSection> {
  String? selectedCity;
  String? selectedSkill;
  bool showFilters = false;
  _SearchMode _searchMode = _SearchMode.name;

  @override
  Widget build(BuildContext context) {
    final hintText = _searchMode == _SearchMode.name ? 'Search by name' : 'Search by skill you have';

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
            onChanged: (value) {
              if (_searchMode == _SearchMode.name) {
                widget.onSearchChanged(value);
              } else {
                widget.onSkillSelected(value);
                // Optionally, notify about potential skill matches
                if (widget.onLoadSkillMatches != null) {
                  // pass the single query as a single-item list; caller can use it as needed
                  widget.onLoadSkillMatches!([value]);
                }
              }
            },
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: AppStyles.bodyMedium.copyWith(color: AppColors.grey),
              border: InputBorder.none,
              prefixIcon: Icon(Icons.search, color: AppColors.primaryColor),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Mode selector
                  PopupMenuButton<_SearchMode>(
                    padding: EdgeInsets.zero,
                    tooltip: 'Search mode',
                    icon: Icon(
                      _searchMode == _SearchMode.name ? Icons.person : Icons.build_circle,
                      color: AppColors.grey,
                    ),
                    onSelected: (_SearchMode mode) {
                      setState(() {
                        _searchMode = mode;
                      });
                      // After switching mode, trigger a search clear so caller can react
                      final text = widget.searchController.text;
                      if (text.isNotEmpty) {
                        if (_searchMode == _SearchMode.name) {
                          widget.onSearchChanged(text);
                        } else {
                          widget.onSkillSelected(text);
                        }
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: _SearchMode.name,
                        child: Row(
                          children: [
                            Icon(Icons.person, size: 18),
                            SizedBox(width: 8),
                            Text('Name'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: _SearchMode.skill,
                        child: Row(
                          children: [
                            Icon(Icons.build_circle, size: 18),
                            SizedBox(width: 8),
                            Text('Skill'),
                          ],
                        ),
                      ),
                    ],
                  ),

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
    // Also clear name search callback
    widget.onSearchChanged('');
    widget.onClearFilters();
  }
}
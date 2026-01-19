import 'package:flutter/material.dart';

import '../../../core/constants/colors.dart';
import '../../../core/constants/styles.dart';
import '../../../core/localization/app_localizations.dart';


class SearchFilterSection extends StatefulWidget {
  final TextEditingController searchController;
  final Function(String) onSearchChanged;

  const SearchFilterSection({
    Key? key,
    required this.searchController,
    required this.onSearchChanged,
  }) : super(key: key);

  @override
  State<SearchFilterSection> createState() => _SearchFilterSectionState();
}


class _SearchFilterSectionState extends State<SearchFilterSection> {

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
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context)!
                  .translate('search_by_name'),
              hintStyle: AppStyles.bodyMedium.copyWith(
                color: AppColors.grey,
              ),

              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              disabledBorder: InputBorder.none,

              prefixIcon: Icon(
                Icons.search,
                color: AppColors.primaryColor,
              ),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.searchController.text.isNotEmpty)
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



  void _clearAll() {
    widget.searchController.clear();
    widget.onSearchChanged('');
  }
}
import 'package:flutter/material.dart';

import '../../../constants/app_colors.dart';
import '../../../models/responses/get_category_response.dart';

class CategoryList extends StatelessWidget {
  final List<CategoryModel> categories;
  final int selectedIndex;
  final Function(int) onTap;

  const CategoryList({
    super.key,
    required this.categories,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 70,
      color: AppColors.extraLightGrey,
      child: ListView.builder(
        itemCount: categories.length,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () => onTap(index),
            child: Container(
              height: 25,
              color: selectedIndex == index ? AppColors.gold : AppColors.transparent,
              child: Center(
                child: Text(
                  "${categories[index].name ?? ''} (${categories[index].productCount ?? 0})",
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 10, color: AppColors.black),
                  maxLines: 1,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

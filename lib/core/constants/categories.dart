import 'package:flutter/material.dart';
import 'package:save_up/core/constants/app_colors.dart';


class ExpenseCategory {
  final String name;
  final IconData icon;
  final Color color;

  const ExpenseCategory({
    required this.name,
    required this.icon,
    required this.color,
  });
}

final List<ExpenseCategory> expenseCategories = [
  ExpenseCategory(
      name: 'Food',
      icon: Icons.restaurant_outlined,
      color: AppColors.categoryColors[0]),
  ExpenseCategory(
      name: 'Transport',
      icon: Icons.directions_car_outlined,
      color: AppColors.categoryColors[1]),
  ExpenseCategory(
      name: 'Shopping',
      icon: Icons.shopping_bag_outlined,
      color: AppColors.categoryColors[2]),
  ExpenseCategory(
      name: 'Bills',
      icon: Icons.receipt_long_outlined,
      color: AppColors.categoryColors[3]),
  ExpenseCategory(
      name: 'Entertainment',
      icon: Icons.movie_outlined,
      color: AppColors.categoryColors[4]),
  ExpenseCategory(
      name: 'Health',
      icon: Icons.favorite_outline,
      color: AppColors.categoryColors[5]),
  ExpenseCategory(
      name: 'Other',
      icon: Icons.more_horiz,
      color: AppColors.categoryColors[6]),
];
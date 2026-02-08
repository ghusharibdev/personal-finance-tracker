import 'package:flutter/material.dart';

class AnalyticsService {
  static Map<String, Color> categoryColors = {
    'Food & Dining': const Color(0xFFEF4444),
    'Transportation': const Color(0xFF3B82F6),
    'Shopping': const Color(0xFF8B5CF6),
    'Entertainment': const Color(0xFFEC4899),
    'Bills & Utilities': const Color(0xFF10B981),
    'Healthcare': const Color(0xFF06B6D4),
    'Education': const Color(0xFFF59E0B),
    'Rent': const Color(0xFF8B5CF6),
    'Salary': const Color(0xFF10B981),
    'Freelance': const Color(0xFFF59E0B),
    'Investment': const Color(0xFF3B82F6),
    'Gift': const Color(0xFFEC4899),
    'Other': const Color(0xFF94A3B8),
    'Other Income': const Color(0xFF94A3B8),
  };

  static List<Color> getChartColors() {
    return [
      const Color(0xFF7C3AED),
      const Color(0xFF10B981),
      const Color(0xFF3B82F6),
      const Color(0xFFF59E0B),
      const Color(0xFFEF4444),
      const Color(0xFFEC4899),
      const Color(0xFF06B6D4),
    ];
  }

  static Color getCategoryColor(String category) {
    return categoryColors[category] ?? const Color(0xFF94A3B8);
  }

  static IconData getCategoryIcon(String category) {
    final icons = {
      'Food & Dining': Icons.restaurant,
      'Transportation': Icons.directions_car,
      'Shopping': Icons.shopping_bag,
      'Entertainment': Icons.movie,
      'Bills & Utilities': Icons.receipt,
      'Healthcare': Icons.local_hospital,
      'Education': Icons.school,
      'Rent': Icons.home,
      'Salary': Icons.work,
      'Freelance': Icons.computer,
      'Investment': Icons.trending_up,
      'Gift': Icons.card_giftcard,
    };
    return icons[category] ?? Icons.category;
  }
}

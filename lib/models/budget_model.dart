/// Represents a monthly spending limit (in PKR) for Overall or a category.
class BudgetModel {
  final int? id;
  final int userId;
  final String category; // 'Overall' or a specific expense category
  final double monthlyLimit;
  final String monthYear; // YYYY-MM

  const BudgetModel({
    this.id,
    required this.userId,
    required this.category,
    required this.monthlyLimit,
    required this.monthYear,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'category': category,
      'monthly_limit': monthlyLimit,
      'month_year': monthYear,
    };
  }

  factory BudgetModel.fromMap(Map<String, dynamic> map) {
    return BudgetModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      category: map['category'] as String,
      monthlyLimit: (map['monthly_limit'] as num).toDouble(),
      monthYear: map['month_year'] as String,
    );
  }
}


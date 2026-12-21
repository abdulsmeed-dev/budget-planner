/// Represents a single income or expense transaction in PKR.
class TransactionModel {
  final int? id;
  final int userId;
  final String title;
  final double amount;
  final String type; // 'income' or 'expense'
  final String category;
  final String date; // YYYY-MM-DD
  final String? note;
  final String? receiptPath;

  const TransactionModel({
    this.id,
    required this.userId,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    this.note,
    this.receiptPath,
  });

  bool get isIncome => type == 'income';

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'title': title.trim(),
      'amount': amount,
      'type': type,
      'category': category,
      'date': date,
      'note': note?.trim(),
      'receipt_path': receiptPath,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      type: map['type'] as String,
      category: map['category'] as String,
      date: map['date'] as String,
      note: map['note'] as String?,
      receiptPath: map['receipt_path'] as String?,
    );
  }
}


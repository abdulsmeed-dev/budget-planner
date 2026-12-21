import 'dart:io';

import 'package:csv/csv.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/transaction_model.dart';

/// Exports PKR transactions to a CSV file and opens the native share sheet.
class ExportService {
  ExportService._();

  /// Builds CSV text from a list of transactions (easy to unit test).
  static String buildCsv(List<TransactionModel> transactions) {
    final rows = <List<dynamic>>[
      ['Date', 'Title', 'Type', 'Category', 'Amount (PKR)', 'Note'],
      ...transactions.map(
        (tx) => [
          tx.date,
          tx.title,
          tx.type,
          tx.category,
          tx.amount.toStringAsFixed(2),
          tx.note ?? '',
        ],
      ),
    ];
    return csv.encode(rows);
  }

  /// Writes the CSV to a temporary file and opens the OS share sheet.
  static Future<void> shareTransactionsCsv(
    List<TransactionModel> transactions,
  ) async {
    final content = buildCsv(transactions);
    final dir = await getTemporaryDirectory();
    final filePath = p.join(dir.path, 'budget_planner_pkr_report.csv');
    final file = File(filePath);
    await file.writeAsString(content);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        subject: 'Budget Planner PKR Report',
        text: 'Exported ${transactions.length} transactions from Budget Planner.',
      ),
    );
  }
}


import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Helper for capturing or picking receipt photos and saving them locally.
class ReceiptService {
  ReceiptService._();
  static final ReceiptService instance = ReceiptService._();

  final ImagePicker _picker = ImagePicker();

  /// Opens the camera or gallery, copies the image into the app's documents
  /// folder so it persists, and returns the saved file path (or null if cancelled).
  Future<String?> pickReceipt({required bool fromCamera}) async {
    final picked = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      imageQuality: 75,
      maxWidth: 1200,
    );
    if (picked == null) return null;

    final docsDir = await getApplicationDocumentsDirectory();
    final receiptsDir = Directory(p.join(docsDir.path, 'receipts'));
    if (!await receiptsDir.exists()) {
      await receiptsDir.create(recursive: true);
    }

    final ext = p.extension(picked.path).isEmpty ? '.jpg' : p.extension(picked.path);
    final fileName = 'receipt_${DateTime.now().millisecondsSinceEpoch}$ext';
    final savedFile = await File(picked.path).copy(p.join(receiptsDir.path, fileName));
    return savedFile.path;
  }
}


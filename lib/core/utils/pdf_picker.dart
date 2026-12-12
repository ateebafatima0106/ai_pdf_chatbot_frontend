import 'package:file_picker/file_picker.dart';

import '../../features/chat/domain/entities/chat_failure.dart';
import '../../features/chat/domain/entities/pdf_document.dart';

class PdfPicker {
  const PdfPicker();

  Future<SelectedPdf?> pick() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (file == null) return null;

    final size = await file.length();
    if (size == null) {
      throw const ChatFailure(
        'We couldn’t open this PDF. Select it again or choose another one.',
      );
    }
    return SelectedPdf(
      filename: file.name,
      size: size,
      readBytes: file.readAsBytes,
    );
  }
}

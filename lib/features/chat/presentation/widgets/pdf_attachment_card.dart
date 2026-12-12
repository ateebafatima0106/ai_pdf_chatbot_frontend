import 'package:flutter/material.dart';

class PdfAttachmentCard extends StatelessWidget {
  const PdfAttachmentCard({
    required this.filename,
    required this.status,
    this.isUploading = false,
    this.progress,
    this.onRemove,
    this.onUpload,
    super.key,
  });

  final String filename;
  final String status;
  final bool isUploading;
  final double? progress;
  final VoidCallback? onRemove;
  final VoidCallback? onUpload;

  @override
  Widget build(BuildContext context) => Card.outlined(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.picture_as_pdf_outlined),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      filename,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(status),
                  ],
                ),
              ),
              if (onRemove != null)
                IconButton(
                  onPressed: onRemove,
                  tooltip: 'Remove selected PDF',
                  icon: const Icon(Icons.close),
                ),
            ],
          ),
          if (isUploading) ...[
            const SizedBox(height: 8),
            LinearProgressIndicator(value: progress, semanticsLabel: status),
          ],
          if (onUpload != null)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onUpload,
                child: const Text('Upload'),
              ),
            ),
        ],
      ),
    ),
  );
}

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app/app.dart';
import 'core/network/dio_client.dart';
import 'core/utils/pdf_picker.dart';
import 'features/chat/data/datasources/chat_remote_datasource.dart';
import 'features/chat/data/repositories/chat_repository_impl.dart';
import 'features/chat/domain/usecases/create_session.dart';
import 'features/chat/domain/usecases/send_message.dart';
import 'features/chat/domain/usecases/upload_pdf.dart';
import 'features/chat/presentation/providers/chat_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        Provider<Dio>(
          create: (_) => DioClient.create(),
          dispose: (_, dio) => dio.close(force: true),
        ),
        ChangeNotifierProvider(
          create: (context) {
            final repository = ChatRepositoryImpl(
              ChatRemoteDataSource(context.read<Dio>()),
            );
            return ChatProvider(
              createSession: CreateSession(repository),
              sendMessage: SendMessage(repository),
              uploadPdf: UploadPdf(repository),
              pdfPicker: const PdfPicker(),
            );
          },
        ),
      ],
      child: const AiPdfAssistantApp(),
    ),
  );
}

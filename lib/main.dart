import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'data/models/conversation_model.dart';
import 'data/models/message_model.dart';

import 'data/datasources/local/conversation_local_datasource.dart';
import 'data/repositories/conversation_repository_impl.dart';

import 'presentation/blocs/conversation/conversation_bloc.dart';
import 'presentation/screens/conversation/conversation_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load Environment Variables
  await dotenv.load(
    fileName: '.env',
  );

  // Initialize Hive
  await Hive.initFlutter();

  // Register Hive Adapters
  Hive.registerAdapter(
    ConversationModelAdapter(),
  );

  Hive.registerAdapter(
    MessageModelAdapter(),
  );

  // Open Hive Boxes
  await Hive.openBox<ConversationModel>(
    'conversations',
  );

  await Hive.openBox<MessageModel>(
    'messages',
  );

  // Setup Dependencies
  final conversationBox =
      Hive.box<ConversationModel>(
        'conversations',
      );

  final localDataSource =
      ConversationLocalDataSourceImpl(
        conversationBox,
      );

  final repository =
      ConversationRepositoryImpl(
        localDataSource,
      );

  runApp(
    MyApp(
      repository: repository,
    ),
  );
}

class MyApp extends StatelessWidget {
  final ConversationRepositoryImpl
      repository;

  const MyApp({
    super.key,
    required this.repository,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ConversationBloc(
        repository,
      ),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'AI Chat Assistant',
        theme: ThemeData(
          colorScheme:
              ColorScheme.fromSeed(
            seedColor: Colors.deepPurple,
          ),
          useMaterial3: true,
        ),
        home: const ConversationScreen(),
      ),
    );
  }
}
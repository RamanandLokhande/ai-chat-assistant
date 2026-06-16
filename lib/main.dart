import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/theme/app_theme.dart';

import 'data/models/conversation_model.dart';
import 'data/models/message_model.dart';

import 'data/datasources/local/conversation_local_datasource.dart';
import 'data/datasources/local/message_local_datasource.dart';
import 'data/datasources/remote/ai_remote_datasource.dart';

import 'data/repositories/conversation_repository_impl.dart';
import 'data/repositories/message_repository_impl.dart';

import 'presentation/blocs/conversation/conversation_bloc.dart';
import 'presentation/blocs/conversation/conversation_event.dart';
import 'presentation/blocs/chat/chat_bloc.dart';
import 'presentation/blocs/settings/settings_bloc.dart';
import 'presentation/blocs/settings/settings_event.dart';
import 'presentation/blocs/theme/theme_bloc.dart';
import 'presentation/blocs/theme/theme_event.dart';
import 'presentation/blocs/theme/theme_state.dart';

import 'presentation/screens/conversation/conversation_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Register adapters
  Hive.registerAdapter(ConversationModelAdapter());
  Hive.registerAdapter(MessageModelAdapter());

  // Open boxes
  await Hive.openBox<ConversationModel>(
    'conversations',
  );
  await Hive.openBox<MessageModel>('messages');

  // Wire up datasources
  final conversationBox =
      Hive.box<ConversationModel>('conversations');
  final messageBox =
      Hive.box<MessageModel>('messages');

  final conversationDataSource =
      ConversationLocalDataSourceImpl(
    conversationBox,
  );
  final messageDataSource =
      MessageLocalDataSourceImpl(messageBox);

  // Wire up repositories
  final conversationRepository =
      ConversationRepositoryImpl(
    conversationDataSource,
  );
  final messageRepository =
      MessageRepositoryImpl(messageDataSource);

  // AI remote data source
  final aiService = AIRemoteDataSourceImpl();

  runApp(
    MyApp(
      conversationRepository:
          conversationRepository,
      messageRepository: messageRepository,
      aiService: aiService,
    ),
  );
}

class MyApp extends StatelessWidget {
  final ConversationRepositoryImpl
      conversationRepository;
  final MessageRepositoryImpl messageRepository;
  final AIRemoteDataSourceImpl aiService;

  const MyApp({
    super.key,
    required this.conversationRepository,
    required this.messageRepository,
    required this.aiService,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ThemeBloc()
            ..add(LoadTheme()),
        ),
        BlocProvider(
          create: (_) => SettingsBloc()
            ..add(LoadSettings()),
        ),
        BlocProvider(
          create: (_) => ConversationBloc(
            conversationRepository,
          )..add(LoadConversations()),
        ),
        BlocProvider(
          create: (_) => ChatBloc(
            messageRepository,
            aiService,
          ),
        ),
      ],
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, themeState) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'AI Chat Assistant',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeState.isDarkMode
                ? ThemeMode.dark
                : ThemeMode.light,
            home: const ConversationScreen(),
          );
        },
      ),
    );
  }
}
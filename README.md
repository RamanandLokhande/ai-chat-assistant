# AI Chat Assistant

A Flutter mobile application that lets users have multi-turn conversations with AI language models via any OpenAI-compatible API provider (OpenRouter, OpenAI, Mistral, etc.).

Built as a 3-day internship assessment project demonstrating clean architecture, Bloc state management, and local persistence.

---

## Features

- **Multi-conversation management** — create, browse, and delete conversations
- **AI chat** — multi-turn context-aware conversations via any OpenAI-compatible provider
- **Markdown rendering** — AI responses support headings, lists, code blocks, and inline formatting
- **Message timestamps** — every message displays a formatted send time
- **Typing indicator** — animated dots while waiting for the AI response
- **Settings persistence** — provider URL, API key, and model saved to SharedPreferences
- **Dark mode** — toggle between light and dark themes, preference persisted across restarts
- **Conversation search** — filter conversations by title in real time
- **Offline support** — existing conversations and messages load without internet
- **Error handling** — friendly messages for auth failures, rate limits, timeouts, and no connectivity

---

## Architecture

This project follows **Clean Architecture** with three main layers:

```
lib/
├── core/
│   └── theme/          # App-wide ThemeData (light + dark)
│
├── data/
│   ├── datasources/
│   │   ├── local/      # Hive-backed conversation & message storage
│   │   └── remote/     # HTTP AI provider client
│   ├── models/         # Hive HiveObject models (generated adapters)
│   └── repositories/   # Repository implementations
│
├── domain/
│   ├── entities/       # Plain Dart classes (no framework dependencies)
│   ├── repositories/   # Abstract repository contracts
│   └── usecases/       # (reserved for future use-case extraction)
│
├── presentation/
│   ├── blocs/
│   │   ├── chat/           # ChatBloc — messages + AI calls
│   │   ├── conversation/   # ConversationBloc — CRUD on conversations
│   │   ├── settings/       # SettingsBloc — SharedPreferences persistence
│   │   └── theme/          # ThemeBloc — dark mode toggle
│   ├── screens/
│   │   ├── chat/           # Chat UI with markdown + typing indicator
│   │   ├── conversation/   # Conversation list with search
│   │   └── settings/       # Settings form + dark mode toggle
│   └── widgets/            # Shared reusable widgets
│
└── main.dart               # App entry point, DI wiring, MultiBlocProvider
```

---

## Bloc Architecture

| Bloc | Events | States |
|------|--------|--------|
| `ConversationBloc` | `LoadConversations`, `CreateConversation`, `DeleteConversation` | `ConversationInitial`, `ConversationLoading`, `ConversationLoaded`, `ConversationEmpty`, `ConversationError` |
| `ChatBloc` | `LoadMessages`, `SendMessage` | `ChatInitial`, `ChatLoading`, `ChatSending`, `ChatLoaded`, `ChatError` |
| `SettingsBloc` | `LoadSettings`, `SaveSettings` | `SettingsInitial`, `SettingsLoading`, `SettingsLoaded`, `SettingsError` |
| `ThemeBloc` | `LoadTheme`, `ToggleTheme` | `ThemeState(isDarkMode)` |

`SendMessage` carries `baseUrl`, `apiKey`, and `model` directly from the UI — ChatBloc reads live settings at send time and never holds credentials internally.

---

## Hive Storage Design

| Box | Model | typeId |
|-----|-------|--------|
| `conversations` | `ConversationModel` | 0 |
| `messages` | `MessageModel` | 1 |

Messages are keyed by their UUID `id` and filtered by `conversationId` at query time. Settings are stored separately in SharedPreferences (not Hive) because they are simple key-value pairs that do not need typed adapters.

---

## AI Provider Configuration

The app is **provider-agnostic**. Any API that implements the OpenAI Chat Completions spec (`POST /chat/completions`) works out of the box.

| Field | Example (OpenRouter) |
|-------|---------------------|
| Provider Name | OpenRouter |
| Base URL | `https://openrouter.ai/api/v1` |
| API Key | `sk-or-v1-...` |
| Model Name | `openai/gpt-4o-mini` |

Settings are entered in the app (Settings screen) and stored in SharedPreferences. **No API keys are hardcoded in the source code.**

---

## Setup Instructions

### Prerequisites

- Flutter 3.x or later (`flutter --version`)
- Dart SDK 3.11 or later
- An OpenAI-compatible API key (OpenRouter, OpenAI, etc.)

### Clone and Install

```bash
git clone https://github.com/your-username/ai_chat_assistant.git
cd ai_chat_assistant
flutter pub get
```

### Running the Project

```bash
flutter run
```

On first launch the app starts with no conversations. Open Settings (⚙ icon) and enter your AI provider details before starting a chat.

### Running on a specific device

```bash
flutter run -d android
flutter run -d ios
flutter run -d chrome   # Web
```

---

## Running Tests

```bash
flutter test
flutter analyze
```

---

## Screenshots

| Conversations | Chat | Settings |
|---|---|---|
| *(screenshot placeholder)* | *(screenshot placeholder)* | *(screenshot placeholder)* |

---

## Dependencies

| Package | Purpose |
|---------|---------|
| `flutter_bloc` | State management |
| `equatable` | Value equality for bloc states/events |
| `hive` + `hive_flutter` | Local NoSQL storage for conversations & messages |
| `shared_preferences` | Settings persistence |
| `http` | API requests |
| `flutter_markdown` | Render AI responses as markdown |
| `intl` | Date/time formatting |
| `uuid` | Unique ID generation |
| `path_provider` | File system paths for Hive |

---

## License

MIT

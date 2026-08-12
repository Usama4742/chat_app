# 💬 Chat App

A real-time Flutter chat application built with **Firebase Authentication** and **Cloud Firestore**. The app supports account creation, email/password login, discovering other registered users, one-to-one conversations, real-time messages, message replies, timestamps, chat management, and user/chat deletion.

**Brand:** Zenvyro Labs

---

## ✨ Features

### 🔐 Email & Password Authentication
- Create a new account with username, email, and password
- Login with an existing Firebase account
- User-friendly authentication error messages
- Logout support

### 👥 User Discovery / New Chat
- View other registered users in real time
- Display username and email
- Open a one-to-one conversation
- Create a deterministic chat ID for each pair of users
- Remove a user from the New Chat list

### 💬 Real-Time One-to-One Chat
- Send text messages through Cloud Firestore
- Messages update in real time
- Sender/receiver information stored with each message
- Automatic message timestamps
- Last-message preview and last-message time on the Chats screen

### ↩️ Message Reply
- Long-press a message to open message actions
- Reply to an existing message
- Display the replied-to message inside the message bubble
- Cancel a pending reply before sending

### 🗑️ Chat Management
- Delete a complete conversation from the Chats screen
- Confirmation dialog before deletion
- Removes the chat document and its message subcollection

### 🎨 Material 3 UI
- Material 3 theme
- Deep-purple based visual style
- Responsive Flutter widgets for authentication, chat lists, users, conversations, and message composition

---

## 🛠️ Tech Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform application framework |
| Dart | Application programming language |
| Firebase Core | Firebase initialization |
| Firebase Authentication | Email/password authentication |
| Cloud Firestore | Real-time users, chats, and messages |
| Firebase Storage | Firebase storage dependency included in the project |
| Intl | Message and chat timestamp formatting |
| Material 3 | Application UI and theming |

---

## 📱 Screenshots

### Authentication

| Sign Up | Login |
|---|---|
| <img src="docs/screenshots/signup.png" width="280"> | <img src="docs/screenshots/login.png" width="280"> |

### Chats & New Chat

| Chats | New Chat |
|---|---|
| <img src="docs/screenshots/chats.png" width="280"> | <img src="docs/screenshots/new-chat.png" width="280"> |

### Conversation & Delete Dialog

| Conversation | Delete User |
|---|---|
| <img src="docs/screenshots/conversation.png" width="280"> | <img src="docs/screenshots/delete-user-dialog.png" width="280"> |

---

## 🏗️ Project Structure

```
chat_app/
├── android/
├── ios/
├── linux/
├── macos/
├── web/
├── windows/
├── docs/
│   └── screenshots/
├── lib/
│   ├── assets/
│   │   └── l0g0.png
│   ├── screens/
│   │   ├── auth.dart
│   │   ├── chat.dart
│   │   ├── chat_conversation.dart
│   │   └── user_screen.dart
│   ├── widgets/
│   │   ├── chat_messages.dart
│   │   ├── emoji_picker.dart
│   │   ├── message_bubble.dart
│   │   ├── new_messages.dart
│   │   └── user_image_picker.dart
│   ├── firebase_options.dart
│   └── main.dart
├── test/
├── firebase.json
├── pubspec.yaml
└── README.md
```

---

## 🔥 Firebase Data Model

The app uses Cloud Firestore for user and chat data.

### `users`
Each registered user has a document using their Firebase Authentication UID:

```
users/{uid}
```

Example fields: `username`, `email`, `ImageURL`, `createdAt`

### `chats`
A private conversation is stored using a deterministic chat ID generated from the two participant UIDs:

```
chats/{chatId}
```

Example fields: `participants`, `lastMessage`, `lastMessageAt`, `participantNames`, `participantImages`

### `messages`
Messages are stored under the corresponding chat:

```
chats/{chatId}/messages/{messageId}
```

Example fields: `text`, `senderId`, `receiverId`, `senderName`, `createdAt`, `replyTo`

This structure allows the Chats screen to listen to conversations belonging to the currently authenticated user, and allows the Conversation screen to stream messages in real time.

---

## 🚀 Getting Started

### 1. Clone the repository
```bash
git clone https://github.com/Usama4742/chat_app.git
cd chat_app
```

### 2. Install dependencies
```bash
flutter pub get
```

### 3. Configure Firebase
Create/configure a Firebase project and connect it to the Flutter application.

The project initializes Firebase using:
```dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

The repository contains `lib/firebase_options.dart`, which is generated/configured for Firebase platforms.

Make sure the Firebase project has:
- Firebase Authentication enabled
- Email/Password sign-in method enabled
- Cloud Firestore enabled
- Appropriate Firestore security rules configured for authenticated users

### 4. Run the application
```bash
flutter run
```

You can also select a specific connected device:
```bash
flutter devices
flutter run -d <device-id>
```

---

## 🔐 Authentication Flow

The application starts at the authentication screen.

**Sign Up**
1. User enters a username
2. User enters an email address
3. User enters a password
4. Firebase Authentication creates the account
5. A corresponding document is created in `users/{uid}`
6. The user is taken to the Chats screen

**Login**
1. User enters email and password
2. Firebase Authentication validates the credentials
3. The user is taken directly to the Chats screen

**Logout**
The Chats screen provides a logout action that signs the user out of Firebase Authentication and returns them to the authentication screen.

---

## 💬 Messaging Flow

When a user starts a conversation:
1. The current user's UID and the other user's UID are sorted
2. A deterministic chat ID is generated
3. Messages are stored under `chats/{chatId}/messages`
4. The chat document stores participants and the latest message information
5. Both users receive Firestore stream updates in real time
6. The Chats screen displays the latest message and timestamp

---

## 🗑️ Deleting a Chat

Deleting a conversation asks for confirmation first. After confirmation, the application:
1. Reads the chat's messages
2. Deletes the message documents using a Firestore batch
3. Deletes the parent chat document
4. Shows a confirmation message

> **Note:** For large conversations, production applications should consider a server-side deletion strategy or paginated/batched cleanup rather than loading every message into a single client-side operation.

---

## 🛡️ Firestore Security

For production use, do not rely on client-side checks alone. Configure Firestore Security Rules so users can only:
- Read/write their own user profile where appropriate
- Read conversations in which they are participants
- Create/read/update messages belonging to conversations they participate in
- Prevent unauthorized users from deleting or modifying other users' data

A typical production rule design should validate the authenticated user's UID against the relevant `participants`, `senderId`, and document ownership fields.

---

## 📦 Main Dependencies

- `firebase_core`
- `firebase_auth`
- `firebase_storage`
- `cloud_firestore`
- `intl`
- `cupertino_icons`
- `flutter_lints`

Run `flutter pub get` after changing dependencies.

---

## 🧪 Testing

Run Flutter's test suite:
```bash
flutter test
```

For static analysis:
```bash
flutter analyze
```

---

## 🔧 Useful Flutter Commands

```bash
# Install dependencies
flutter pub get

# Check connected devices
flutter devices

# Run the app
flutter run

# Analyze the project
flutter analyze

# Run tests
flutter test

# Build Android APK
flutter build apk
```

---

## 📌 Current Scope

This project currently focuses on private one-to-one text conversations. The repository contains commented-out widget experiments for features such as image picking and emoji selection, but those are not presented as active production features in the current implementation.

Potential future enhancements include:
- 📷 Profile image upload
- 🖼️ Image/file messages
- 😀 Full emoji picker
- 🔔 Push notifications
- 👀 Online/offline presence
- ✍️ Typing indicators
- ✅ Message read/delivery status
- 🔎 User/chat search
- 🛡️ Stronger Firestore security rules
- 🧹 Server-side conversation cleanup
- 📱 Better empty/loading/error states
- 🌙 Dark mode

---

## 👨‍💻 Author

**Usama** — Zenvyro Labs
GitHub: [Usama4742](https://github.com/Usama4742)

## 📄 License

No explicit open-source license is currently specified in the repository. If this project is intended for public reuse, add a `LICENSE` file with the terms under which others may use, modify, and distribute the project.

## 🔗 Repository

[View the Chat App repository on GitHub](https://github.com/Usama4742/chat_app)

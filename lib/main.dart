import 'package:chat_app/screens/chat_screen.dart';
import 'package:chat_app/screens/login.dart';
import 'package:chat_app/screens/signup.dart';
import 'package:chat_app/screens/welcome.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Try to initialize once
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: '<<API_KEY from GoogleService-Info.plist>>',
        appId: '<<GOOGLE_APP_ID>>',
        projectId: 'chatapp-3892a',
        messagingSenderId: '<<GCM_SENDER_ID>>',
        iosBundleId: 'com.fredomx.chatApp',
      ),
    );
  } on FirebaseException catch (e) {
    // If a default app already exists (e.g., after hot restart), ignore it
    if (e.code != 'duplicate-app') rethrow;
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chat App',
      theme: ThemeData(colorScheme: const ColorScheme.dark()),
      home: const WelcomeScreen(title: 'Chat app'),
      initialRoute: WelcomeScreen.id,
      routes: {
        WelcomeScreen.id: (context) => const WelcomeScreen(title: 'Chat app'),
        LoginScreen.id: (context) => const LoginScreen(),
        SignupScreen.id: (context) => const SignupScreen(),
        ChatScreen.id: (context) => const ChatScreen(),
      },
    );
  }
}

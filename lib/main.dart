import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'auth_gate.dart';
import 'services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyB7JkW9qAElV-F_KvuKiZ9MfIEKUjeDXAY",
        authDomain: "chat-online-9da63.firebaseapp.com",
        projectId: "chat-online-9da63",
        storageBucket: "chat-online-9da63.appspot.com",
        messagingSenderId: "622927176973",
        appId: "1:622927176973:web:67f685bbcc9ce395c37c44",
      ),
    );
  } else {
    await Firebase.initializeApp();
  }

  runApp(const MyApp());
}

/// 🔥 CHUYỂN SANG STATEFUL + OBSERVER
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp>
    with WidgetsBindingObserver {

  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    /// ✅ AUTO LOGIN → SET ONLINE
    _authService.setOnline();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _authService.setOffline();
    super.dispose();
  }

  /// 🔥 BẮT TRẠNG THÁI APP
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _authService.setOnline();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      _authService.setOffline();
    }
  }

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Chat Online',
      home: AuthGate(), // ✅ AUTO LOGIN
    );
  }
}

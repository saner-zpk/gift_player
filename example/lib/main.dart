import 'package:flutter/material.dart';
import 'chat/chat_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Boost image cache to ~500MB to hold the animation frames (approx 450MB)
  PaintingBinding.instance.imageCache.maximumSizeBytes = 500 * 1024 * 1024; 
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Gift Chat Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const ChatPage(),
    );
  }
}


// Moved to gift_model.dart & gift_effect_overlay.dart

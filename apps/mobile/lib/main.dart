import 'package:flutter/material.dart';

void main() {
  runApp(PhoneCamApp());
}

class PhoneCamApp extends StatelessWidget {
  const PhoneCamApp({super.key}); // <-- const constructor
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PhoneCam',
      home: Scaffold(
        appBar: AppBar(title: Text('PhoneCam (placeholder)')),
        body: Center(child: Text('Replace with real camera + webrtc code')),
      ),
    );
  }
}

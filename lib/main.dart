import 'package:flutter/material.dart';

import 'pages/home_page.dart';

void main() {
  runApp(const AmpereWise());
}

class AmpereWise extends StatelessWidget {
  const AmpereWise({super.key});

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFF0B1220);
    const tealAccent = Color(0xFF00D6A0);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AmpereWise',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: bgColor,
        colorScheme: const ColorScheme.dark(
          primary: tealAccent,
          secondary: tealAccent,
        ),
      ),
      home: const HomePage(),
    );
  }
}

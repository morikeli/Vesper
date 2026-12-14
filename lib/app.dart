import 'package:flutter/material.dart';

import 'shared/theme/app_theme.dart';

class VesperApp extends StatelessWidget {
  const VesperApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vesper',

      debugShowCheckedModeBanner: false,

      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,

      themeMode: ThemeMode.system,

      home: const Scaffold(body: Center(child: Text('Welcome to Vesper'))),
    );
  }
}

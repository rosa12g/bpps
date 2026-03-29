import 'package:flutter/material.dart';
import 'package:flutter_ble_messenger/view/pages/welcome.dart';
import 'package:flutter_ble_messenger/view/widgets/common/custom_scroll_behavior.dart';
import 'package:get/get.dart';

void main() => runApp(MyApp());

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    final baseTheme = ThemeData.light();
    return GetMaterialApp(
      defaultTransition: Transition.native,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6c65f8),
          primary: const Color(0xFF6c65f8),
          secondary: const Color(0xFF69f0ae),
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: Colors.white,
        textTheme: baseTheme.textTheme.apply(bodyColor: Colors.black54),
      ),
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        return ScrollConfiguration(
          behavior: CustomScrollBehavior(),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: Welcome(),
    );
  }
}

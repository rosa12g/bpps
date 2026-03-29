import 'package:flutter/material.dart';

class SectionHeaderText extends StatelessWidget {
  final String headerText;

  const SectionHeaderText({super.key, required this.headerText});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 20.0),
        Text(
          headerText,
          style: const TextStyle(fontSize: 24),
        ),
        const SizedBox(height: 10.0),
      ],
    );
  }
}

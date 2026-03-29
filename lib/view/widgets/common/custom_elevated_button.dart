import 'package:flutter/material.dart';

Widget customElevatedButton({
  required BuildContext context,
  required String label,
  required void Function() callback,
  required double fontSize,
}) {
  final secondary = Theme.of(context).colorScheme.secondary;
  return SizedBox(
    child: ElevatedButton(
      style: ButtonStyle(
        shape: WidgetStateProperty.resolveWith(
          (states) => RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (_) => secondary,
        ),
        textStyle: WidgetStateProperty.resolveWith(
          (states) => const TextStyle(color: Colors.black54),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Text(
          label,
          style: TextStyle(fontSize: fontSize, color: Colors.black54),
        ),
      ),
      onPressed: callback,
    ),
  );
}

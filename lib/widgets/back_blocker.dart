import 'package:flutter/material.dart';

class BackBlocker extends StatelessWidget {
  const BackBlocker({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PopScope(canPop: false, child: child);
  }
}

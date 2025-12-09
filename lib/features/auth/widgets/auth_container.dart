import 'package:flutter/material.dart';

/// Container widget for auth screens - can be used for consistent styling
class AuthContainer extends StatelessWidget {
  final Widget child;

  const AuthContainer({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: child,
    );
  }
}

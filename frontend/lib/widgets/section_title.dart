import 'package:flutter/material.dart';

/// Titre de section réutilisable (Design System).
///
/// Style unique basé sur `textTheme.titleMedium` (18 / w700 / textTitle), afin
/// d'être identique dans tous les écrans (dashboards, etc.).
class SectionTitle extends StatelessWidget {
  final String text;

  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleMedium,
    );
  }
}

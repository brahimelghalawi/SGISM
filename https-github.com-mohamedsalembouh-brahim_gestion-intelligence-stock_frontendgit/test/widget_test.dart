// Tests de fumée : garantissent que l'application compile et que les
// composants de base s'affichent (sans dépendre du réseau).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stock_mobile/main.dart';
import 'package:stock_mobile/widgets/empty_state.dart';

void main() {
  test('StockMobileApp est bien défini', () {
    // Référence l'application pour garantir la compilation de tout l'arbre.
    expect(StockMobileApp, isNotNull);
  });

  testWidgets('EmptyState affiche son titre', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: EmptyState(title: 'Aucune donnée')),
      ),
    );
    expect(find.text('Aucune donnée'), findsOneWidget);
  });
}

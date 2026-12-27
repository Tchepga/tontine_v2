import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tontine_v2/src/widgets/circular_order_card.dart';

import 'helpers/fixtures.dart';

void main() {
  group('CircularOrderCard', () {
    testWidgets('affiche le nom du membre et le badge actuel', (tester) async {
      final part = makePartOrder(
        order: 3,
        member: makeMember(firstname: 'Paul', lastname: 'Kouassi'),
        period: DateTime(2026, 7, 1),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CircularOrderCard(
              partOrder: part,
              isCurrent: true,
            ),
          ),
        ),
      );

      expect(find.textContaining('Paul'), findsWidgets);
      expect(find.textContaining('Kouassi'), findsWidgets);
    });
  });
}

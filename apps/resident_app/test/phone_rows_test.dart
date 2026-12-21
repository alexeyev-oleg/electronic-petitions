// Stage 7.3a2: every row of the resident lists can be reached on a phone (360 x 640 dp).
//
// A test on a tall screen draws every row at once, so a row that cannot be scrolled to, or that a panel
// covers, still "exists". Here each list is dragged by a finger-like gesture on a phone-sized screen
// and a row counts only when a tap at the centre of its visible part lands on it
// (helper: support/count_rows.dart). The expected titles are read from shared/mock/seed.json.
import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resident_app/core/widgets/user_text.dart';
import 'package:resident_app/features/home/presentation/widgets/recommended_strip.dart';
import 'package:resident_app/features/notifications/presentation/widgets/notification_row.dart';
import 'package:resident_app/features/petitions/presentation/widgets/petition_list_card.dart';
import 'package:resident_app/features/requests/presentation/screens/my_requests_screen.dart';

import 'support/app_harness.dart';
import 'support/count_rows.dart';

Map<String, dynamic> _seed() =>
    jsonDecode(File('../../shared/mock/seed.json').readAsStringSync())
        as Map<String, dynamic>;

Set<String> _titles(String list, String code, [bool Function(Map)? where]) => {
  for (final item in (_seed()[list] as List).cast<Map<String, dynamic>>())
    if (where == null || where(item)) (item['title'] as Map)[code] as String,
};

/// The Text inside the title widget of a card (the first Text of a card can be a category chip).
final _userTextInside = find.descendant(
  of: find.byType(UserText),
  matching: find.byType(Text),
);

void main() {
  test('the titles of the demo data differ inside one language', () {
    // Rows are told apart by their title, so a repeat would hide a missing row.
    for (final code in testLocales) {
      for (final list in [
        'petitions',
        'complaints',
        'enforcement',
        'notifications',
      ]) {
        final items = (_seed()[list] as List).length;
        expect(_titles(list, code).length, items, reason: '$list / $code');
      }
    }
  });

  for (final code in testLocales) {
    testWidgets('all petitions are reachable on a phone ($code)', (
      tester,
    ) async {
      await startResident(tester, code, route: '/petitions');
      final rows = await rowsOnScreen(
        tester,
        find.byType(PetitionListCard),
        titleWithin: _userTextInside,
      );
      final expected = _titles('petitions', code);
      expect(expected, hasLength(7));
      expect(rows.present, expected);
      expect(rows.reachable, expected);
    });

    testWidgets('all requests are reachable on a phone ($code)', (
      tester,
    ) async {
      await startResident(tester, code, route: '/requests');
      final rows = await rowsOnScreen(tester, find.byType(RequestCard));
      // Two own initiatives (flag in the seed), 3 complaints, 4 violation reports.
      final expected = {
        ..._titles('petitions', code, (p) => p['isOwnedByCurrentUser'] == true),
        ..._titles('complaints', code),
        ..._titles('enforcement', code),
      };
      expect(expected, hasLength(9));
      expect(rows.present, expected);
      expect(rows.reachable, expected);
    });

    testWidgets('all notifications are reachable on a phone ($code)', (
      tester,
    ) async {
      await startResident(tester, code, route: '/home/inbox');
      final rows = await rowsOnScreen(tester, find.byType(NotificationRow));
      final expected = _titles('notifications', code);
      expect(expected, hasLength(3));
      expect(rows.present, expected);
      expect(rows.reachable, expected);
    });

    testWidgets('the recommended strip is reachable by swiping ($code)', (
      tester,
    ) async {
      await startResident(tester, code, route: '/home');
      final rows = await rowsOnScreen(
        tester,
        find.byType(RecommendedCard),
        axis: Axis.horizontal,
        titleWithin: _userTextInside,
      );
      // Published initiatives, at most 5 ("Recommended for you", resident-app-architecture.md).
      final expected = _titles(
        'petitions',
        code,
        (p) => p['status'] == 'published',
      );
      expect(expected.length, inInclusiveRange(1, 5));
      expect(rows.present, expected);
      expect(rows.reachable, expected);
    });
  }
}

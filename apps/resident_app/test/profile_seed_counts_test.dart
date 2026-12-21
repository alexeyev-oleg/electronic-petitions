// Stage 7.3a2: the three counters of the profile are counted again from the demo data and from the
// rules of the docs, not with the expressions of the app, and each number is checked against the rows
// of the list it opens (docs/mobile/user-guides/profile-and-settings.md: "Each number equals the rows
// of the list it opens").
//
// The real repositories run on the real assets/mock/seed.json (no fakes), on a phone-sized screen.
//
// Rules used here, and where they come from:
//  - Supported = initiatives the resident has signed (docs: "initiatives you have supported").
//    The seed has no signatures of the current user (no `signedByCurrentUser` field on any initiative).
//  - Created = the resident's own initiatives, drafts included (docs). The seed marks them with
//    `isOwnedByCurrentUser`; the docs have no separate sentence about this flag.
//  - Requests = complaints plus violation reports (docs). The seed has no author field on complaints
//    or violation reports, so all of them are the resident's: the docs say nothing about other people's
//    complaints, and the seed has none.
import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resident_app/core/widgets/user_text.dart';
import 'package:resident_app/features/petitions/application/petitions_controller.dart';
import 'package:resident_app/features/petitions/presentation/widgets/petition_list_card.dart';
import 'package:resident_app/features/requests/presentation/screens/my_requests_screen.dart';

import 'support/app_harness.dart';
import 'support/count_rows.dart';

Map<String, dynamic> _seed() =>
    jsonDecode(File('../../shared/mock/seed.json').readAsStringSync())
        as Map<String, dynamic>;

List<Map<String, dynamic>> _list(String name) =>
    (_seed()[name] as List).cast<Map<String, dynamic>>();

Set<String> _titles(
  String name,
  String code, [
  bool Function(Map<String, dynamic>)? where,
]) => {
  for (final item in _list(name))
    if (where == null || where(item)) (item['title'] as Map)[code] as String,
};

final _userTextInside = find.descendant(
  of: find.byType(UserText),
  matching: find.byType(Text),
);

int _counter(WidgetTester tester, String key) {
  final text = tester
      .widget<Text>(
        find
            .descendant(of: find.byKey(Key(key)), matching: find.byType(Text))
            .first,
      )
      .data!;
  // The number is wrapped in direction marks; only the digits are the value.
  return int.parse(text.replaceAll(RegExp(r'\D'), ''));
}

void main() {
  test('the demo data holds what the counters are checked against', () {
    // 3 complaints and 4 violation reports, none of them with an author field: all are the resident's.
    expect(_list('complaints'), hasLength(3));
    expect(_list('enforcement'), hasLength(4));
    for (final item in [..._list('complaints'), ..._list('enforcement')]) {
      expect(
        item.keys.where(
          (k) => k.toLowerCase().contains('owner') || k.contains('author'),
        ),
        isEmpty,
        reason:
            '${item['id']} has an owner field: the rule for Requests must be revisited',
      );
    }
    // Own initiatives by the seed flag: p2 (on moderation) and p4 (a draft).
    expect(
      _list(
        'petitions',
      ).where((p) => p['isOwnedByCurrentUser'] == true).map((p) => p['id']),
      ['p2', 'p4'],
    );
    // Nobody has signed anything yet: the seed has no signature of the current user at all.
    expect(
      _list('petitions').where((p) => p.containsKey('signedByCurrentUser')),
      isEmpty,
    );
  });

  for (final code in testLocales) {
    testWidgets('profile counters equal the data and the lists they open ($code)', (
      tester,
    ) async {
      final app = await startResident(tester, code, route: '/profile');

      // Counted from the seed, with the rules above.
      final created = _list(
        'petitions',
      ).where((p) => p['isOwnedByCurrentUser'] == true).length;
      final requests = _list('complaints').length + _list('enforcement').length;
      expect(created, 2);
      expect(requests, 7);

      expect(_counter(tester, 'counter-created'), created);
      expect(_counter(tester, 'counter-requests'), requests);
      // Not an empty read: the controller really holds the 7 initiatives, and none is signed.
      final petitions = app.container.read(petitionsControllerProvider);
      expect(petitions.petitions, hasLength(7));
      expect(petitions.petitions.where((p) => p.signedByCurrentUser), isEmpty);
      expect(_counter(tester, 'counter-supported'), 0);

      // "Created" opens the own initiatives; "Requests" opens complaints and violations together.
      await tester.tap(find.byKey(const Key('counter-created')));
      await settle(tester);
      var rows = await rowsOnScreen(tester, find.byType(RequestCard));
      expect(
        rows.reachable,
        _titles('petitions', code, (p) => p['isOwnedByCurrentUser'] == true),
      );
      expect(rows.reachable, hasLength(created));

      await app.open('/profile');
      await tester.tap(find.byKey(const Key('counter-requests')));
      await settle(tester);
      rows = await rowsOnScreen(tester, find.byType(RequestCard));
      expect(rows.reachable, {
        ..._titles('complaints', code),
        ..._titles('enforcement', code),
      });
      expect(rows.reachable, hasLength(requests));

      // Signing the first initiative makes "Supported" exactly 1, and the list it opens has 1 row.
      await app.open('/profile');
      final signed = await tester.runAsync(() => petitions.signPetition('p1'));
      expect(signed, isNotNull, reason: 'p1 could be signed');
      await settle(tester);
      expect(_counter(tester, 'counter-supported'), 1);
      expect(_counter(tester, 'counter-created'), created);
      expect(_counter(tester, 'counter-requests'), requests);
      await tester.tap(find.byKey(const Key('counter-supported')));
      await settle(tester);
      final supported = await rowsOnScreen(
        tester,
        find.byType(PetitionListCard),
        titleWithin: _userTextInside,
      );
      expect(
        supported.reachable,
        _titles('petitions', code, (p) => p['id'] == 'p1'),
      );
    });
  }
}

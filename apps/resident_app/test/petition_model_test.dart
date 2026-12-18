// Stage 4.0: the resident Petition model reads the seed fields of version 1.8.0
// (category, cover, official response, rejection reason, moderator note, number,
// district, collection end, status history) and survives records that lack them.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resident_app/app/localization/app_localizations.dart';
import 'package:resident_app/features/petitions/application/petition.dart';

Map<String, dynamic> _minimal() => {
  'id': 'x1',
  'title': {'ru': 'Название', 'en': 'Title'},
  'summary': {'ru': 'Описание', 'en': 'Summary'},
  'status': 'published',
};

void main() {
  test('a record with every 1.8.0 field is read in full', () {
    final petition = Petition.fromJson({
      ..._minimal(),
      'category': 'transport',
      'coverImage': 'media/x1-cover.png',
      'officialResponse': {'ru': 'Ответ', 'en': 'Answer'},
      'rejectionReason': {'ru': 'Причина', 'en': 'Reason'},
      'moderationNote': {'ru': 'Заметка'},
      'number': '2026-0042',
      'district': {'ru': 'Хайфа, Адар', 'en': 'Haifa, Hadar'},
      'collectUntil': '2027-03-01',
      'statusHistory': [
        {'status': 'moderation_review', 'at': '2026-11-03T09:00:00Z'},
        {'status': 'published', 'at': '2026-11-05T10:30:00Z'},
      ],
    });
    expect(petition.category, 'transport');
    expect(petition.coverImage, 'media/x1-cover.png');
    expect(petition.officialResponse!.resolve('ru'), 'Ответ');
    expect(petition.rejectionReason!.resolve('en'), 'Reason');
    expect(petition.moderationNote!.resolve('ru'), 'Заметка');
    expect(petition.number, '2026-0042');
    expect(petition.district!.resolve('en'), 'Haifa, Hadar');
    expect(petition.collectUntil, DateTime(2027, 3, 1));
    expect(petition.statusHistory.map((e) => e.status), [
      'moderation_review',
      'published',
    ]);
    expect(petition.statusHistory.last.at, DateTime.utc(2026, 11, 5, 10, 30));
  });

  test('a record without the new fields gets empty values, not errors', () {
    final petition = Petition.fromJson(_minimal());
    expect(petition.category, isNull);
    expect(petition.coverImage, isNull);
    expect(petition.officialResponse, isNull);
    expect(petition.rejectionReason, isNull);
    expect(petition.moderationNote, isNull);
    expect(petition.number, isNull);
    expect(petition.district, isNull);
    expect(petition.collectUntil, isNull);
    expect(petition.statusHistory, isEmpty);
  });

  test('null, empty and malformed values count as absent', () {
    final petition = Petition.fromJson({
      ..._minimal(),
      'category': '',
      'coverImage': null,
      'officialResponse': null,
      'rejectionReason': <String, String>{},
      'moderationNote': 5,
      'number': '  ',
      'district': <String, String>{'ru': ''},
      'collectUntil': 'not a date',
      'statusHistory': [
        {'status': 'published', 'at': 'broken'},
        {'at': '2026-11-05T10:30:00Z'},
        'text',
        {'status': 'published', 'at': '2026-11-05T10:30:00Z'},
      ],
    });
    expect(petition.category, isNull);
    expect(petition.coverImage, isNull);
    expect(petition.officialResponse, isNull);
    expect(petition.rejectionReason, isNull);
    expect(petition.moderationNote, isNull);
    expect(petition.number, isNull);
    expect(petition.district, isNull);
    expect(petition.collectUntil, isNull);
    expect(petition.statusHistory, hasLength(1));
  });

  test('toJson and fromJson keep the new fields; absent ones stay out', () {
    final full = Petition.fromJson({
      ..._minimal(),
      'category': 'transport',
      'number': '2026-0042',
      'district': {'ru': 'Хайфа, Адар'},
      'collectUntil': '2027-03-01',
      'officialResponse': {'ru': 'Ответ'},
      'statusHistory': [
        {'status': 'published', 'at': '2026-11-05T10:30:00Z'},
      ],
    });
    final again = Petition.fromJson(
      jsonDecode(jsonEncode(full.toJson())) as Map<String, dynamic>,
    );
    expect(again.number, '2026-0042');
    expect(again.category, 'transport');
    expect(again.district!.resolve('ru'), 'Хайфа, Адар');
    expect(again.collectUntil, DateTime(2027, 3, 1));
    expect(full.toJson()['collectUntil'], '2027-03-01');
    expect(again.officialResponse!.resolve('ru'), 'Ответ');
    expect(again.statusHistory.single.status, 'published');

    final bare = Petition.fromJson(_minimal()).toJson();
    for (final key in [
      'category',
      'coverImage',
      'officialResponse',
      'rejectionReason',
      'moderationNote',
      'number',
      'district',
      'collectUntil',
      'statusHistory',
    ]) {
      expect(bare.containsKey(key), isFalse, reason: key);
    }
  });

  test('copyWith changes only the signature fields', () {
    final petition = Petition.fromJson({
      ..._minimal(),
      'number': '2026-0042',
      'coverImage': 'media/x1-cover.png',
      'signatureCount': 10,
      'statusHistory': [
        {'status': 'published', 'at': '2026-11-05T10:30:00Z'},
      ],
    });
    final signed = petition.copyWith(
      signatureCount: 11,
      signedByCurrentUser: true,
    );
    expect(signed.signatureCount, 11);
    expect(signed.signedByCurrentUser, isTrue);
    expect(signed.number, '2026-0042');
    expect(signed.coverImage, 'media/x1-cover.png');
    expect(signed.statusHistory, hasLength(1));
  });

  group('shared demo data (shared/mock/seed.json)', () {
    final seed =
        jsonDecode(File('../../shared/mock/seed.json').readAsStringSync())
            as Map<String, dynamic>;
    final petitions = [
      for (final item in seed['petitions'] as List<dynamic>)
        Petition.fromJson(item as Map<String, dynamic>),
    ];

    test(
      'has p1..p7 and every one reads with number, district, collection end',
      () {
        expect(petitions.map((p) => p.id), [
          'p1',
          'p2',
          'p3',
          'p4',
          'p5',
          'p6',
          'p7',
        ]);
        for (final p in petitions) {
          expect(p.number, matches(RegExp(r'^2026-\d{4}$')), reason: p.id);
          expect(p.collectUntil, isNotNull, reason: p.id);
          expect(p.statusHistory, isNotEmpty, reason: p.id);
          for (final lang in ['ru', 'en', 'he', 'ar']) {
            expect(
              p.district!.values[lang],
              isNotEmpty,
              reason: '${p.id} $lang',
            );
          }
          expect(
            p.coverImage,
            matches(RegExp(r'^media/p\d-[a-z-]+\.png$')),
            reason: p.id,
          );
        }
        expect(petitions.map((p) => p.number).toSet(), hasLength(7));
      },
    );

    test('status history agrees with submittedAt and the current status', () {
      for (final p in petitions) {
        final dates = p.statusHistory.map((e) => e.at).toList();
        for (var i = 1; i < dates.length; i++) {
          expect(dates[i].isAfter(dates[i - 1]), isTrue, reason: p.id);
        }
        expect(p.statusHistory.first.at, p.submittedAt, reason: p.id);
        expect(p.statusHistory.last.status, p.status, reason: p.id);
      }
    });

    test('collection of published petitions ends in 2027', () {
      for (final p in petitions.where((p) => p.status == 'published')) {
        expect(p.collectUntil!.year, 2027, reason: p.id);
      }
    });

    test('p7 is in municipal review with the goal reached', () {
      final p7 = petitions.last;
      expect(p7.status, 'municipal_review');
      expect(p7.signatureCount, greaterThanOrEqualTo(p7.signatureGoal));
      expect(p7.category, 'blagoustroystvo');
      expect(p7.district!.values['en'], 'Haifa, Hadar');
    });

    test('official response and rejection reason come with the seed', () {
      final byId = {for (final p in petitions) p.id: p};
      expect(byId['p3']!.officialResponse, isNotNull);
      expect(byId['p5']!.officialResponse, isNotNull);
      expect(byId['p6']!.rejectionReason, isNotNull);
      expect(byId['p1']!.officialResponse, isNull);
    });

    test('every status of the seed has a label in every language', () {
      for (final lang in ['ru', 'en', 'he', 'ar']) {
        final l10n = AppLocalizations(Locale(lang));
        for (final p in petitions) {
          final label = l10n.localizedStatus(p.status);
          expect(
            label,
            isNot(AppLocalizations.unknownStatusLabel),
            reason: '${p.status} $lang',
          );
          expect(label, isNot(p.status), reason: '${p.status} $lang');
        }
      }
    });
  });
}

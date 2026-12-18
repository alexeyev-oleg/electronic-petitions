// QA regression for stage 2 (T2.1 / T2.2): every string the app can show, in every
// language, is free of developer jargon and written in the right script.
//
// Source of truth for terms and exceptions: tests/content/glossary.json (shared with the
// web Playwright scanner). Matching rules (glossary "matching"):
//   Latin terms   — case-insensitive whole word; "MOD-", "W1..W3" as token prefix;
//   Cyrillic      — case-insensitive prefix at word start;
//   Hebrew/Arabic — substring;
//   ru/he/ar      — any other Latin word is a finding unless allowed (case-sensitive);
//   skipped       — {placeholders}, e-mail addresses, tokens with digits (numbers, IDs).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';
import 'package:resident_app/shared/models/kyc_status.dart';
import 'package:resident_app/app/localization/app_localizations.dart';

const _app = 'resident';
const _locales = ['en', 'he', 'ru', 'ar'];

final Map<String, dynamic> _glossary =
    jsonDecode(File('../../tests/content/glossary.json').readAsStringSync())
        as Map<String, dynamic>;

List<String> _list(dynamic v) => (v as List? ?? const []).cast<String>();

const _latin = r'A-Za-zÀ-ɏ';
const _cyr = r'Ѐ-ӿ';
const _heAr = r'֐-׿؀-ۿݐ-ݿיִ-﷿ﹰ-﻿';
final _hasLatin = RegExp('[$_latin]');
final _hasCyr = RegExp('[$_cyr]');
const _wordChar = r'\p{L}\p{N}';

String _esc(String s) => RegExp.escape(s);

RegExp _termRegex(String term) {
  if (RegExp(r'^(MOD-|W\d)$', caseSensitive: false).hasMatch(term)) {
    return RegExp(
      '(?<![$_wordChar])${_esc(term)}',
      caseSensitive: false,
      unicode: true,
    );
  }
  if (_hasLatin.hasMatch(term)) {
    return RegExp(
      '(?<![$_wordChar])${_esc(term)}(?![$_wordChar])',
      caseSensitive: false,
      unicode: true,
    );
  }
  if (_hasCyr.hasMatch(term)) {
    return RegExp(
      '(?<![$_wordChar])${_esc(term)}',
      caseSensitive: false,
      unicode: true,
    );
  }
  return RegExp(_esc(term), unicode: true);
}

String _clean(String value) => value
    .replaceAll(RegExp(r'\{[A-Za-z0-9_]+\}'), ' ')
    .replaceAll(
      RegExp(r'[\p{L}\p{N}._%+\-]+@[\p{L}\p{N}.\-]+', unicode: true),
      ' ',
    );

List<String> jargonIn(String raw, String locale) {
  final text = _clean(raw);
  final terms = _glossary['terms'] as Map<String, dynamic>;
  final all = [..._list(terms['all']), ..._list(terms[locale])];
  final found = <String>[];
  for (final t in all) {
    if (_termRegex(t).hasMatch(text)) found.add(t);
  }
  final latinRule = _glossary['latinInNonEnglish'] as Map<String, dynamic>;
  if (_list(latinRule['locales']).contains(locale)) {
    var rest = text;
    final allow = _list(latinRule['allow'])
      ..sort((a, b) => b.length.compareTo(a.length));
    for (final a in allow) {
      rest = rest.replaceAll(
        RegExp('(?<![$_wordChar.])${_esc(a)}(?![$_wordChar])', unicode: true),
        ' ',
      );
    }
    final termRes = all.where(_hasLatin.hasMatch).map(_termRegex).toList();
    for (final m in RegExp(
      r'[\p{L}\p{N}_+.\-]+',
      unicode: true,
    ).allMatches(rest)) {
      final token = m.group(0)!.replaceAll(RegExp(r'^[.\-]+|[.\-]+$'), '');
      if (!_hasLatin.hasMatch(token) || RegExp(r'\d').hasMatch(token)) continue;
      if (termRes.any((re) => re.hasMatch(token))) continue;
      found.add('latin:$token');
    }
  }
  return found;
}

List<String> foreignScriptIn(String raw, String locale) {
  var text = _clean(raw);
  final check = _glossary['scriptCheck'] as Map<String, dynamic>;
  for (final n in _list(check['allowProperNouns'])) {
    text = text.replaceAll(n, ' ');
  }
  final patterns = switch (locale) {
    'ru' => [RegExp('[$_heAr]+')],
    'en' => [RegExp('[$_cyr]+'), RegExp('[$_heAr]+')],
    _ => [RegExp('[$_cyr]+')],
  };
  return [
    for (final p in patterns) ...p.allMatches(text).map((m) => m.group(0)!),
  ];
}

/// Every status code this app passes to AppStatusChip: the `status` values of the demo-data
/// sections it lists (['petitions', 'complaints', 'enforcement']) plus codes produced in code (passed in as [extra]).
Set<String> _statusCodes(Iterable<String> extra) {
  final seed =
      jsonDecode(File('assets/mock/seed.json').readAsStringSync())
          as Map<String, dynamic>;
  final codes = <String>{...extra};
  for (final section in const ['petitions', 'complaints', 'enforcement']) {
    for (final item in (seed[section] as List? ?? const [])) {
      final status = (item as Map)['status'];
      if (status is String && status.isNotEmpty) codes.add(status);
    }
  }
  return codes;
}

String _snake(String camel) =>
    camel.replaceAllMapped(RegExp('[A-Z]'), (m) => '_${m[0]!.toLowerCase()}');

void _statusGroup(Iterable<String> extra) {
  group(
    'every status code has a translation (AppStatusChip never shows a raw value)',
    () {
      final codes = _statusCodes(extra).toList()..sort();
      test('known status codes found', () => expect(codes, isNotEmpty));
      for (final locale in _locales) {
        test(locale, () {
          final l10n = AppLocalizations(Locale(locale));
          final problems = <String>[];
          for (final code in codes) {
            final label = l10n.localizedStatus(code);
            if (label.trim().isEmpty ||
                label == code ||
                label == code.replaceAll('_', ' ')) {
              problems.add('$code → "$label" (untranslated fallback)');
              continue;
            }
            final j = jargonIn(label, locale);
            final f = foreignScriptIn(label, locale);
            if (j.isNotEmpty || f.isNotEmpty) {
              problems.add('$code → "$label" [${[...j, ...f].join(', ')}]');
            }
          }
          expect(
            problems,
            isEmpty,
            reason:
                '${problems.length} status code(s) in $locale:\n  ${problems.join('\n  ')}',
          );
        });
      }
    },
  );
}

void main() {
  final table = AppLocalizations.debugTable;
  final allowKeys = _list(
    ((_glossary['allow'] as Map)['flutterKeys'] as Map)[_app],
  ).toSet();

  test('every key exists in all four languages', () {
    final keys = table['en']!.keys.toSet();
    for (final l in _locales) {
      final missing = keys.difference(table[l]!.keys.toSet());
      final extra = table[l]!.keys.toSet().difference(keys);
      expect(missing, isEmpty, reason: '$l is missing keys');
      expect(extra, isEmpty, reason: '$l has keys that en does not');
    }
  });

  for (final locale in _locales) {
    test('no jargon in $locale strings', () {
      final problems = <String>[];
      table[locale]!.forEach((key, value) {
        if (allowKeys.contains(key)) return;
        final hits = jargonIn(value, locale);
        if (hits.isNotEmpty) problems.add('$key [${hits.join(', ')}]: $value');
      });
      expect(
        problems,
        isEmpty,
        reason:
            '${problems.length} key(s) with jargon in $locale:\n  ${problems.join('\n  ')}',
      );
    });

    test('$locale strings use the $locale script only', () {
      final problems = <String>[];
      table[locale]!.forEach((key, value) {
        final hits = foreignScriptIn(value, locale);
        if (hits.isNotEmpty) problems.add('$key [${hits.join(', ')}]: $value');
      });
      expect(
        problems,
        isEmpty,
        reason:
            '${problems.length} key(s) in a foreign script in $locale:\n  ${problems.join('\n  ')}',
      );
    });
  }

  _statusGroup(KycStatus.values.map((s) => _snake(s.name)));
}

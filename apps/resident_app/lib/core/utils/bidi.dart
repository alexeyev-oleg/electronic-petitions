/// Wraps [value] in Unicode LEFT-TO-RIGHT ISOLATE (U+2066) … POP DIRECTIONAL
/// ISOLATE (U+2069), so numbers and codes such as "0.2.0+4", "128 / 500",
/// "+972…" or "32.795, 34.989" keep their order inside RTL (he/ar) text.
/// Paragraph direction and alignment stay unchanged.
///
/// Display only: never store or submit the wrapped string.
String ltrIsolate(String value) => '\u2066$value\u2069';


const _brand = 'G.E.S.H.E.R.';

/// In he/ar the brand inside a sentence must stay LTR, or its final dot (and
/// a following "?") jumps to the wrong side (stage 2.5). Applied to every
/// localized string and to shared FAQ texts.
String isolateBrand(String text, String languageCode) {
  if ((languageCode != 'he' && languageCode != 'ar') ||
      !text.contains(_brand) ||
      text.contains(ltrIsolate(_brand))) {
    return text;
  }
  return text.replaceAll(_brand, ltrIsolate(_brand));
}

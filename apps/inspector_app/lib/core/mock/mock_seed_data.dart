import '../../core/models/media_attachment.dart';
import '../../features/triage/application/triage_report.dart';
import '../models/localized_text.dart';

class MockSeedData {
  static List<TriageReport> triageReports() {
    return [
      TriageReport(
        id: 'e1',
        title: LocalizedText({
          'ru': 'Машина на тротуаре',
          'en': 'Car parked on the sidewalk',
          'he': 'רכב חונה על המדרכה',
          'ar': 'سيارة متوقفة على الرصيف',
        }),
        description: LocalizedText({
          'ru': 'Автомобиль стоит на тротуаре, пешеходам приходится выходить на дорогу.',
          'en': 'A car is blocking the sidewalk and pedestrians have to step onto the road.',
          'he': 'רכב חוסם את המדרכה והולכי הרגל נאלצים לרדת לכביש.',
          'ar': 'سيارة تسد الرصيف ويضطر المشاة إلى النزول إلى الشارع.',
        }),
        status: 'triage',
        locationLabel: LocalizedText({
          'ru': 'дорога Алленби, 8',
          'en': '8 Allenby Rd',
          'he': 'דרך אלנבי 8',
          'ar': 'طريق ألنبي 8',
        }),
        latitude: 32.819,
        longitude: 34.998,
        geoMismatch: false,
        trustLabel: 'standard',
        submittedAt: DateTime.utc(2026, 11, 15, 9),
        mediaAttachments: [
          MediaAttachment(
            path: 'mock://enforcement/e1/photo-1.jpg',
            kind: MediaKind.photo,
          ),
          MediaAttachment(
            path: 'mock://enforcement/e1/video-1.mp4',
            kind: MediaKind.video,
          ),
        ],
      ),
      TriageReport(
        id: 'e2',
        title: LocalizedText({
          'ru': 'Похоже на свалку строительного мусора',
          'en': 'Possible construction waste dump',
          'he': 'חשד להשלכת פסולת בניין',
          'ar': 'اشتباه برمي مخلفات بناء',
        }),
        description: LocalizedText({
          'ru': 'Кто-то оставил строительный мусор на общественной территории.',
          'en': 'Someone left construction waste on public land.',
          'he': 'מישהו השאיר פסולת בניין בשטח ציבורי.',
          'ar': 'ترك أحدهم مخلفات بناء في أرض عامة.',
        }),
        status: 'review_required',
        locationLabel: LocalizedText({
          'ru': 'Адрес не указан',
          'en': 'Address not specified',
          'he': 'הכתובת לא צוינה',
          'ar': 'لم يُحدَّد العنوان',
        }),
        geoMismatch: true,
        trustLabel: 'low_geo_confidence',
        submittedAt: DateTime.utc(2026, 11, 14, 9),
        mediaAttachments: [
          MediaAttachment(
            path: 'mock://enforcement/e2/photo-1.jpg',
            kind: MediaKind.photo,
          ),
        ],
      ),
      TriageReport(
        id: 'e3',
        title: LocalizedText({
          'ru': 'Перекрыт пожарный проезд',
          'en': 'Fire lane blocked',
          'he': 'נתיב כיבוי אש חסום',
          'ar': 'مسار الإطفاء مغلق',
        }),
        description: LocalizedText({
          'ru': 'Грузовик стоит на разметке пожарного проезда у школы.',
          'en': 'A truck is parked in the fire lane next to the school.',
          'he': 'משאית חונה בנתיב כיבוי האש ליד בית הספר.',
          'ar': 'شاحنة متوقفة في مسار الإطفاء بجانب المدرسة.',
        }),
        status: 'triage',
        locationLabel: LocalizedText({
          'ru': 'ул. Ха-Невиим, 44',
          'en': '44 HaNevi\'im St',
          'he': 'רחוב הנביאים 44',
          'ar': 'شارع هنفيئيم 44',
        }),
        latitude: 32.821,
        longitude: 34.995,
        geoMismatch: false,
        trustLabel: 'standard',
        submittedAt: DateTime.utc(2026, 11, 13, 9),
      ),
    ];
  }
}

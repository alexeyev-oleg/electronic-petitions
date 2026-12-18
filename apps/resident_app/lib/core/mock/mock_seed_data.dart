import '../../features/complaints/application/complaint.dart';
import '../../features/enforcement/application/enforcement_report.dart';
import '../../features/notifications/application/app_notification.dart';
import '../../features/petitions/application/petition.dart';
import '../models/petition_attachment.dart';
import '../models/localized_text.dart';

class MockSeedData {
  static List<Complaint> complaints() {
    return const [
      Complaint(
        id: 'c1',
        title: LocalizedText({
          'ru': 'Не горит уличный фонарь',
          'en': 'Street light is out',
          'he': 'פנס רחוב לא דולק',
          'ar': 'عمود إنارة لا يعمل',
        }),
        description: LocalizedText({
          'ru':
              'Фонарь на углу не горит уже неделю, ночью тротуар совсем тёмный.',
          'en':
              'The light on the corner has been out for a week; the sidewalk is completely dark at night.',
          'he': 'הפנס בפינה לא דולק כבר שבוע, והמדרכה חשוכה לגמרי בלילה.',
          'ar':
              'الإنارة عند الزاوية معطلة منذ أسبوع، والرصيف مظلم تمامًا ليلًا.',
        }),
        status: 'triage',
        locationLabel: LocalizedText({
          'ru': 'ул. Герцль, 12',
          'en': '12 Herzl St',
          'he': 'רחוב הרצל 12',
          'ar': 'شارع هرتسل 12',
        }),
        latitude: 32.794,
        longitude: 34.989,
      ),
      Complaint(
        id: 'c2',
        title: LocalizedText({
          'ru': 'Переполнен мусорный бак',
          'en': 'Overflowing rubbish bin',
          'he': 'פח אשפה עולה על גדותיו',
          'ar': 'حاوية نفايات ممتلئة',
        }),
        description: LocalizedText({
          'ru': 'Бак у входа в парк переполнен, мусор лежит рядом.',
          'en':
              'The bin at the park entrance is full and rubbish is piling up next to it.',
          'he': 'הפח בכניסה לגן מלא והאשפה נערמת לידו.',
          'ar': 'الحاوية عند مدخل الحديقة ممتلئة والنفايات متراكمة بجانبها.',
        }),
        status: 'in_progress',
        locationLabel: LocalizedText({
          'ru': 'Вход в парк Ган-ха-Эм',
          'en': 'Gan HaEm park entrance',
          'he': 'הכניסה לגן האם',
          'ar': 'مدخل حديقة الأم',
        }),
        latitude: 32.812,
        longitude: 34.998,
      ),
    ];
  }

  static List<EnforcementReport> enforcementReports() {
    return const [
      EnforcementReport(
        id: 'e1',
        title: LocalizedText({
          'ru': 'Машина на тротуаре',
          'en': 'Car parked on the sidewalk',
          'he': 'רכב חונה על המדרכה',
          'ar': 'سيارة متوقفة على الرصيف',
        }),
        description: LocalizedText({
          'ru':
              'Автомобиль стоит на тротуаре, пешеходам приходится выходить на дорогу.',
          'en':
              'A car is blocking the sidewalk and pedestrians have to step onto the road.',
          'he': 'רכב חוסם את המדרכה והולכי הרגל נאלצים לרדת לכביש.',
          'ar': 'سيارة تسد الرصيف ويضطر المشاة إلى النزول إلى الشارع.',
        }),
        status: 'triage',
        locationLabel: LocalizedText({
          'ru': 'Дерех Алленби, 8',
          'en': '8 Allenby Rd',
          'he': 'דרך אלנבי 8',
          'ar': 'طريق ألنبي 8',
        }),
        latitude: 32.819,
        longitude: 34.998,
        geoMismatch: false,
        trustLabel: 'standard',
      ),
      EnforcementReport(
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
      ),
      EnforcementReport(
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
      ),
    ];
  }

  static List<Petition> petitions() {
    return const [
      Petition(
        id: 'p1',
        title: LocalizedText({
          'ru': 'Освещение в районном парке',
          'en': 'Better lighting in the neighbourhood park',
          'he': 'תאורה בגן השכונתי',
          'ar': 'إنارة الحديقة في الحي',
        }),
        summary: LocalizedText({
          'ru':
              'Жители просят добавить фонари вдоль дорожек: вечером в парке темно и небезопасно.',
          'en':
              'Residents ask for more lamps along the paths: the park is dark and unsafe in the evening.',
          'he':
              'התושבים מבקשים להוסיף פנסים לאורך השבילים: בערב הגן חשוך ולא בטוח.',
          'ar':
              'يطلب السكان إضافة أعمدة إنارة على طول الممرات، فالحديقة مظلمة وغير آمنة مساءً.',
        }),
        status: 'published',
        signatureCount: 128,
        signatureGoal: 500,
        isOwnedByCurrentUser: false,
        attachments: [
          PetitionAttachment(
            path: 'mock://petitions/p1/site-photo.jpg',
            kind: PetitionAttachmentKind.photo,
            displayName: LocalizedText({
              LocalizedText.userKey: 'site-photo.jpg',
            }),
          ),
        ],
      ),
      Petition(
        id: 'p2',
        title: LocalizedText({
          'ru': 'Навесы от солнца на остановках',
          'en': 'Shade canopies at bus stops',
          'he': 'סככות צל בתחנות האוטובוס',
          'ar': 'مظلات في محطات الحافلات',
        }),
        summary: LocalizedText({
          'ru':
              'Установить навесы на главных остановках, где люди ждут автобус под открытым солнцем.',
          'en':
              'Install shades at the main stops where people wait for the bus in full sun.',
          'he': 'להתקין סככות צל בתחנות המרכזיות שבהן ממתינים לאוטובוס בשמש.',
          'ar':
              'تركيب مظلات في المحطات الرئيسية التي ينتظر فيها الناس الحافلة تحت الشمس.',
        }),
        status: 'moderation_review',
        signatureCount: 0,
        signatureGoal: 300,
        isOwnedByCurrentUser: true,
        attachments: [
          PetitionAttachment(
            path: 'mock://petitions/p2/stop-layout.jpg',
            kind: PetitionAttachmentKind.photo,
            displayName: LocalizedText({
              LocalizedText.userKey: 'stop-layout.jpg',
            }),
          ),
          PetitionAttachment(
            path: 'mock://petitions/p2/cost-estimate.pdf',
            kind: PetitionAttachmentKind.pdf,
            displayName: LocalizedText({
              LocalizedText.userKey: 'cost-estimate.pdf',
            }),
          ),
          PetitionAttachment(
            path: 'mock://petitions/p2/community-letter.docx',
            kind: PetitionAttachmentKind.doc,
            displayName: LocalizedText({
              LocalizedText.userKey: 'community-letter.docx',
            }),
          ),
        ],
      ),
      Petition(
        id: 'p3',
        title: LocalizedText({
          'ru': 'Ремонт плитки на набережной',
          'en': 'Repair the promenade paving',
          'he': 'שיפוץ הריצוף בטיילת',
          'ar': 'إصلاح بلاط الكورنيش',
        }),
        summary: LocalizedText({
          'ru':
              'Заменить разбитую плитку, чтобы по набережной было удобно идти с коляской и на инвалидном кресле.',
          'en':
              'Replace broken paving so the promenade is easy to use with a stroller or a wheelchair.',
          'he':
              'להחליף אריחים שבורים כדי שיהיה נוח לעבור בטיילת עם עגלה או כיסא גלגלים.',
          'ar':
              'استبدال البلاط المكسور ليسهل السير في الكورنيش بعربة أطفال أو كرسي متحرك.',
        }),
        status: 'published',
        signatureCount: 64,
        signatureGoal: 400,
        isOwnedByCurrentUser: false,
      ),
    ];
  }

  static List<AppNotification> notifications() {
    return [
      AppNotification(
        id: 'n1',
        title: LocalizedText({
          'ru': 'Ответ мэрии',
          'en': 'Response from the municipality',
          'he': 'תגובת העירייה',
          'ar': 'رد البلدية',
        }),
        body: LocalizedText({
          'ru':
              'Инициатива «Ремонт плитки на набережной» получила ответ мэрии.',
          'en':
              'The initiative “Repair the promenade paving” received a response from the municipality.',
          'he': 'היוזמה „שיפוץ הריצוף בטיילת“ קיבלה תגובה מהעירייה.',
          'ar': 'تلقّت مبادرة «إصلاح بلاط الكورنيش» ردًا من البلدية.',
        }),
        createdAt: DateTime.utc(2026, 11, 15, 9),
        isRead: false,
        deepLink: '/petitions/p3',
      ),
      AppNotification(
        id: 'n2',
        title: LocalizedText({
          'ru': 'Жалоба в работе',
          'en': 'Complaint in progress',
          'he': 'התלונה בטיפול',
          'ar': 'الشكوى قيد المعالجة',
        }),
        body: LocalizedText({
          'ru':
              'Жалоба «Переполнен мусорный бак» передана в санитарную службу.',
          'en':
              'Your complaint “Overflowing rubbish bin” was sent to the sanitation department.',
          'he': 'התלונה „פח אשפה עולה על גדותיו“ הועברה למחלקת התברואה.',
          'ar': 'أُحيلت شكوى «حاوية نفايات ممتلئة» إلى قسم النظافة.',
        }),
        createdAt: DateTime.utc(2026, 11, 14, 9),
        isRead: true,
        deepLink: '/complaints/c2',
      ),
      AppNotification(
        id: 'n3',
        title: LocalizedText({
          'ru': 'Назначен выезд',
          'en': 'Field visit scheduled',
          'he': 'נקבע ביקור בשטח',
          'ar': 'تم تحديد زيارة ميدانية',
        }),
        body: LocalizedText({
          'ru':
              'По сообщению «Торговля без разрешения на тротуаре» назначен выезд инспектора.',
          'en':
              'An inspector visit was scheduled for your report “Unlicensed stall on the sidewalk”.',
          'he': 'נקבע ביקור פקח בעקבות הדיווח „דוכן ללא רישיון על המדרכה“.',
          'ar': 'تم تحديد زيارة مفتش بخصوص بلاغ «كشك بدون ترخيص على الرصيف».',
        }),
        createdAt: DateTime.utc(2026, 11, 13, 9),
        isRead: false,
        deepLink: '/enforcement/e4',
      ),
    ];
  }
}

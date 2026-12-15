/*
 * Staff portal language: Hebrew, Arabic, English, Russian.
 *
 * The choice is stored in localStorage `gesher_staff_locale` (separate from the public site).
 * Without a personal choice the portal uses the administrator's setting "Default language"
 * (settings.defaultLocale of the demo data), and `he` while the demo data is not loaded yet.
 *
 * Globals: GesherI18n, t(), loc(), formatDate(), formatNumber(), formatDateTime(), text4().
 * Words follow docs/content/glossary.md. Hebrew and Arabic must be read by native speakers
 * before the pilot (backlog).
 */
(function (global) {
  const STORAGE_KEY = 'gesher_staff_locale';
  const MOCK_DATA_KEY = 'gesher_mock_data';
  const FALLBACK_LOCALE = 'he';
  const RTL = new Set(['he', 'ar']);

  /** Language order everywhere: switcher and the "Default language" setting. Names in their own script. */
  const LOCALES = [
    { id: 'he', name: 'עברית' },
    { id: 'ar', name: 'العربية' },
    { id: 'en', name: 'English' },
    { id: 'ru', name: 'Русский' },
  ];
  const IDS = LOCALES.map((item) => item.id);

  /** Intl locale per language: day-first numeric dates, Latin digits (as DATE_LOCALES on the site). */
  const INTL = { ru: 'ru-RU', en: 'en-GB', he: 'he-IL', ar: 'ar-u-nu-latn' };

  // One entry per string: { ru, en, he, ar }. Placeholders: {name}.
  const S = {
    // ---- Page titles (after "G.E.S.H.E.R. — ") ----
    pageLogin: {
      ru: 'Портал сотрудников',
      en: 'Staff portal',
      he: 'פורטל עובדים',
      ar: 'بوابة الموظفين',
    },
    pageWorkbench: {
      ru: 'Рабочее место',
      en: 'Workspace',
      he: 'סביבת עבודה',
      ar: 'مساحة العمل',
    },
    pagePetition: { ru: 'Инициатива', en: 'Initiative', he: 'יוזמה', ar: 'مبادرة' },
    pageComplaint: { ru: 'Жалоба', en: 'Complaint', he: 'תלונה', ar: 'شكوى' },
    pageViolation: { ru: 'Нарушение', en: 'Violation', he: 'הפרה', ar: 'مخالفة' },

    // ---- Language switcher ----
    localeLabel: { ru: 'Язык', en: 'Language', he: 'שפה', ar: 'اللغة' },

    // ---- Login ----
    heroLine1: { ru: 'Ваш голос', en: 'Your voice', he: 'הקול שלך', ar: 'صوتك' },
    heroLine2: { ru: 'Ваш город', en: 'Your city', he: 'העיר שלך', ar: 'مدينتك' },
    heroText: {
      ru: 'Портал сотрудников G.E.S.H.E.R. для модерации инициатив, обработки жалоб и контроля нарушений. Демонстрационная версия: данные вымышлены.',
      en: 'The G.E.S.H.E.R. staff portal: reviewing initiatives, handling complaints and checking violation reports. Demo version: all data is made up.',
      he: 'פורטל העובדים של G.E.S.H.E.R. לבדיקת יוזמות, טיפול בתלונות ובקרת דיווחים על הפרות. גרסת הדגמה: כל הנתונים בדויים.',
      ar: 'بوابة موظفي G.E.S.H.E.R. لمراجعة المبادرات ومعالجة الشكاوى ومتابعة بلاغات المخالفات. نسخة تجريبية: جميع البيانات وهمية.',
    },
    loginTitle: {
      ru: 'Вход для сотрудников мэрии',
      en: 'Sign in for city staff',
      he: 'כניסה לעובדי העירייה',
      ar: 'دخول موظفي البلدية',
    },
    loginHint: {
      ru: 'Демо-версия: данные модератора уже введены, нажмите «Войти».',
      en: 'Demo version: the moderator details are already filled in, press “Sign in”.',
      he: 'גרסת הדגמה: פרטי המודרטור כבר הוזנו, לחצו על ״כניסה״.',
      ar: 'نسخة تجريبية: بيانات المشرف مُدخلة مسبقًا، اضغط «تسجيل الدخول».',
    },
    emailLabel: { ru: 'Рабочий email', en: 'Work email', he: 'אימייל עבודה', ar: 'البريد الإلكتروني للعمل' },
    passwordLabel: { ru: 'Пароль', en: 'Password', he: 'סיסמה', ar: 'كلمة المرور' },
    roleFieldLabel: {
      ru: 'Роль (после входа)',
      en: 'Role (after sign-in)',
      he: 'תפקיד (לאחר הכניסה)',
      ar: 'الدور (بعد الدخول)',
    },
    roleFieldValue: {
      ru: 'Определяется учётной записью',
      en: 'Set by your account',
      he: 'נקבע לפי החשבון',
      ar: 'يحدده حسابك',
    },
    signIn: { ru: 'Войти', en: 'Sign in', he: 'כניסה', ar: 'تسجيل الدخول' },
    signOut: { ru: 'Выйти', en: 'Sign out', he: 'יציאה', ar: 'تسجيل الخروج' },
    loginBadCredentials: {
      ru: 'Неверный email или пароль.',
      en: 'Wrong email or password.',
      he: 'אימייל או סיסמה שגויים.',
      ar: 'البريد الإلكتروني أو كلمة المرور غير صحيحة.',
    },
    loginDataFailed: {
      ru: 'Не удалось загрузить демо-данные. Обновите страницу.',
      en: 'Could not load the demo data. Refresh the page.',
      he: 'לא ניתן לטעון את נתוני ההדגמה. רעננו את הדף.',
      ar: 'تعذّر تحميل البيانات التجريبية. أعد تحميل الصفحة.',
    },
    loginFailed: {
      ru: 'Не удалось войти: демо-данные недоступны. Обновите страницу.',
      en: 'Could not sign in: the demo data is unavailable. Refresh the page.',
      he: 'לא ניתן להיכנס: נתוני ההדגמה אינם זמינים. רעננו את הדף.',
      ar: 'تعذّر تسجيل الدخول: البيانات التجريبية غير متاحة. أعد تحميل الصفحة.',
    },

    // ---- Shell ----
    sidebarSubtitle: {
      ru: 'Портал сотрудников · демо-версия',
      en: 'Staff portal · demo version',
      he: 'פורטל עובדים · גרסת הדגמה',
      ar: 'بوابة الموظفين · نسخة تجريبية',
    },
    navLabel: { ru: 'Модули', en: 'Sections', he: 'מדורים', ar: 'الأقسام' },
    print: { ru: 'Печать', en: 'Print', he: 'הדפסה', ar: 'طباعة' },
    printPetition: {
      ru: 'карточка инициативы',
      en: 'initiative card',
      he: 'כרטיס יוזמה',
      ar: 'بطاقة المبادرة',
    },
    printViolation: {
      ru: 'карточка нарушения',
      en: 'violation card',
      he: 'כרטיס הפרה',
      ar: 'بطاقة المخالفة',
    },
    printComplaint: {
      ru: 'карточка жалобы',
      en: 'complaint card',
      he: 'כרטיס תלונה',
      ar: 'بطاقة الشكوى',
    },
    moduleInitiatives: { ru: 'Инициативы', en: 'Initiatives', he: 'יוזמות', ar: 'المبادرات' },
    moduleComplaints: { ru: 'Жалобы', en: 'Complaints', he: 'תלונות', ar: 'الشكاوى' },
    moduleViolations: { ru: 'Нарушения', en: 'Violations', he: 'הפרות', ar: 'المخالفات' },
    moduleAdmin: { ru: 'Администрирование', en: 'Administration', he: 'ניהול', ar: 'الإدارة' },
    roleSubtitle: { ru: 'Роль: {role}', en: 'Role: {role}', he: 'תפקיד: {role}', ar: 'الدور: {role}' },
    welcome: {
      ru: 'Добро пожаловать, {name}',
      en: 'Welcome, {name}',
      he: 'ברוכים הבאים, {name}',
      ar: 'مرحبًا، {name}',
    },
    demoBanner: {
      ru: 'Демонстрационная версия: данные вымышлены и общие с приложениями жителя и инспектора.',
      en: 'Demo version: the data is made up and shared with the resident and inspector apps.',
      he: 'גרסת הדגמה: הנתונים בדויים ומשותפים לאפליקציות התושב והפקח.',
      ar: 'نسخة تجريبية: البيانات وهمية ومشتركة مع تطبيقي المقيم والمفتش.',
    },
    queuesHeading: { ru: 'Очереди', en: 'Queues', he: 'תורים', ar: 'قوائم الانتظار' },
    noModules: {
      ru: 'Для этой роли модули пока не назначены.',
      en: 'No sections are assigned to this role yet.',
      he: 'עדיין לא הוקצו מדורים לתפקיד זה.',
      ar: 'لم تُسند أقسام لهذا الدور بعد.',
    },
    moduleNotFound: { ru: 'Модуль не найден.', en: 'Section not found.', he: 'המדור לא נמצא.', ar: 'القسم غير موجود.' },
    keyboardHint: {
      ru: 'Горячие клавиши в списке инициатив: {j} / {k} — строка, {enter} — открыть',
      en: 'Keyboard shortcuts in the initiatives list: {j} / {k} — row, {enter} — open',
      he: 'מקשי קיצור ברשימת היוזמות: {j} / {k} — שורה, {enter} — פתיחה',
      ar: 'اختصارات لوحة المفاتيح في قائمة المبادرات: {j} / {k} — صف، {enter} — فتح',
    },


    // ---- Stage 6.5: overview, tabs, phone menu, photos, map ----
    navOverview: {
      ru: 'Обзор',
      en: 'Overview',
      he: 'סקירה',
      ar: 'نظرة عامة',
    },
    pageOverview: {
      ru: 'Обзор',
      en: 'Overview',
      he: 'סקירה',
      ar: 'نظرة عامة',
    },
    subtitlePetitions: {
      ru: 'Инициативы жителей',
      en: 'Residents’ initiatives',
      he: 'יוזמות התושבים',
      ar: 'مبادرات المقيمين',
    },
    subtitleComplaints: {
      ru: 'Жалобы жителей',
      en: 'Residents’ complaints',
      he: 'תלונות התושבים',
      ar: 'شكاوى المقيمين',
    },
    subtitleViolations: {
      ru: 'Сообщения о нарушениях от жителей',
      en: 'Violation reports from residents',
      he: 'דיווחים על הפרות מהתושבים',
      ar: 'بلاغات المخالفات من المقيمين',
    },
    subtitleAdmin: {
      ru: 'Сотрудники, настройки и журнал действий',
      en: 'Staff, settings and the action log',
      he: 'עובדים, הגדרות ויומן פעולות',
      ar: 'الموظفون والإعدادات وسجل الإجراءات',
    },
    hideBanner: {
      ru: 'Скрыть',
      en: 'Hide',
      he: 'הסתר',
      ar: 'إخفاء',
    },
    hideBannerLabel: {
      ru: 'Скрыть приветствие',
      en: 'Hide the welcome message',
      he: 'הסתר את הודעת הפתיחה',
      ar: 'إخفاء رسالة الترحيب',
    },
    recentActionsHeading: {
      ru: 'Последние действия',
      en: 'Recent actions',
      he: 'פעולות אחרונות',
      ar: 'آخر الإجراءات',
    },
    kpiAddressCheck: {
      ru: { one: 'Ждёт проверки адреса', few: 'Ждут проверки адреса', many: 'Ждут проверки адреса' },
      en: { one: 'Needs an address check', other: 'Need an address check' },
      he: { one: 'ממתין לבדיקת כתובת', two: 'ממתינים לבדיקת כתובת', other: 'ממתינים לבדיקת כתובת' },
      ar: { zero: 'بانتظار مراجعة العنوان', one: 'بانتظار مراجعة العنوان', two: 'بانتظار مراجعة العنوان', few: 'بانتظار مراجعة العنوان', many: 'بانتظار مراجعة العنوان', other: 'بانتظار مراجعة العنوان' },
    },
    backToPetitions: {
      ru: 'К списку инициатив',
      en: 'Back to initiatives',
      he: 'חזרה לרשימת היוזמות',
      ar: 'العودة إلى قائمة المبادرات',
    },
    backToComplaints: {
      ru: 'К списку жалоб',
      en: 'Back to complaints',
      he: 'חזרה לרשימת התלונות',
      ar: 'العودة إلى قائمة الشكاوى',
    },
    backToViolations: {
      ru: 'К списку нарушений',
      en: 'Back to violations',
      he: 'חזרה לרשימת ההפרות',
      ar: 'العودة إلى قائمة المخالفات',
    },
    barPetition: {
      ru: 'Инициатива {id}',
      en: 'Initiative {id}',
      he: 'יוזמה {id}',
      ar: 'مبادرة {id}',
    },
    barComplaint: {
      ru: 'Жалоба {id}',
      en: 'Complaint {id}',
      he: 'תלונה {id}',
      ar: 'شكوى {id}',
    },
    barViolation: {
      ru: 'Нарушение {id}',
      en: 'Violation {id}',
      he: 'הפרה {id}',
      ar: 'مخالفة {id}',
    },
    menuButton: {
      ru: 'Меню',
      en: 'Menu',
      he: 'תפריט',
      ar: 'القائمة',
    },
    menuClose: {
      ru: 'Закрыть меню',
      en: 'Close the menu',
      he: 'סגירת התפריט',
      ar: 'إغلاق القائمة',
    },
    signedInAs: {
      ru: '{name} · {role}',
      en: '{name} · {role}',
      he: '{name} · {role}',
      ar: '{name} · {role}',
    },
    photosHeading: {
      ru: 'Фото ({n})',
      en: 'Photos ({n})',
      he: 'תמונות ({n})',
      ar: 'الصور ({n})',
    },
    opensInNewTab: {
      ru: 'откроется в новой вкладке',
      en: 'opens in a new tab',
      he: 'נפתח בלשונית חדשה',
      ar: 'يفتح في علامة تبويب جديدة',
    },
    'photoAlt.e1-sidewalk-parking': {
      ru: 'Автомобиль стоит на тротуаре, пешеходу приходится идти по проезжей части',
      en: 'A car is parked on the pavement, a pedestrian has to walk in the road',
      he: 'מכונית חונה על המדרכה, הולך הרגל נאלץ ללכת בכביש',
      ar: 'سيارة متوقفة على الرصيف، والمشاة مضطرون إلى السير في الشارع',
    },
    'photoAlt.c1-streetlight': {
      ru: 'Вечерняя улица: два фонаря горят, а средний не светит',
      en: 'An evening street: two lamps are lit, the middle one is dark',
      he: 'רחוב בערב: שני פנסים דולקים והפנס האמצעי כבוי',
      ar: 'شارع في المساء: مصباحان مضاءان والمصباح الأوسط مطفأ',
    },
    photoAltGeneric: {
      ru: 'Фото к сообщению жителя',
      en: 'A photo attached by the resident',
      he: 'תמונה שצירף התושב',
      ar: 'صورة أرفقها المقيم',
    },
    openOnMap: {
      ru: 'Открыть на карте',
      en: 'Open on the map',
      he: 'פתיחה במפה',
      ar: 'فتح على الخريطة',
    },

    // ---- Queue figures ----
    kpiPetitionsReview: {
      ru: { one: 'Инициатива на проверке', few: 'Инициативы на проверке', many: 'Инициатив на проверке' },
      en: { one: 'Initiative under review', other: 'Initiatives under review' },
      he: { one: 'יוזמה בבדיקה', two: 'יוזמות בבדיקה', other: 'יוזמות בבדיקה' },
      ar: { zero: 'مبادرات قيد المراجعة', one: 'مبادرة قيد المراجعة', two: 'مبادرتان قيد المراجعة', few: 'مبادرات قيد المراجعة', many: 'مبادرة قيد المراجعة', other: 'مبادرة قيد المراجعة' },
    },
    kpiDrafts: {
      ru: { one: 'Черновик', few: 'Черновика', many: 'Черновиков' },
      en: { one: 'Draft', other: 'Drafts' },
      he: { one: 'טיוטה', two: 'טיוטות', other: 'טיוטות' },
      ar: { zero: 'مسودات', one: 'مسودة', two: 'مسودتان', few: 'مسودات', many: 'مسودة', other: 'مسودة' },
    },
    kpiNewComplaints: {
      ru: { one: 'Новая жалоба', few: 'Новые жалобы', many: 'Новых жалоб' },
      en: { one: 'New complaint', other: 'New complaints' },
      he: { one: 'תלונה חדשה', two: 'תלונות חדשות', other: 'תלונות חדשות' },
      ar: { zero: 'شكاوى جديدة', one: 'شكوى جديدة', two: 'شكويان جديدتان', few: 'شكاوى جديدة', many: 'شكوى جديدة', other: 'شكوى جديدة' },
    },
    kpiComplaintsInProgress: {
      ru: { one: 'Жалоба в работе', few: 'Жалобы в работе', many: 'Жалоб в работе' },
      en: { one: 'Complaint in progress', other: 'Complaints in progress' },
      he: { one: 'תלונה בטיפול', two: 'תלונות בטיפול', other: 'תלונות בטיפול' },
      ar: { zero: 'شكاوى قيد المعالجة', one: 'شكوى قيد المعالجة', two: 'شكويان قيد المعالجة', few: 'شكاوى قيد المعالجة', many: 'شكوى قيد المعالجة', other: 'شكوى قيد المعالجة' },
    },
    kpiNewViolations: {
      ru: { one: 'Новое сообщение о нарушении', few: 'Новых сообщения о нарушениях', many: 'Новых сообщений о нарушениях' },
      en: { one: 'New violation report', other: 'New violation reports' },
      he: { one: 'דיווח חדש על הפרה', two: 'דיווחים חדשים על הפרות', other: 'דיווחים חדשים על הפרות' },
      ar: { zero: 'بلاغات مخالفات جديدة', one: 'بلاغ مخالفة جديد', two: 'بلاغا مخالفة جديدان', few: 'بلاغات مخالفات جديدة', many: 'بلاغ مخالفة جديد', other: 'بلاغ مخالفة جديد' },
    },
    kpiAwaitingVisit: {
      ru: { one: 'Ждёт выезда', few: 'Ждут выезда', many: 'Ждут выезда' },
      en: { one: 'Waiting for a visit', other: 'Waiting for a visit' },
      he: { one: 'ממתין לביקור', two: 'ממתינים לביקור', other: 'ממתינים לביקור' },
      ar: { zero: 'بانتظار زيارة', one: 'بانتظار زيارة', two: 'بانتظار زيارة', few: 'بانتظار زيارة', many: 'بانتظار زيارة', other: 'بانتظار زيارة' },
    },
    kpiDemoNote: { ru: 'Демонстрационные данные', en: 'Demo data', he: 'נתוני הדגמה', ar: 'بيانات تجريبية' },

    // ---- Roles ----
    roleModerator: { ru: 'Модератор', en: 'Moderator', he: 'מודרטור', ar: 'مشرف' },
    roleOperator: { ru: 'Оператор', en: 'Operator', he: 'מוקדן/ית', ar: 'موظف/ة مركز الخدمة' },
    roleSupervisor: { ru: 'Супервайзер', en: 'Supervisor', he: 'מנהל משמרת', ar: 'مسؤول المناوبة' },
    roleStaff: { ru: 'Сотрудник мэрии', en: 'City staff member', he: 'עובד/ת עירייה', ar: 'موظف البلدية' },
    roleAdmin: { ru: 'Администратор', en: 'Administrator', he: 'מנהל/ת מערכת', ar: 'مدير النظام' },

    // ---- Filters ----
    filterAll: { ru: 'Все', en: 'All', he: 'הכל', ar: 'الكل' },
    filterDrafts: { ru: 'Черновики', en: 'Drafts', he: 'טיוטות', ar: 'مسودات' },
    filterModeration: { ru: 'На проверке', en: 'Under review', he: 'בבדיקה', ar: 'قيد المراجعة' },
    filterPublished: { ru: 'Опубликованные', en: 'Published', he: 'שפורסמו', ar: 'المنشورة' },
    filterMunicipal: { ru: 'Рассмотрение', en: 'Municipal review', he: 'בבחינת העירייה', ar: 'قيد نظر البلدية' },
    filterImplemented: { ru: 'Реализованные', en: 'Implemented', he: 'שיושמו', ar: 'المنفَّذة' },
    filterRejected: { ru: 'Отклонённые', en: 'Rejected', he: 'שנדחו', ar: 'المرفوضة' },
    filterReceived: { ru: 'Принятые', en: 'Received', he: 'שהתקבלו', ar: 'المستلمة' },
    filterInProgress: { ru: 'В работе', en: 'In progress', he: 'בטיפול', ar: 'قيد المعالجة' },
    filterResolved: { ru: 'Решённые', en: 'Resolved', he: 'שטופלו', ar: 'المعالجة' },
    filterNeedsReview: { ru: 'Нужна проверка', en: 'Needs review', he: 'דורשים בדיקה', ar: 'تتطلب مراجعة' },
    filterVisitScheduled: {
      ru: 'Назначен выезд',
      en: 'Field visit scheduled',
      he: 'נקבע ביקור בשטח',
      ar: 'تم تحديد زيارة ميدانية',
    },
    filterClosed: { ru: 'Закрытые', en: 'Closed', he: 'סגורים', ar: 'المغلقة' },

    // ---- Categories, departments, reliability ----
    catUrban: { ru: 'Благоустройство', en: 'Urban improvement', he: 'שיפור עירוני', ar: 'تحسين المدينة' },
    catTransport: { ru: 'Транспорт', en: 'Transport', he: 'תחבורה', ar: 'النقل' },
    catEcology: { ru: 'Экология', en: 'Ecology', he: 'אקולוגיה', ar: 'البيئة' },
    deptSanitation: {
      ru: 'Санитарная служба',
      en: 'Sanitation service',
      he: 'שירותי תברואה',
      ar: 'خدمة النظافة',
    },
    deptLighting: {
      ru: 'Освещение и электросети',
      en: 'Lighting and power grid',
      he: 'תאורה ורשת החשמל',
      ar: 'الإنارة وشبكة الكهرباء',
    },
    deptRoads: { ru: 'Дорожная служба', en: 'Roads service', he: 'שירותי דרכים', ar: 'خدمة الطرق' },
    deptParks: { ru: 'Парки и скверы', en: 'Parks and squares', he: 'גנים וכיכרות', ar: 'الحدائق والساحات' },
    deptNone: { ru: 'Не назначено', en: 'Not assigned', he: 'לא הוקצה', ar: 'غير مُسندة' },
    trustStandard: { ru: 'Обычная', en: 'Standard', he: 'רגילה', ar: 'عادية' },
    trustLowGeo: {
      ru: 'Место не подтверждено',
      en: 'Location not confirmed',
      he: 'המיקום לא אומת',
      ar: 'الموقع غير مؤكد',
    },

    // ---- Statuses (docs/content/glossary.md) ----
    'status.draft': { ru: 'Черновик', en: 'Draft', he: 'טיוטה', ar: 'مسودة' },
    'status.moderation_review': { ru: 'На проверке', en: 'Under review', he: 'בבדיקה', ar: 'قيد المراجعة' },
    'status.published': { ru: 'Опубликовано', en: 'Published', he: 'פורסם', ar: 'منشور' },
    'status.municipal_review': {
      ru: 'Рассмотрение',
      en: 'Municipal review',
      he: 'בבחינת העירייה',
      ar: 'قيد نظر البلدية',
    },
    'status.implemented': { ru: 'Реализовано', en: 'Implemented', he: 'יושם', ar: 'تم التنفيذ' },
    'status.rejected': { ru: 'Отклонено', en: 'Rejected', he: 'נדחה', ar: 'مرفوض' },
    'status.triage': { ru: 'Принято', en: 'Received', he: 'התקבל', ar: 'تم الاستلام' },
    'status.in_progress': { ru: 'В работе', en: 'In progress', he: 'בטיפול', ar: 'قيد المعالجة' },
    'status.resolved': { ru: 'Решено', en: 'Resolved', he: 'טופל', ar: 'تمت المعالجة' },
    'status.review_required': { ru: 'Нужна проверка', en: 'Needs review', he: 'דורש בדיקה', ar: 'يتطلب مراجعة' },
    'status.dispatch_task': {
      ru: 'Назначен выезд',
      en: 'Field visit scheduled',
      he: 'נקבע ביקור בשטח',
      ar: 'تم تحديد زيارة ميدانية',
    },
    'status.field_in_progress': {
      ru: 'Инспектор на месте',
      en: 'Inspector on site',
      he: 'פקח בשטח',
      ar: 'المفتش في الموقع',
    },
    'status.validated': {
      ru: 'Нарушение подтверждено',
      en: 'Violation confirmed',
      he: 'ההפרה אושרה',
      ar: 'تم تأكيد المخالفة',
    },
    'status.merged': {
      ru: 'Объединено с другим сообщением',
      en: 'Merged with another report',
      he: 'אוחד עם דיווח אחר',
      ar: 'دُمج مع بلاغ آخر',
    },
    'status.merged_with_existing_case': {
      ru: 'Объединено с другим сообщением',
      en: 'Merged with another report',
      he: 'אוחד עם דיווח אחר',
      ar: 'دُمج مع بلاغ آخر',
    },
    'status.invalid': { ru: 'Не подтвердилось', en: 'Not confirmed', he: 'לא אושר', ar: 'لم يتم التأكيد' },
    'status.validated_warning': {
      ru: 'Вынесено предупреждение',
      en: 'Warning issued',
      he: 'ניתנה אזהרה',
      ar: 'تم توجيه إنذار',
    },
    'status.validated_fine': { ru: 'Выписан штраф', en: 'Fine issued', he: 'ניתן קנס', ar: 'تم فرض غرامة' },
    'status.validated_no_action': {
      ru: 'Закрыто без мер',
      en: 'Closed, no action',
      he: 'נסגר ללא צעדים',
      ar: 'أُغلق دون إجراء',
    },

    // ---- Tables ----
    colNumber: { ru: '№', en: 'No.', he: 'מס׳', ar: 'رقم' },
    colInitiative: { ru: 'Инициатива', en: 'Initiative', he: 'יוזמה', ar: 'المبادرة' },
    colCategory: { ru: 'Категория', en: 'Category', he: 'קטגוריה', ar: 'الفئة' },
    colStatus: { ru: 'Статус', en: 'Status', he: 'סטטוס', ar: 'الحالة' },
    colSignatures: { ru: 'Подписи', en: 'Signatures', he: 'חתימות', ar: 'التوقيعات' },
    colComplaint: { ru: 'Жалоба', en: 'Complaint', he: 'תלונה', ar: 'الشكوى' },
    colDepartment: { ru: 'Отдел', en: 'Department', he: 'מחלקה', ar: 'القسم' },
    colAddress: { ru: 'Адрес', en: 'Address', he: 'כתובת', ar: 'العنوان' },
    colReport: { ru: 'Сообщение', en: 'Report', he: 'דיווח', ar: 'البلاغ' },
    colReliability: { ru: 'Надёжность', en: 'Reliability', he: 'אמינות', ar: 'الموثوقية' },
    colName: { ru: 'Имя', en: 'Name', he: 'שם', ar: 'الاسم' },
    colEmail: { ru: 'Email', en: 'Email', he: 'אימייל', ar: 'البريد الإلكتروني' },
    colRole: { ru: 'Роль', en: 'Role', he: 'תפקיד', ar: 'الدور' },
    colStaffNumber: { ru: 'Табельный номер', en: 'Staff number', he: 'מספר עובד', ar: 'الرقم الوظيفي' },
    colTime: { ru: 'Время', en: 'Time', he: 'זמן', ar: 'الوقت' },
    colStaffMember: { ru: 'Сотрудник', en: 'Staff member', he: 'עובד/ת', ar: 'الموظف' },
    colObject: { ru: 'Объект', en: 'Item', he: 'פריט', ar: 'العنصر' },
    colAction: { ru: 'Действие', en: 'Action', he: 'פעולה', ar: 'الإجراء' },
    colComment: { ru: 'Комментарий', en: 'Comment', he: 'הערה', ar: 'التعليق' },
    tableComplaints: { ru: 'Жалобы', en: 'Complaints', he: 'תלונות', ar: 'الشكاوى' },
    tableViolations: {
      ru: 'Сообщения о нарушениях',
      en: 'Violation reports',
      he: 'דיווחים על הפרות',
      ar: 'بلاغات المخالفات',
    },
    tableStaff: { ru: 'Сотрудники портала', en: 'Portal staff', he: 'עובדי הפורטל', ar: 'موظفو البوابة' },
    tableAudit: { ru: 'Журнал действий', en: 'Action log', he: 'יומן פעולות', ar: 'سجل الإجراءات' },
    emptyPetitions: {
      ru: 'Нет инициатив по выбранному фильтру.',
      en: 'No initiatives for this filter.',
      he: 'אין יוזמות לפי המסנן שנבחר.',
      ar: 'لا توجد مبادرات لهذا الفلتر.',
    },
    emptyComplaints: {
      ru: 'Нет жалоб по выбранному фильтру.',
      en: 'No complaints for this filter.',
      he: 'אין תלונות לפי המסנן שנבחר.',
      ar: 'لا توجد شكاوى لهذا الفلتر.',
    },
    emptyViolations: {
      ru: 'Нет сообщений по выбранному фильтру.',
      en: 'No reports for this filter.',
      he: 'אין דיווחים לפי המסנן שנבחר.',
      ar: 'لا توجد بلاغات لهذا الفلتر.',
    },
    emptyAudit: {
      ru: 'В журнале пока нет записей. Они появятся после действий с инициативами, жалобами и сообщениями о нарушениях.',
      en: 'The log is empty for now. Entries appear after actions on initiatives, complaints and violation reports.',
      he: 'היומן ריק כרגע. רשומות יופיעו לאחר פעולות ביוזמות, בתלונות ובדיווחים על הפרות.',
      ar: 'السجل فارغ حاليًا. ستظهر السجلات بعد إجراءات على المبادرات والشكاوى وبلاغات المخالفات.',
    },

    // ---- Cards ----
    fieldNumber: { ru: 'Номер', en: 'Number', he: 'מספר', ar: 'الرقم' },
    fieldAddress: { ru: 'Адрес', en: 'Address', he: 'כתובת', ar: 'العنوان' },
    fieldCoordinates: { ru: 'Координаты', en: 'Coordinates', he: 'קואורדינטות', ar: 'الإحداثيات' },
    fieldModerationNote: { ru: 'Замечание модерации', en: 'Review note', he: 'הערת הבדיקה', ar: 'ملاحظة المراجعة' },
    fieldRejectionReason: { ru: 'Причина отклонения', en: 'Reason for rejection', he: 'סיבת הדחייה', ar: 'سبب الرفض' },
    fieldOfficialResponse: {
      ru: 'Официальный ответ мэрии',
      en: 'Official response from the municipality',
      he: 'תגובה רשמית של העירייה',
      ar: 'الرد الرسمي من البلدية',
    },
    fieldOperator: { ru: 'Оператор', en: 'Operator', he: 'מוקדן/ית', ar: 'موظف/ة مركز الخدمة' },
    fieldOperatorNote: { ru: 'Заметка оператора', en: 'Operator note', he: 'הערת המוקדן/ית', ar: 'ملاحظة موظف مركز الخدمة' },
    fieldResolution: { ru: 'Решение', en: 'Solution', he: 'פתרון', ar: 'الحل' },
    fieldMergedCase: { ru: 'Объединено с делом', en: 'Merged with case', he: 'אוחד עם תיק', ar: 'دُمج مع القضية' },
    fieldCaseNote: { ru: 'Заметка по делу', en: 'Case note', he: 'הערה לתיק', ar: 'ملاحظة القضية' },
    fieldSupervisorNote: {
      ru: 'Заметка супервайзера',
      en: 'Supervisor note',
      he: 'הערת מנהל המשמרת',
      ar: 'ملاحظة مسؤول المناوبة',
    },
    signaturesOfGoal: {
      ru: '{count} из {goal} подписей ({percent})',
      en: '{count} of {goal} signatures ({percent})',
      he: '{count} מתוך {goal} חתימות ({percent})',
      ar: '{count} من {goal} توقيع ({percent})',
    },
    geoTitle: {
      ru: 'Место съёмки не совпадает с адресом',
      en: "The photo location doesn't match the address",
      he: 'מיקום הצילום לא תואם לכתובת',
      ar: 'موقع التصوير لا يطابق العنوان',
    },
    geoHint: {
      ru: 'Перед назначением выезда уточните адрес вручную.',
      en: 'Check the address by hand before scheduling a visit.',
      he: 'לפני קביעת ביקור יש לברר את הכתובת ידנית.',
      ar: 'قبل تحديد الزيارة، تحقق من العنوان يدويًا.',
    },
    petitionNotFound: {
      ru: 'Инициатива не найдена.',
      en: 'Initiative not found.',
      he: 'היוזמה לא נמצאה.',
      ar: 'لم يتم العثور على المبادرة.',
    },
    complaintNotFound: {
      ru: 'Жалоба не найдена.',
      en: 'Complaint not found.',
      he: 'התלונה לא נמצאה.',
      ar: 'لم يتم العثور على الشكوى.',
    },
    reportNotFound: {
      ru: 'Сообщение не найдено.',
      en: 'Report not found.',
      he: 'הדיווח לא נמצא.',
      ar: 'لم يتم العثور على البلاغ.',
    },

    // ---- Actions: initiatives ----
    moderationTitle: { ru: 'Модерация', en: 'Review', he: 'בדיקת היוזמה', ar: 'مراجعة المبادرة' },
    moderationNoteLabel: {
      ru: 'Комментарий (для доработки обязателен)',
      en: 'Comment (required when sending back for changes)',
      he: 'הערה (חובה בהחזרה לתיקון)',
      ar: 'تعليق (مطلوب عند الإعادة للتعديل)',
    },
    btnPublish: { ru: 'Опубликовать', en: 'Publish', he: 'פרסום', ar: 'نشر' },
    btnRequestChanges: {
      ru: 'Вернуть на доработку',
      en: 'Send back for changes',
      he: 'החזרה לתיקון',
      ar: 'إعادة للتعديل',
    },
    btnReject: { ru: 'Отклонить', en: 'Reject', he: 'דחייה', ar: 'رفض' },
    officialTitle: {
      ru: 'Официальный ответ мэрии',
      en: 'Official response from the municipality',
      he: 'תגובה רשמית של העירייה',
      ar: 'الرد الرسمي من البلدية',
    },
    responseLabel: { ru: 'Текст ответа', en: 'Response text', he: 'נוסח התגובה', ar: 'نص الرد' },
    btnSaveResponse: { ru: 'Сохранить ответ', en: 'Save response', he: 'שמירת התגובה', ar: 'حفظ الرد' },
    noActionsPetition: {
      ru: 'Для текущей роли и статуса инициативы действия недоступны.',
      en: "No actions are available for your role and this initiative's status.",
      he: 'אין פעולות זמינות לתפקיד שלך ולסטטוס היוזמה הנוכחי.',
      ar: 'لا توجد إجراءات متاحة لدورك ولحالة المبادرة الحالية.',
    },

    // ---- Actions: complaints ----
    assignTitle: { ru: 'Назначение в отдел', en: 'Assign to a department', he: 'הקצאה למחלקה', ar: 'الإسناد إلى قسم' },
    responsibleDepartment: {
      ru: 'Ответственный отдел',
      en: 'Responsible department',
      he: 'המחלקה האחראית',
      ar: 'القسم المسؤول',
    },
    chooseDepartment: { ru: 'Выберите отдел', en: 'Choose a department', he: 'בחרו מחלקה', ar: 'اختر القسم' },
    commentOptional: {
      ru: 'Комментарий (необязательно)',
      en: 'Comment (optional)',
      he: 'הערה (לא חובה)',
      ar: 'تعليق (اختياري)',
    },
    btnAssign: {
      ru: 'Назначить и взять в работу',
      en: 'Assign and start work',
      he: 'הקצאה והתחלת טיפול',
      ar: 'إسناد والبدء بالمعالجة',
    },
    closeComplaintTitle: { ru: 'Закрытие жалобы', en: 'Close the complaint', he: 'סגירת התלונה', ar: 'إغلاق الشكوى' },
    resolutionLabel: {
      ru: 'Описание решения',
      en: 'Description of the solution',
      he: 'תיאור הפתרון',
      ar: 'وصف الحل',
    },
    btnMarkResolved: { ru: 'Отметить решённой', en: 'Mark as resolved', he: 'סימון כטופלה', ar: 'تحديد كمعالجة' },
    supervisionTitle: { ru: 'Супервизия', en: 'Supervision', he: 'פיקוח', ar: 'الإشراف' },
    returnReasonLabel: {
      ru: 'Причина возврата (необязательно)',
      en: 'Reason for returning (optional)',
      he: 'סיבת ההחזרה (לא חובה)',
      ar: 'سبب الإعادة (اختياري)',
    },
    btnReturnForReview: {
      ru: 'Вернуть на проверку',
      en: 'Send back for review',
      he: 'החזרה לבדיקה',
      ar: 'إعادة للمراجعة',
    },
    noActionsComplaint: {
      ru: 'Для текущей роли и статуса жалобы действия недоступны.',
      en: "No actions are available for your role and this complaint's status.",
      he: 'אין פעולות זמינות לתפקיד שלך ולסטטוס התלונה הנוכחי.',
      ar: 'لا توجد إجراءات متاحة لدورك ولحالة الشكوى الحالية.',
    },

    // ---- Actions: violation reports ----
    oversightOnly: {
      ru: 'Модуль надзора доступен только супервайзеру и администратору.',
      en: 'This section is available only to supervisors and administrators.',
      he: 'מדור זה זמין רק למנהלי משמרת ולמנהלי מערכת.',
      ar: 'هذا القسم متاح فقط للمسؤولين والمديرين.',
    },
    checkAndVisitTitle: { ru: 'Проверка и выезд', en: 'Check and visit', he: 'בדיקה וביקור', ar: 'المراجعة والزيارة' },
    correctedAddressLabel: {
      ru: 'Уточнённый адрес',
      en: 'Corrected address',
      he: 'כתובת מתוקנת',
      ar: 'العنوان المصحّح',
    },
    addressPlaceholder: { ru: 'ул. Пример, 1', en: '1 Example St', he: 'רחוב לדוגמה 1', ar: 'شارع المثال 1' },
    btnCorrectAddress: {
      ru: 'Уточнить адрес и вернуть на проверку',
      en: 'Correct the address and return for review',
      he: 'תיקון הכתובת והחזרה לבדיקה',
      ar: 'تصحيح العنوان وإعادته للمراجعة',
    },
    btnSchedule: {
      ru: 'Назначить выезд',
      en: 'Schedule a field visit',
      he: 'קביעת ביקור בשטח',
      ar: 'تحديد زيارة ميدانية',
    },
    btnNotConfirmed: {
      ru: 'Нарушение не подтвердилось',
      en: 'Violation not confirmed',
      he: 'ההפרה לא אושרה',
      ar: 'لم يتم تأكيد المخالفة',
    },
    caseNumberLabel: {
      ru: 'Номер существующего дела',
      en: 'Number of the existing case',
      he: 'מספר התיק הקיים',
      ar: 'رقم القضية القائمة',
    },
    btnMergeCase: { ru: 'Объединить с делом', en: 'Merge with the case', he: 'איחוד עם התיק', ar: 'دمج مع القضية' },
    outcomeTitle: { ru: 'Подтверждённый итог', en: 'Confirmed outcome', he: 'תוצאה מאושרת', ar: 'النتيجة المؤكدة' },
    btnWarning: { ru: 'Предупреждение', en: 'Warning', he: 'אזהרה', ar: 'إنذار' },
    btnFine: { ru: 'Штраф', en: 'Fine', he: 'קנס', ar: 'غرامة' },
    btnNoMeasures: { ru: 'Без мер', en: 'No action', he: 'ללא צעדים', ar: 'دون إجراء' },
    adminTitle: { ru: 'Администрирование', en: 'Administration', he: 'ניהול', ar: 'الإدارة' },
    noActionsViolation: {
      ru: 'Для текущего статуса сообщения действия недоступны.',
      en: 'No actions are available for the current status of this report.',
      he: 'אין פעולות זמינות לסטטוס הנוכחי של הדיווח.',
      ar: 'لا توجد إجراءات متاحة لحالة البلاغ الحالية.',
    },

    // ---- Confirm sheet, messages ----
    confirmPrefix: {
      ru: 'Подтвердите действие: {action}.',
      en: 'Confirm the action: {action}.',
      he: 'אשרו את הפעולה: {action}.',
      ar: 'أكّد الإجراء: {action}.',
    },
    'confirm.approve': {
      ru: 'опубликовать инициативу',
      en: 'publish the initiative',
      he: 'לפרסם את היוזמה',
      ar: 'نشر المبادرة',
    },
    'confirm.reject': {
      ru: 'отклонить инициативу',
      en: 'reject the initiative',
      he: 'לדחות את היוזמה',
      ar: 'رفض المبادرة',
    },
    'confirm.request_changes': {
      ru: 'вернуть инициативу на доработку',
      en: 'send the initiative back for changes',
      he: 'להחזיר את היוזמה לתיקון',
      ar: 'إعادة المبادرة للتعديل',
    },
    'confirm.official_response': {
      ru: 'сохранить официальный ответ',
      en: 'save the official response',
      he: 'לשמור את התגובה הרשמית',
      ar: 'حفظ الرد الرسمي',
    },
    'confirm.assign_department': {
      ru: 'назначить жалобу в отдел и взять в работу',
      en: 'assign the complaint to a department and start work',
      he: 'להקצות את התלונה למחלקה ולהתחיל בטיפול',
      ar: 'إسناد الشكوى إلى قسم والبدء بمعالجتها',
    },
    'confirm.resolve': {
      ru: 'отметить жалобу решённой',
      en: 'mark the complaint as resolved',
      he: 'לסמן את התלונה כטופלה',
      ar: 'تحديد الشكوى كمعالجة',
    },
    'confirm.return_complaint': {
      ru: 'вернуть жалобу на проверку',
      en: 'send the complaint back for review',
      he: 'להחזיר את התלונה לבדיקה',
      ar: 'إعادة الشكوى للمراجعة',
    },
    'confirm.dispatch_task': {
      ru: 'назначить выезд',
      en: 'schedule a field visit',
      he: 'לקבוע ביקור בשטח',
      ar: 'تحديد زيارة ميدانية',
    },
    'confirm.resolve_geo': {
      ru: 'уточнить адрес и вернуть на проверку',
      en: 'correct the address and return for review',
      he: 'לתקן את הכתובת ולהחזיר לבדיקה',
      ar: 'تصحيح العنوان وإعادته للمراجعة',
    },
    'confirm.mark_invalid': {
      ru: 'отметить, что нарушение не подтвердилось',
      en: 'mark the violation as not confirmed',
      he: 'לסמן שההפרה לא אושרה',
      ar: 'تحديد أن المخالفة لم تُؤكَّد',
    },
    'confirm.merge_case': {
      ru: 'объединить с существующим делом',
      en: 'merge with the existing case',
      he: 'לאחד עם התיק הקיים',
      ar: 'الدمج مع القضية القائمة',
    },
    'confirm.validated_warning': {
      ru: 'зафиксировать итог: предупреждение',
      en: 'record the outcome: warning',
      he: 'לתעד את התוצאה: אזהרה',
      ar: 'تسجيل النتيجة: إنذار',
    },
    'confirm.validated_fine': {
      ru: 'зафиксировать итог: штраф',
      en: 'record the outcome: fine',
      he: 'לתעד את התוצאה: קנס',
      ar: 'تسجيل النتيجة: غرامة',
    },
    'confirm.validated_no_action': {
      ru: 'зафиксировать итог: без мер',
      en: 'record the outcome: no action',
      he: 'לתעד את התוצאה: ללא צעדים',
      ar: 'تسجيل النتيجة: دون إجراء',
    },
    'confirm.reopen_to_triage': {
      ru: 'вернуть сообщение на проверку',
      en: 'send the report back for review',
      he: 'להחזיר את הדיווח לבדיקה',
      ar: 'إعادة البلاغ للمراجعة',
    },
    errChangesNote: {
      ru: 'Укажите комментарий для доработки.',
      en: 'Add a comment for the changes.',
      he: 'יש לכתוב הערה לתיקון.',
      ar: 'اكتب تعليقًا للتعديل.',
    },
    errResponseText: {
      ru: 'Введите текст официального ответа.',
      en: 'Enter the text of the official response.',
      he: 'יש להזין את נוסח התגובה הרשמית.',
      ar: 'أدخل نص الرد الرسمي.',
    },
    errDepartment: {
      ru: 'Выберите отдел для назначения.',
      en: 'Choose a department to assign.',
      he: 'יש לבחור מחלקה להקצאה.',
      ar: 'اختر قسمًا للإسناد.',
    },
    errResolution: {
      ru: 'Укажите описание решения.',
      en: 'Describe the solution.',
      he: 'יש לתאר את הפתרון.',
      ar: 'اكتب وصف الحل.',
    },
    errAddress: {
      ru: 'Укажите уточнённый адрес.',
      en: 'Enter the corrected address.',
      he: 'יש להזין את הכתובת המתוקנת.',
      ar: 'أدخل العنوان المصحّح.',
    },
    errCaseNumber: {
      ru: 'Укажите номер существующего дела.',
      en: 'Enter the number of the existing case.',
      he: 'יש להזין את מספר התיק הקיים.',
      ar: 'أدخل رقم القضية القائمة.',
    },
    actionFailed: {
      ru: 'Не удалось выполнить действие.',
      en: 'The action could not be completed.',
      he: 'לא ניתן לבצע את הפעולה.',
      ar: 'تعذّر تنفيذ الإجراء.',
    },
    actionSaved: { ru: 'Действие сохранено.', en: 'The action is saved.', he: 'הפעולה נשמרה.', ar: 'تم حفظ الإجراء.' },

    // ---- Notes written by actions (stored in every language) ----
    noteRejected: {
      ru: 'Отклонено модератором.',
      en: 'Rejected by the moderator.',
      he: 'נדחתה על ידי המודרטור.',
      ar: 'رفضها المشرف.',
    },
    noteAssigned: {
      ru: 'Назначено в {dept}.',
      en: 'Assigned to: {dept}.',
      he: 'הוקצתה למחלקה: {dept}.',
      ar: 'أُسندت إلى: {dept}.',
    },
    noteReturnedBySupervisor: {
      ru: 'Возвращено на проверку супервайзером.',
      en: 'Sent back for review by the supervisor.',
      he: 'הוחזרה לבדיקה על ידי מנהל המשמרת.',
      ar: 'أعادها مسؤول المناوبة للمراجعة.',
    },
    noteDispatched: {
      ru: 'Супервайзер назначил выезд.',
      en: 'The supervisor scheduled a field visit.',
      he: 'מנהל המשמרת קבע ביקור בשטח.',
      ar: 'حدّد مسؤول المناوبة زيارة ميدانية.',
    },
    noteAddressCorrected: {
      ru: 'Адрес уточнён супервайзером.',
      en: 'The supervisor corrected the address.',
      he: 'מנהל המשמרת תיקן את הכתובת.',
      ar: 'صحّح مسؤول المناوبة العنوان.',
    },
    noteNotConfirmed: {
      ru: 'Нарушение не подтвердилось.',
      en: 'The violation was not confirmed.',
      he: 'ההפרה לא אושרה.',
      ar: 'لم يتم تأكيد المخالفة.',
    },
    noteMerged: {
      ru: 'Объединено с делом {id}.',
      en: 'Merged with case {id}.',
      he: 'אוחד עם תיק {id}.',
      ar: 'دُمج مع القضية {id}.',
    },
    noteOutcomeRecorded: {
      ru: 'Подтверждённый итог зафиксирован супервайзером.',
      en: 'The supervisor recorded the confirmed outcome.',
      he: 'מנהל המשמרת תיעד את התוצאה המאושרת.',
      ar: 'سجّل مسؤول المناوبة النتيجة المؤكدة.',
    },
    noteReopenedByAdmin: {
      ru: 'Возвращено на проверку администратором.',
      en: 'Sent back for review by the administrator.',
      he: 'הוחזר לבדיקה על ידי מנהל המערכת.',
      ar: 'أعادها مدير النظام للمراجعة.',
    },
    noteDemoReset: {
      ru: 'Демо-данные сброшены к исходным',
      en: 'Demo data reset to the original',
      he: 'נתוני ההדגמה אופסו למצב ההתחלתי',
      ar: 'أُعيدت البيانات التجريبية إلى الأصل',
    },
    noteSettingsSaved: {
      ru: 'Настройки портала сохранены',
      en: 'Portal settings saved',
      he: 'הגדרות הפורטל נשמרו',
      ar: 'تم حفظ إعدادات البوابة',
    },

    // ---- Confirm sheet ----
    otpTitle: { ru: 'Подтверждение действия', en: 'Confirm the action', he: 'אישור הפעולה', ar: 'تأكيد الإجراء' },
    otpDemo: { ru: 'Демо-код: {code}', en: 'Demo code: {code}', he: 'קוד הדגמה: {code}', ar: 'رمز تجريبي: {code}' },
    otpLabel: { ru: 'Код подтверждения', en: 'Verification code', he: 'קוד אימות', ar: 'رمز التحقق' },
    otpConfirm: { ru: 'Подтвердить', en: 'Confirm', he: 'אישור', ar: 'تأكيد' },
    otpCancel: { ru: 'Отмена', en: 'Cancel', he: 'ביטול', ar: 'إلغاء' },
    otpWrong: {
      ru: 'Неверный код подтверждения.',
      en: 'Wrong verification code.',
      he: 'קוד האימות שגוי.',
      ar: 'رمز التحقق غير صحيح.',
    },

    // ---- Administration ----
    adminSectionStaff: { ru: 'Сотрудники', en: 'Staff', he: 'עובדים', ar: 'الموظفون' },
    adminSectionSettings: { ru: 'Настройки', en: 'Settings', he: 'הגדרות', ar: 'الإعدادات' },
    adminSectionAudit: { ru: 'Журнал действий', en: 'Action log', he: 'יומן פעולות', ar: 'سجل الإجراءات' },
    adminOnly: {
      ru: 'Раздел администрирования доступен только администратору.',
      en: 'The administration section is available only to administrators.',
      he: 'מדור הניהול זמין רק למנהלי מערכת.',
      ar: 'قسم الإدارة متاح فقط لمديري النظام.',
    },
    entityPetition: { ru: 'Инициатива', en: 'Initiative', he: 'יוזמה', ar: 'مبادرة' },
    entityComplaint: { ru: 'Жалоба', en: 'Complaint', he: 'תלונה', ar: 'شكوى' },
    entityViolation: { ru: 'Нарушение', en: 'Violation', he: 'הפרה', ar: 'مخالفة' },
    entitySystem: { ru: 'Система', en: 'System', he: 'מערכת', ar: 'النظام' },
    auditFilterPetitions: { ru: 'Инициативы', en: 'Initiatives', he: 'יוזמות', ar: 'المبادرات' },
    auditFilterComplaints: { ru: 'Жалобы', en: 'Complaints', he: 'תלונות', ar: 'الشكاوى' },
    auditFilterViolations: { ru: 'Нарушения', en: 'Violations', he: 'הפרות', ar: 'المخالفات' },
    'audit.approve': { ru: 'Опубликовано', en: 'Published', he: 'פורסם', ar: 'تم النشر' },
    'audit.reject': { ru: 'Отклонено', en: 'Rejected', he: 'נדחה', ar: 'تم الرفض' },
    'audit.request_changes': {
      ru: 'Возврат на доработку',
      en: 'Sent back for changes',
      he: 'הוחזר לתיקון',
      ar: 'أُعيد للتعديل',
    },
    'audit.official_response': {
      ru: 'Официальный ответ',
      en: 'Official response',
      he: 'תגובה רשמית',
      ar: 'رد رسمي',
    },
    'audit.assign_department': {
      ru: 'Назначен отдел',
      en: 'Department assigned',
      he: 'הוקצתה מחלקה',
      ar: 'أُسند إلى قسم',
    },
    'audit.resolve': { ru: 'Решено', en: 'Resolved', he: 'טופל', ar: 'تمت المعالجة' },
    'audit.return_to_triage': {
      ru: 'Возврат на проверку',
      en: 'Returned for review',
      he: 'הוחזר לבדיקה',
      ar: 'أُعيد للمراجعة',
    },
    'audit.dispatch_task': {
      ru: 'Назначен выезд',
      en: 'Field visit scheduled',
      he: 'נקבע ביקור בשטח',
      ar: 'تم تحديد زيارة ميدانية',
    },
    'audit.resolve_geo': { ru: 'Адрес уточнён', en: 'Address corrected', he: 'הכתובת תוקנה', ar: 'تم تصحيح العنوان' },
    'audit.mark_invalid': {
      ru: 'Нарушение не подтвердилось',
      en: 'Violation not confirmed',
      he: 'ההפרה לא אושרה',
      ar: 'لم يتم تأكيد المخالفة',
    },
    'audit.merge_case': {
      ru: 'Объединено с другим сообщением',
      en: 'Merged with another report',
      he: 'אוחד עם דיווח אחר',
      ar: 'دُمج مع بلاغ آخر',
    },
    'audit.validated_warning': {
      ru: 'Итог: предупреждение',
      en: 'Outcome: warning',
      he: 'תוצאה: אזהרה',
      ar: 'النتيجة: إنذار',
    },
    'audit.validated_fine': { ru: 'Итог: штраф', en: 'Outcome: fine', he: 'תוצאה: קנס', ar: 'النتيجة: غرامة' },
    'audit.validated_no_action': {
      ru: 'Итог: без мер',
      en: 'Outcome: no action',
      he: 'תוצאה: ללא צעדים',
      ar: 'النتيجة: دون إجراء',
    },
    'audit.reopen_to_triage': {
      ru: 'Повторная проверка',
      en: 'Checked again',
      he: 'בדיקה חוזרת',
      ar: 'مراجعة ثانية',
    },
    'audit.settings_update': {
      ru: 'Обновление настроек',
      en: 'Settings updated',
      he: 'ההגדרות עודכנו',
      ar: 'تم تحديث الإعدادات',
    },
    'audit.reset_mock_data': {
      ru: 'Сброс демо-данных',
      en: 'Demo data reset',
      he: 'איפוס נתוני ההדגמה',
      ar: 'إعادة ضبط البيانات التجريبية',
    },
    'audit.import_snapshot': {
      ru: 'Загрузка демо-данных из файла',
      en: 'Demo data loaded from a file',
      he: 'נתוני הדגמה נטענו מקובץ',
      ar: 'تحميل البيانات التجريبية من ملف',
    },
    'audit.clear_audit_log': {
      ru: 'Очистка журнала действий',
      en: 'Action log cleared',
      he: 'ניקוי יומן הפעולות',
      ar: 'مسح سجل الإجراءات',
    },
    staffTitle: { ru: 'Сотрудники портала', en: 'Portal staff', he: 'עובדי הפורטל', ar: 'موظفو البوابة' },
    staffLead: {
      ru: 'В демо-версии список сотрудников открыт только для просмотра.',
      en: 'In the demo version the staff list is read-only.',
      he: 'בגרסת ההדגמה רשימת העובדים לצפייה בלבד.',
      ar: 'في النسخة التجريبية قائمة الموظفين للعرض فقط.',
    },
    settingsTitle: { ru: 'Настройки портала', en: 'Portal settings', he: 'הגדרות הפורטל', ar: 'إعدادات البوابة' },
    settingMaintenance: { ru: 'Режим обслуживания', en: 'Maintenance mode', he: 'מצב תחזוקה', ar: 'وضع الصيانة' },
    settingMaintenanceHint: {
      ru: 'Временно скрывает действия жителей на время технических работ.',
      en: 'Temporarily hides resident actions during maintenance.',
      he: 'מסתיר זמנית פעולות תושבים בזמן עבודות תחזוקה.',
      ar: 'يخفي إجراءات المقيمين مؤقتًا أثناء أعمال الصيانة.',
    },
    settingPublic: {
      ru: 'Публичные инициативы',
      en: 'Public initiatives',
      he: 'יוזמות ציבוריות',
      ar: 'المبادرات العامة',
    },
    settingPublicHint: {
      ru: 'Показывает опубликованные инициативы на сайте для жителей.',
      en: 'Shows published initiatives on the site for residents.',
      he: 'מציג את היוזמות שפורסמו באתר לתושבים.',
      ar: 'يعرض المبادرات المنشورة على الموقع للمقيمين.',
    },
    settingRequireCode: {
      ru: 'Код подтверждения для действий сотрудников',
      en: 'Verification code for staff actions',
      he: 'קוד אימות לפעולות עובדים',
      ar: 'رمز التحقق لإجراءات الموظفين',
    },
    settingRequireCodeHint: {
      ru: 'Требует код подтверждения для модерации, жалоб и нарушений.',
      en: 'Requires a verification code for reviewing initiatives, complaints and violations.',
      he: 'דורש קוד אימות לבדיקת יוזמות, תלונות והפרות.',
      ar: 'يتطلب رمز تحقق لمراجعة المبادرات والشكاوى والمخالفات.',
    },
    settingCodeHint: {
      ru: 'Подсказка демо-кода',
      en: 'Demo code hint',
      he: 'רמז לקוד ההדגמה',
      ar: 'تلميح الرمز التجريبي',
    },
    settingCodeHintText: {
      ru: 'Показывает код 123456 в диалоге подтверждения.',
      en: 'Shows the code 123456 in the confirmation dialog.',
      he: 'מציג את הקוד 123456 בחלון האישור.',
      ar: 'يعرض الرمز 123456 في نافذة التأكيد.',
    },
    settingLocale: { ru: 'Язык по умолчанию', en: 'Default language', he: 'שפת ברירת מחדל', ar: 'اللغة الافتراضية' },
    settingLocaleHint: {
      ru: 'Язык для сотрудника, который ещё не выбрал свой.',
      en: 'Language for staff members who have not chosen their own yet.',
      he: 'שפה לעובדים שעוד לא בחרו שפה משלהם.',
      ar: 'اللغة للموظفين الذين لم يختاروا لغتهم بعد.',
    },
    btnSaveSettings: { ru: 'Сохранить настройки', en: 'Save settings', he: 'שמירת ההגדרות', ar: 'حفظ الإعدادات' },
    settingsSaved: { ru: 'Настройки сохранены.', en: 'Settings saved.', he: 'ההגדרות נשמרו.', ar: 'تم حفظ الإعدادات.' },
    confirmSaveSettings: {
      ru: 'Подтвердите сохранение настроек портала.',
      en: 'Confirm saving the portal settings.',
      he: 'אשרו את שמירת הגדרות הפורטל.',
      ar: 'أكّد حفظ إعدادات البوابة.',
    },
    demoDataTitle: { ru: 'Демо-данные', en: 'Demo data', he: 'נתוני הדגמה', ar: 'بيانات تجريبية' },
    demoDataLead: {
      ru: 'Чтобы перенести демо-данные в другой браузер или в приложение, сохраните их в файл и загрузите этот файл там. В приложении жителя: Профиль › Демо-режим. В приложении инспектора: Помощь › Демо-режим.',
      en: 'To move the demo data to another browser or to an app, save it to a file and load that file there. In the resident app: Profile › Demo mode. In the inspector app: Help › Demo mode.',
      he: 'כדי להעביר את נתוני ההדגמה לדפדפן אחר או לאפליקציה, שמרו אותם בקובץ וטענו את הקובץ שם. באפליקציית התושב: פרופיל › מצב הדגמה. באפליקציית הפקח: עזרה › מצב הדגמה.',
      ar: 'لنقل البيانات التجريبية إلى متصفح آخر أو إلى تطبيق، احفظها في ملف ثم حمّل الملف هناك. في تطبيق المقيم: الملف الشخصي › الوضع التجريبي. في تطبيق المفتش: المساعدة › الوضع التجريبي.',
    },
    btnExport: {
      ru: 'Сохранить демо-данные в файл',
      en: 'Save demo data to a file',
      he: 'שמירת נתוני ההדגמה לקובץ',
      ar: 'حفظ البيانات التجريبية في ملف',
    },
    btnImport: {
      ru: 'Загрузить демо-данные из файла',
      en: 'Load demo data from a file',
      he: 'טעינת נתוני הדגמה מקובץ',
      ar: 'تحميل البيانات التجريبية من ملف',
    },
    exportDone: {
      ru: 'Демо-данные сохранены в файл.',
      en: 'Demo data saved to a file.',
      he: 'נתוני ההדגמה נשמרו בקובץ.',
      ar: 'تم حفظ البيانات التجريبية في ملف.',
    },
    confirmImport: {
      ru: 'Подтвердите загрузку демо-данных из файла. Текущие данные будут заменены.',
      en: 'Confirm loading demo data from a file. The current data will be replaced.',
      he: 'אשרו טעינת נתוני הדגמה מקובץ. הנתונים הנוכחיים יוחלפו.',
      ar: 'أكّد تحميل البيانات التجريبية من ملف. ستُستبدل البيانات الحالية.',
    },
    importVersionMismatch: {
      ru: 'Файл сохранён в версии {file}, текущая версия — {current}. Сохраните демо-данные заново.',
      en: 'The file was saved in version {file}, the current version is {current}. Save the demo data again.',
      he: 'הקובץ נשמר בגרסה {file}, הגרסה הנוכחית היא {current}. שמרו את נתוני ההדגמה מחדש.',
      ar: 'حُفظ الملف في الإصدار {file}، والإصدار الحالي هو {current}. احفظ البيانات التجريبية من جديد.',
    },
    importFailed: {
      ru: 'Не удалось загрузить демо-данные из файла.',
      en: 'Could not load the demo data from the file.',
      he: 'לא ניתן לטעון את נתוני ההדגמה מהקובץ.',
      ar: 'تعذّر تحميل البيانات التجريبية من الملف.',
    },
    importUnreadable: {
      ru: 'Не удалось прочитать файл.',
      en: 'Could not read the file.',
      he: 'לא ניתן לקרוא את הקובץ.',
      ar: 'تعذّرت قراءة الملف.',
    },
    importDone: {
      ru: 'Демо-данные загружены из файла.',
      en: 'Demo data loaded from the file.',
      he: 'נתוני ההדגמה נטענו מהקובץ.',
      ar: 'تم تحميل البيانات التجريبية من الملف.',
    },
    resetTitle: { ru: 'Сброс демо-данных', en: 'Reset demo data', he: 'איפוס נתוני ההדגמה', ar: 'إعادة ضبط البيانات التجريبية' },
    resetLead: {
      ru: 'Сброс вернёт инициативы, жалобы, сообщения о нарушениях и журнал действий к исходным демо-данным. Вы останетесь в системе.',
      en: 'Resetting returns the initiatives, complaints, violation reports and the action log to the original demo data. You stay signed in.',
      he: 'האיפוס יחזיר את היוזמות, התלונות, הדיווחים על הפרות ויומן הפעולות לנתוני ההדגמה המקוריים. תישארו מחוברים.',
      ar: 'ستعيد إعادة الضبط المبادرات والشكاوى وبلاغات المخالفات وسجل الإجراءات إلى البيانات التجريبية الأصلية. ستبقى مسجّلًا للدخول.',
    },
    btnReset: { ru: 'Сбросить демо-данные', en: 'Reset demo data', he: 'איפוס נתוני ההדגמה', ar: 'إعادة ضبط البيانات التجريبية' },
    btnClearAudit: {
      ru: 'Очистить журнал действий',
      en: 'Clear the action log',
      he: 'ניקוי יומן הפעולות',
      ar: 'مسح سجل الإجراءات',
    },
    confirmReset: {
      ru: 'Подтвердите сброс демо-данных к исходным.',
      en: 'Confirm resetting the demo data to the original.',
      he: 'אשרו את איפוס נתוני ההדגמה למצב המקורי.',
      ar: 'أكّد إعادة ضبط البيانات التجريبية إلى الأصل.',
    },
    resetDone: {
      ru: 'Демо-данные сброшены. Обновите открытые разделы, чтобы увидеть изменения.',
      en: 'Demo data reset. Reload the open sections to see the changes.',
      he: 'נתוני ההדגמה אופסו. רעננו את המדורים הפתוחים כדי לראות את השינויים.',
      ar: 'تمت إعادة ضبط البيانات التجريبية. أعد تحميل الأقسام المفتوحة لرؤية التغييرات.',
    },
    confirmClearAudit: {
      ru: 'Подтвердите очистку журнала действий.',
      en: 'Confirm clearing the action log.',
      he: 'אשרו את ניקוי יומן הפעולות.',
      ar: 'أكّد مسح سجل الإجراءات.',
    },
    clearDone: {
      ru: 'Журнал действий очищен. В нём осталась только запись об очистке.',
      en: 'The action log is cleared. Only the entry about the clearing is left.',
      he: 'יומן הפעולות נוקה. נשארה בו רק הרשומה על הניקוי.',
      ar: 'تم مسح سجل الإجراءات. لم يبق فيه سوى سجل المسح.',
    },
    auditLead: {
      ru: 'Здесь записаны важные действия сотрудников: проверка инициатив, работа с жалобами и сообщениями о нарушениях.',
      en: 'Important staff actions are recorded here: reviewing initiatives, handling complaints and violation reports.',
      he: 'כאן נרשמות פעולות חשובות של העובדים: בדיקת יוזמות, טיפול בתלונות ובדיווחים על הפרות.',
      ar: 'تُسجَّل هنا إجراءات الموظفين المهمة: مراجعة المبادرات ومعالجة الشكاوى وبلاغات المخالفات.',
    },
  };

  let _locale = FALLBACK_LOCALE;
  const _listeners = [];

  function isLocale(value) {
    return IDS.includes(value);
  }

  function personalLocale() {
    try {
      const saved = localStorage.getItem(STORAGE_KEY);
      return isLocale(saved) ? saved : null;
    } catch (_) {
      return null;
    }
  }

  /** The administrator's default: from the loaded store, otherwise from the saved demo data. */
  function defaultLocale() {
    try {
      if (global.GesherMockStore && global.GesherMockStore.getSettings) {
        const value = global.GesherMockStore.getSettings()?.defaultLocale;
        if (isLocale(value)) {
          return value;
        }
      }
    } catch (_) {
      // Demo data is not loaded yet: read what a previous visit saved.
    }
    try {
      const raw = localStorage.getItem(MOCK_DATA_KEY);
      const value = raw ? JSON.parse(raw)?.settings?.defaultLocale : null;
      if (isLocale(value)) {
        return value;
      }
    } catch (_) {
      // Unreadable data: use the fallback.
    }
    return FALLBACK_LOCALE;
  }

  function resolveLocale() {
    return personalLocale() || defaultLocale();
  }

  function getLocale() {
    return _locale;
  }

  function isRtl(locale = _locale) {
    return RTL.has(locale);
  }

  function interpolate(template, params) {
    if (!params) {
      return template;
    }
    return template.replace(/\{(\w+)\}/g, (match, name) =>
      Object.prototype.hasOwnProperty.call(params, name) ? params[name] : match,
    );
  }

  function t(key, params) {
    const entry = S[key];
    if (!entry) {
      return key;
    }
    return interpolate(entry[_locale] || entry.en || entry.ru || key, params);
  }

  /**
   * Text that depends on a number (queue tiles): an entry whose language value is {category: text},
   * the categories of Intl.PluralRules for that language (ru: one/few/many, he: one/two/other,
   * ar: zero/one/two/few/many/other, en: one/other). A category with no text falls back to "other".
   */
  function tPlural(key, count) {
    const entry = S[key];
    const forms = entry && entry[_locale];
    if (!forms || typeof forms === 'string') {
      return t(key);
    }
    const category = new Intl.PluralRules(INTL[_locale]).select(Number(count) || 0);
    return forms[category] || forms.other || forms.many || Object.values(forms)[0];
  }

  /** The forms of a number-dependent text in one language ({category: text}); null for a plain text. */
  function pluralForms(key, id) {
    const forms = S[key] && S[key][id];
    return forms && typeof forms === 'object' ? { ...forms } : null;
  }

  /** The same text in every language, for data the portal writes (notes, audit entries). */
  function text4(key, params) {
    const entry = S[key];
    const out = {};
    for (const id of IDS) {
      const own = params
        ? Object.fromEntries(
            Object.entries(params).map(([name, value]) => [
              name,
              typeof value === 'function' ? value(id) : value,
            ]),
          )
        : null;
      out[id] = interpolate((entry && entry[id]) || key, own);
    }
    return out;
  }

  /**
   * Seed content is {ru, en, he, ar}. Resolve to the interface language, then en, ru, any.
   * Plain strings (typed by staff or older data) are returned as is.
   */
  function loc(value) {
    if (value == null) {
      return '';
    }
    if (typeof value === 'string') {
      return value;
    }
    for (const id of [_locale, 'en', 'ru']) {
      if (value[id]) {
        return value[id];
      }
    }
    return Object.values(value).find(Boolean) || '';
  }

  function formatDate(iso) {
    if (!iso) {
      return '';
    }
    const date = new Date(iso);
    if (Number.isNaN(date.getTime())) {
      return '';
    }
    return new Intl.DateTimeFormat(INTL[_locale], {
      day: '2-digit',
      month: '2-digit',
      year: 'numeric',
    }).format(date);
  }

  function formatDateTime(iso) {
    const date = new Date(iso);
    if (Number.isNaN(date.getTime())) {
      return String(iso || '');
    }
    return new Intl.DateTimeFormat(INTL[_locale], {
      day: '2-digit',
      month: '2-digit',
      year: 'numeric',
      hour: '2-digit',
      minute: '2-digit',
    }).format(date);
  }

  function formatNumber(value) {
    return new Intl.NumberFormat(INTL[_locale]).format(Number(value) || 0);
  }

  /** Static texts of the page: data-i18n (text), data-i18n-html (markup of the dictionary), data-i18n-attr. */
  function applyStatic(root = document) {
    root.querySelectorAll('[data-i18n]').forEach((el) => {
      el.textContent = t(el.getAttribute('data-i18n'));
    });
    root.querySelectorAll('[data-i18n-attr]').forEach((el) => {
      el.getAttribute('data-i18n-attr')
        .split(';')
        .forEach((pair) => {
          const [attr, key] = pair.split(':').map((part) => part.trim());
          if (attr && key) {
            el.setAttribute(attr, t(key));
          }
        });
    });
    const titleKey = document.documentElement.getAttribute('data-page-title');
    if (titleKey) {
      document.title = `G.E.S.H.E.R. — ${t(titleKey)}`;
    }
  }

  function applyDocument() {
    document.documentElement.lang = _locale;
    document.documentElement.dir = isRtl() ? 'rtl' : 'ltr';
    applyStatic();
  }

  function setLocale(next, options = {}) {
    const value = isLocale(next) ? next : FALLBACK_LOCALE;
    const changed = value !== _locale;
    _locale = value;
    if (options.remember) {
      try {
        localStorage.setItem(STORAGE_KEY, value);
      } catch (_) {
        // Private mode: the choice lives until the page is closed.
      }
    }
    applyDocument();
    syncSwitchers();
    if (changed || options.force) {
      _listeners.forEach((listener) => listener(value));
    }
  }

  /** Called when the demo data is loaded or the default changed: only matters without a personal choice. */
  function refresh() {
    const next = resolveLocale();
    if (next !== _locale) {
      setLocale(next);
    }
  }

  function onChange(listener) {
    _listeners.push(listener);
  }

  function switcherHtml(id) {
    const options = LOCALES.map(
      (item) =>
        `<option value="${item.id}" lang="${item.id}"${item.id === _locale ? ' selected' : ''}>${item.name}</option>`,
    ).join('');
    return `
      <label class="sr-only" for="${id}" data-i18n="localeLabel">${t('localeLabel')}</label>
      <select id="${id}" class="input locale-select" data-locale-select>${options}</select>`;
  }

  function syncSwitchers() {
    document.querySelectorAll('[data-locale-select]').forEach((select) => {
      select.value = _locale;
    });
  }

  /** Puts the language switch into `host` (a container); the choice is remembered and applied at once. */
  function mountSwitcher(host, id = 'locale-select') {
    if (!host) {
      return;
    }
    host.innerHTML = switcherHtml(id);
    host.querySelector('select').addEventListener('change', (event) => {
      setLocale(event.target.value, { remember: true });
    });
  }

  /**
   * Keeps what the user typed while a block is drawn again in another language.
   * `draw` re-renders `container`; fields are matched by id.
   */
  function redrawKeepingFields(container, draw) {
    const saved = new Map();
    container.querySelectorAll('input[id], textarea[id], select[id]').forEach((field) => {
      saved.set(field.id, field.type === 'checkbox' ? field.checked : field.value);
    });
    draw();
    saved.forEach((value, id) => {
      const field = container.querySelector(`#${CSS.escape(id)}`);
      if (!field) {
        return;
      }
      if (field.type === 'checkbox') {
        field.checked = value;
      } else {
        field.value = value;
      }
    });
  }

  /** Start: apply the language the page should open in (nothing is saved). */
  function init() {
    _locale = resolveLocale();
    applyDocument();
  }

  global.GesherI18n = {
    LOCALES,
    getLocale,
    isRtl,
    setLocale,
    refresh,
    onChange,
    mountSwitcher,
    applyStatic,
    redrawKeepingFields,
    personalLocale,
    pluralForms,
    init,
  };
  global.t = t;
  global.tPlural = tPlural;
  global.text4 = text4;
  global.loc = loc;
  global.formatDate = formatDate;
  global.formatDateTime = formatDateTime;
  global.formatNumber = formatNumber;

  init();
})(window);

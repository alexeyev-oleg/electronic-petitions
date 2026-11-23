import 'package:flutter/material.dart';
import '../../core/utils/bidi.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static const supportedLocales = [
    Locale('en'),
    Locale('he'),
    Locale('ru'),
    Locale('ar'),
  ];

  /// Raw string table (language → key → value) for tests, e.g. the
  /// tester's jargon scanner. Not for production code.
  @visibleForTesting
  static Map<String, Map<String, String>> get debugTable => _strings;

  static const _strings = {
    'en': {
      'brandTagline': 'Your voice. Your city.',
      'inspectorAppBadge': 'Inspector',
      'signIn': 'Inspector sign in',
      'emailLabel': 'Work email',
      'passwordLabel': 'Password',
      'signInAction': 'Sign in',
      'signOutAction': 'Sign out',
      'languageLabel': 'Language',
      'invalidCredentials': 'Wrong email or password.',
      'unknownError': 'Unable to sign in right now.',
      'inspectorHomeTitle': 'Inspector workspace',
      'inspectorHomeSubtitle':
          'Review violation reports and record the outcome of field visits.',
      'badgeIdLabel': 'Badge number',
      'openTriageQueueAction': 'Open new reports',
      'openDispatchQueueAction': 'Open field visits',
      'dispatchQueueTitle': 'Field visits',
      'dispatchTaskDetail': 'Field visit details',
      'dispatchTaskNotFound': 'Field visit not found.',
      'emptyDispatchQueue': 'No field visits match the selected filter.',
      'filterDispatchAssigned': 'Assigned',
      'filterDispatchInField': 'On site',
      'filterDispatchCompleted': 'Completed',
      'startFieldVisitAction': 'Start field visit',
      'dispatchActionsTitle': 'Field visit actions',
      'oversightNoteLabel': 'Supervisor note',
      'triageQueueTitle': 'New reports',
      'triageReportDetail': 'Report details',
      'triageReportNotFound': 'Report not found.',
      'emptyTriageQueue': 'No reports match the selected filters.',
      'loadErrorMessage': 'Couldn\'t load reports.',
      'retryAction': 'Retry',
      'filterAll': 'All',
      'filterTriage': 'New',
      'filterReviewRequired': 'Needs review',
      'filterTrustAll': 'Any reliability',
      'filterTrustStandard': 'Standard reliability',
      'filterTrustLowGeo': 'Location not confirmed',
      'trustLevelLabel': 'Report reliability',
      'locationLabel': 'Location',
      'coordinatesLabel': 'Coordinates',
      'submittedAtLabel': 'Submitted',
      'geoMismatchNotice':
          'The photo location doesn\'t match the address. Check the address manually.',
      'evidenceSectionTitle': 'Evidence',
      'videoLabel': 'Video',
      'queueCountLabel': 'Reports in queue: {count}',
      'inspectorActionsTitle': 'Inspector actions',
      'markInvalidAction': 'Mark as not confirmed',
      'mergeCaseAction': 'Merge with another report',
      'dispatchTaskAction': 'Schedule field visit',
      'validatedOutcomeTitle': 'Visit outcome',
      'validateWarningAction': 'Issue a warning',
      'validateFineAction': 'Issue a fine',
      'validateNoActionAction': 'Close with no action',
      'sensitiveActionTitle': 'Confirm action',
      'sensitiveActionMessage':
          'Enter the verification code to confirm this action.',
      'confirmSensitiveAction': 'Confirm action',
      'cancelAction': 'Cancel',
      'otpCodeLabel': 'Verification code',
      'otpInvalid': 'Invalid verification code.',
      'mockOtpHint': 'Demo: verification code {code}',
      'actionAppliedNotice': 'Action saved.',
      'actionFailedMessage': 'Unable to apply this action.',
      'reportClosedNotice':
          'This report is closed. No further actions are available.',
      'actionNoteLabel': 'Action note',
      'mergeCaseDialogTitle': 'Merge with another report',
      'mergeCaseIdLabel': 'Report number',
      'mergeCaseNote': 'Merged with report {caseId}',
      'helpTitle': 'Help & FAQ',
      'openHelpAction': 'Help & FAQ',
      'kpiSectionTitle': 'Queue overview',
      'kpiTriageOpen': 'New',
      'kpiLowTrust': 'Location not confirmed',
      'kpiDispatchActive': 'Active field visits',
      'kpiDispatchDone': 'Completed visits',
      'faqQuestionOtp': 'Which verification code do I enter?',
      'faqAnswerOtp': 'In the demo version the code is always 123456.',
      'faqQuestionTriage': 'What is “New reports”?',
      'faqAnswerTriage':
          'Residents\' violation reports that nobody has checked yet. Look at the photos, the location and the report reliability, then schedule a field visit, merge it with another report or close it.',
      'faqQuestionDispatch': 'What are “Field visits”?',
      'faqAnswerDispatch':
          'Field visits assigned to you. On site, tap “Start field visit”; after the check, record the outcome: a warning, a fine or closing with no action.',
      'faqQuestionSync': 'How do I see the same data as in the portal?',
      'faqAnswerSync':
          'In the staff portal, save the demo data to a file (Settings → Demo data). Then here: Help → Demo mode → “Load demo data from a file”.',
      'faqQuestionIds': 'Why do report numbers match the resident app?',
      'faqAnswerIds':
          'In the demo version residents, city staff and inspectors see the same reports, so you can follow a report all the way through.',
      'demoModeTitle': 'Demo mode',
      'demoModeIntro':
          'This is a demo version: the data is fictional and actions are not sent anywhere.',
      'demoLoadFromFileAction': 'Load demo data from a file',
      'demoLoadFromFileHelp':
          'Pick the file saved in the staff portal (Settings → Demo data) to see the same reports as in the portal.',
      'demoLoadSuccess': 'Demo data loaded.',
      'demoLoadFailed':
          'Couldn\'t load the file. Make sure it\'s a demo data file from the staff portal.',
      'demoVersionMismatch':
          'The file was saved in version {snapshotVersion}, but the app uses {currentVersion}. Save the demo data in the portal again.',
      'demoCredentialsHint': 'Demo sign-in: {email} / {password}',
      'inspectorDefaultName': 'Municipal inspector',
      'statusTriage': 'Received',
      'statusReviewRequired': 'Needs review',
      'statusDispatchTask': 'Field visit scheduled',
      'statusFieldInProgress': 'Inspector on site',
      'statusInvalid': 'Not confirmed',
      'statusMerged': 'Merged with another report',
      'statusValidatedWarning': 'Warning issued',
      'statusValidatedFine': 'Fine issued',
      'statusValidatedNoAction': 'Closed, no action',
      'trustValueStandard': 'Standard',
      'trustValueLowLocation': 'Location not confirmed',
      'appVersionLine': 'Version {version} (build {build}) · demo data {seed}',
      'demoRibbon': 'Demo',
    },
    'he': {
      'brandTagline': 'הקול שלך. העיר שלך.',
      'inspectorAppBadge': 'פיקוח',
      'signIn': 'כניסת פקחים',
      'emailLabel': 'דוא״ל עבודה',
      'passwordLabel': 'סיסמה',
      'signInAction': 'התחברות',
      'signOutAction': 'יציאה',
      'languageLabel': 'שפה',
      'invalidCredentials': 'כתובת הדוא״ל או הסיסמה שגויים.',
      'unknownError': 'לא ניתן להתחבר כעת.',
      'inspectorHomeTitle': 'סביבת פיקוח',
      'inspectorHomeSubtitle':
          'בדיקת דיווחים על הפרות ותיעוד תוצאות הביקורים בשטח.',
      'badgeIdLabel': 'מספר תג',
      'openTriageQueueAction': 'פתיחת דיווחים חדשים',
      'openDispatchQueueAction': 'פתיחת ביקורים בשטח',
      'dispatchQueueTitle': 'ביקורים בשטח',
      'dispatchTaskDetail': 'פרטי הביקור בשטח',
      'dispatchTaskNotFound': 'הביקור בשטח לא נמצא.',
      'emptyDispatchQueue': 'אין ביקורים בשטח לפי הסינון שנבחר.',
      'filterDispatchAssigned': 'הוקצה',
      'filterDispatchInField': 'בשטח',
      'filterDispatchCompleted': 'הושלם',
      'startFieldVisitAction': 'התחלת ביקור בשטח',
      'dispatchActionsTitle': 'פעולות בביקור בשטח',
      'oversightNoteLabel': 'הערת האחראי/ת',
      'triageQueueTitle': 'דיווחים חדשים',
      'triageReportDetail': 'פרטי הדיווח',
      'triageReportNotFound': 'הדיווח לא נמצא.',
      'emptyTriageQueue': 'אין דיווחים לפי הסינון שנבחר.',
      'loadErrorMessage': 'לא ניתן לטעון את הדיווחים.',
      'retryAction': 'נסו שוב',
      'filterAll': 'הכל',
      'filterTriage': 'חדשים',
      'filterReviewRequired': 'דורש בדיקה',
      'filterTrustAll': 'כל רמות האמינות',
      'filterTrustStandard': 'אמינות רגילה',
      'filterTrustLowGeo': 'המיקום לא אומת',
      'trustLevelLabel': 'אמינות הדיווח',
      'locationLabel': 'מיקום',
      'coordinatesLabel': 'קואורדינטות',
      'submittedAtLabel': 'הוגש',
      'geoMismatchNotice':
          'מיקום הצילום לא תואם לכתובת. יש לבדוק את הכתובת ידנית.',
      'evidenceSectionTitle': 'ראיות',
      'videoLabel': 'וידאו',
      'queueCountLabel': 'דיווחים בתור: {count}',
      'inspectorActionsTitle': 'פעולות הפקח',
      'markInvalidAction': 'סימון: לא אושר',
      'mergeCaseAction': 'איחוד עם דיווח אחר',
      'dispatchTaskAction': 'קביעת ביקור בשטח',
      'validatedOutcomeTitle': 'תוצאת הביקור',
      'validateWarningAction': 'מתן אזהרה',
      'validateFineAction': 'מתן קנס',
      'validateNoActionAction': 'סגירה ללא צעדים',
      'sensitiveActionTitle': 'אישור פעולה',
      'sensitiveActionMessage': 'הזינו את קוד האימות כדי לאשר את הפעולה.',
      'confirmSensitiveAction': 'אישור פעולה',
      'cancelAction': 'ביטול',
      'otpCodeLabel': 'קוד אימות',
      'otpInvalid': 'קוד אימות לא תקין.',
      'mockOtpHint': 'הדגמה: קוד אימות {code}',
      'actionAppliedNotice': 'הפעולה נשמרה.',
      'actionFailedMessage': 'לא ניתן לבצע פעולה זו.',
      'reportClosedNotice': 'הדיווח סגור ואין פעולות נוספות.',
      'actionNoteLabel': 'הערת פעולה',
      'mergeCaseDialogTitle': 'איחוד עם דיווח אחר',
      'mergeCaseIdLabel': 'מספר הדיווח',
      'mergeCaseNote': 'אוחד עם הדיווח {caseId}',
      'helpTitle': 'עזרה ושאלות',
      'openHelpAction': 'עזרה',
      'kpiSectionTitle': 'סקירת תורים',
      'kpiTriageOpen': 'חדשים',
      'kpiLowTrust': 'המיקום לא אומת',
      'kpiDispatchActive': 'ביקורים פעילים בשטח',
      'kpiDispatchDone': 'ביקורים שהסתיימו',
      'faqQuestionOtp': 'איזה קוד אימות להזין?',
      'faqAnswerOtp': 'בגרסת ההדגמה הקוד הוא תמיד 123456.',
      'faqQuestionTriage': 'מה זה „דיווחים חדשים“?',
      'faqAnswerTriage':
          'דיווחים של תושבים על הפרות שעדיין לא נבדקו. בדקו את התמונות, המיקום ואמינות הדיווח, ואז קבעו ביקור בשטח, אחדו עם דיווח אחר או סגרו.',
      'faqQuestionDispatch': 'מה זה „ביקורים בשטח“?',
      'faqAnswerDispatch':
          'ביקורים בשטח שהוקצו לכם. במקום, הקישו „התחלת ביקור בשטח“, ואחרי הבדיקה תעדו את התוצאה: אזהרה, קנס או סגירה ללא צעדים.',
      'faqQuestionSync': 'איך רואים את אותם נתונים כמו בפורטל?',
      'faqAnswerSync':
          'בפורטל העובדים שמרו את נתוני ההדגמה לקובץ (הגדרות ← נתוני הדגמה). ואז כאן: עזרה ← מצב הדגמה ← „טעינת נתוני הדגמה מקובץ“.',
      'faqQuestionIds': 'למה מספרי הדיווחים זהים לאפליקציית התושבים?',
      'faqAnswerIds':
          'בגרסת ההדגמה תושבים, עובדי העירייה ופקחים רואים את אותם דיווחים, כך שאפשר לעקוב אחרי דיווח לאורך כל הדרך.',
      'demoModeTitle': 'מצב הדגמה',
      'demoModeIntro':
          'זו גרסת הדגמה: הנתונים בדויים והפעולות לא נשלחות לשום מקום.',
      'demoLoadFromFileAction': 'טעינת נתוני הדגמה מקובץ',
      'demoLoadFromFileHelp':
          'בחרו את הקובץ שנשמר בפורטל העובדים (הגדרות ← נתוני הדגמה) כדי לראות את אותם דיווחים כמו בפורטל.',
      'demoLoadSuccess': 'נתוני ההדגמה נטענו.',
      'demoLoadFailed':
          'לא ניתן לטעון את הקובץ. ודאו שזה קובץ נתוני הדגמה מפורטל העובדים.',
      'demoVersionMismatch':
          'הקובץ נשמר בגרסה {snapshotVersion}, והאפליקציה משתמשת בגרסה {currentVersion}. שמרו שוב את נתוני ההדגמה בפורטל.',
      'demoCredentialsHint': 'כניסת הדגמה: {email} / {password}',
      'inspectorDefaultName': 'פקח/ית עירוני/ת',
      'statusTriage': 'התקבל',
      'statusReviewRequired': 'דורש בדיקה',
      'statusDispatchTask': 'נקבע ביקור בשטח',
      'statusFieldInProgress': 'פקח בשטח',
      'statusInvalid': 'לא אושר',
      'statusMerged': 'אוחד עם דיווח אחר',
      'statusValidatedWarning': 'ניתנה אזהרה',
      'statusValidatedFine': 'ניתן קנס',
      'statusValidatedNoAction': 'נסגר ללא צעדים',
      'trustValueStandard': 'רגילה',
      'trustValueLowLocation': 'המיקום לא אומת',
      'appVersionLine': 'גרסה {version} (בנייה {build}) · נתוני הדגמה {seed}',
      'demoRibbon': 'הדגמה',
    },
    'ru': {
      'brandTagline': 'Ваш голос. Ваш город.',
      'inspectorAppBadge': 'Инспектор',
      'signIn': 'Вход для инспектора',
      'emailLabel': 'Рабочая почта',
      'passwordLabel': 'Пароль',
      'signInAction': 'Войти',
      'signOutAction': 'Выйти',
      'languageLabel': 'Язык',
      'invalidCredentials': 'Неверная почта или пароль.',
      'unknownError': 'Сейчас войти не удалось.',
      'inspectorHomeTitle': 'Рабочее место инспектора',
      'inspectorHomeSubtitle':
          'Проверяйте сообщения о нарушениях и фиксируйте результат выезда.',
      'badgeIdLabel': 'Номер жетона',
      'openTriageQueueAction': 'Открыть новые сообщения',
      'openDispatchQueueAction': 'Открыть выезды',
      'dispatchQueueTitle': 'Выезды',
      'dispatchTaskDetail': 'Детали выезда',
      'dispatchTaskNotFound': 'Выезд не найден.',
      'emptyDispatchQueue': 'Нет выездов по выбранному фильтру.',
      'filterDispatchAssigned': 'Назначено',
      'filterDispatchInField': 'На месте',
      'filterDispatchCompleted': 'Завершено',
      'startFieldVisitAction': 'Начать выезд',
      'dispatchActionsTitle': 'Действия на выезде',
      'oversightNoteLabel': 'Комментарий руководителя',
      'triageQueueTitle': 'Новые сообщения',
      'triageReportDetail': 'Сообщение о нарушении',
      'triageReportNotFound': 'Сообщение не найдено.',
      'emptyTriageQueue': 'Нет сообщений по выбранным фильтрам.',
      'loadErrorMessage': 'Не удалось загрузить сообщения.',
      'retryAction': 'Повторить',
      'filterAll': 'Все',
      'filterTriage': 'Новые',
      'filterReviewRequired': 'Нужна проверка',
      'filterTrustAll': 'Любая надёжность',
      'filterTrustStandard': 'Обычная надёжность',
      'filterTrustLowGeo': 'Место не подтверждено',
      'trustLevelLabel': 'Надёжность сообщения',
      'locationLabel': 'Место',
      'coordinatesLabel': 'Координаты',
      'submittedAtLabel': 'Подано',
      'geoMismatchNotice':
          'Место съёмки не совпадает с указанным адресом. Проверьте адрес вручную.',
      'evidenceSectionTitle': 'Доказательства',
      'videoLabel': 'Видео',
      'queueCountLabel': 'Сообщений в очереди: {count}',
      'inspectorActionsTitle': 'Действия инспектора',
      'markInvalidAction': 'Отметить: не подтвердилось',
      'mergeCaseAction': 'Объединить с другим сообщением',
      'dispatchTaskAction': 'Назначить выезд',
      'validatedOutcomeTitle': 'Результат выезда',
      'validateWarningAction': 'Вынести предупреждение',
      'validateFineAction': 'Выписать штраф',
      'validateNoActionAction': 'Закрыть без мер',
      'sensitiveActionTitle': 'Подтверждение действия',
      'sensitiveActionMessage':
          'Введите код подтверждения, чтобы выполнить действие.',
      'confirmSensitiveAction': 'Подтвердить',
      'cancelAction': 'Отмена',
      'otpCodeLabel': 'Код подтверждения',
      'otpInvalid': 'Неверный код подтверждения.',
      'mockOtpHint': 'Демо: код подтверждения {code}',
      'actionAppliedNotice': 'Действие сохранено.',
      'actionFailedMessage': 'Не удалось выполнить действие.',
      'reportClosedNotice':
          'Сообщение закрыто, дальнейшие действия недоступны.',
      'actionNoteLabel': 'Примечание к действию',
      'mergeCaseDialogTitle': 'Объединить с другим сообщением',
      'mergeCaseIdLabel': 'Номер сообщения',
      'mergeCaseNote': 'Объединено с сообщением {caseId}',
      'helpTitle': 'Справка и FAQ',
      'openHelpAction': 'Справка',
      'kpiSectionTitle': 'Обзор очередей',
      'kpiTriageOpen': 'Новые',
      'kpiLowTrust': 'Место не подтверждено',
      'kpiDispatchActive': 'Активные выезды',
      'kpiDispatchDone': 'Завершённые выезды',
      'faqQuestionOtp': 'Какой код подтверждения вводить?',
      'faqAnswerOtp': 'В демонстрационной версии код всегда 123456.',
      'faqQuestionTriage': 'Что такое «Новые сообщения»?',
      'faqAnswerTriage':
          'Сообщения жителей о нарушениях, которые ещё никто не проверял. Посмотрите фото, место и надёжность сообщения, затем назначьте выезд, объедините с другим сообщением или закройте.',
      'faqQuestionDispatch': 'Что такое «Выезды»?',
      'faqAnswerDispatch':
          'Выезды, назначенные вам. На месте нажмите «Начать выезд», а после проверки зафиксируйте результат: предупреждение, штраф или закрытие без мер.',
      'faqQuestionSync': 'Как увидеть те же данные, что в портале?',
      'faqAnswerSync':
          'В портале сотрудников сохраните демо-данные в файл (Настройки → Демо-данные). Затем здесь: Справка → Демо-режим → «Загрузить демо-данные из файла».',
      'faqQuestionIds':
          'Почему номера сообщений совпадают с приложением жителя?',
      'faqAnswerIds':
          'В демонстрационной версии жители, сотрудники мэрии и инспекторы видят одни и те же сообщения — так можно проследить путь сообщения от начала до конца.',
      'demoModeTitle': 'Демо-режим',
      'demoModeIntro':
          'Это демонстрационная версия: данные вымышлены, действия никуда не отправляются.',
      'demoLoadFromFileAction': 'Загрузить демо-данные из файла',
      'demoLoadFromFileHelp':
          'Выберите файл, сохранённый в портале сотрудников (Настройки → Демо-данные), чтобы видеть те же сообщения, что и в портале.',
      'demoLoadSuccess': 'Демо-данные загружены.',
      'demoLoadFailed':
          'Не удалось загрузить файл. Проверьте, что это файл демо-данных из портала сотрудников.',
      'demoVersionMismatch':
          'Файл сохранён в версии {snapshotVersion}, а приложение использует {currentVersion}. Сохраните демо-данные в портале заново.',
      'demoCredentialsHint': 'Демо-вход: {email} / {password}',
      'inspectorDefaultName': 'Инспектор мэрии',
      'statusTriage': 'Принято',
      'statusReviewRequired': 'Нужна проверка',
      'statusDispatchTask': 'Назначен выезд',
      'statusFieldInProgress': 'Инспектор на месте',
      'statusInvalid': 'Не подтвердилось',
      'statusMerged': 'Объединено с другим сообщением',
      'statusValidatedWarning': 'Вынесено предупреждение',
      'statusValidatedFine': 'Выписан штраф',
      'statusValidatedNoAction': 'Закрыто без мер',
      'trustValueStandard': 'Обычная',
      'trustValueLowLocation': 'Место не подтверждено',
      'appVersionLine':
          'Версия {version} (сборка {build}) · демо-данные {seed}',
      'demoRibbon': 'Демо',
    },
    'ar': {
      'brandTagline': 'صوتك. مدينتك.',
      'inspectorAppBadge': 'مفتش',
      'signIn': 'دخول المفتشين',
      'emailLabel': 'البريد الإلكتروني للعمل',
      'passwordLabel': 'كلمة المرور',
      'signInAction': 'تسجيل الدخول',
      'signOutAction': 'تسجيل الخروج',
      'languageLabel': 'اللغة',
      'invalidCredentials': 'البريد الإلكتروني أو كلمة المرور غير صحيحة.',
      'unknownError': 'تعذر تسجيل الدخول الآن.',
      'inspectorHomeTitle': 'مساحة عمل المفتش',
      'inspectorHomeSubtitle':
          'مراجعة بلاغات المخالفات وتسجيل نتائج الزيارات الميدانية.',
      'badgeIdLabel': 'رقم الشارة',
      'openTriageQueueAction': 'فتح البلاغات الجديدة',
      'openDispatchQueueAction': 'فتح الزيارات الميدانية',
      'dispatchQueueTitle': 'الزيارات الميدانية',
      'dispatchTaskDetail': 'تفاصيل الزيارة الميدانية',
      'dispatchTaskNotFound': 'لم يتم العثور على الزيارة الميدانية.',
      'emptyDispatchQueue': 'لا توجد زيارات ميدانية مطابقة للتصفية.',
      'filterDispatchAssigned': 'معيّنة',
      'filterDispatchInField': 'في الموقع',
      'filterDispatchCompleted': 'مكتملة',
      'startFieldVisitAction': 'بدء الزيارة الميدانية',
      'dispatchActionsTitle': 'إجراءات الزيارة الميدانية',
      'oversightNoteLabel': 'ملاحظة المشرف',
      'triageQueueTitle': 'بلاغات جديدة',
      'triageReportDetail': 'تفاصيل البلاغ',
      'triageReportNotFound': 'لم يتم العثور على البلاغ.',
      'emptyTriageQueue': 'لا توجد بلاغات مطابقة للتصفية.',
      'loadErrorMessage': 'تعذر تحميل البلاغات.',
      'retryAction': 'إعادة المحاولة',
      'filterAll': 'الكل',
      'filterTriage': 'جديدة',
      'filterReviewRequired': 'يتطلب مراجعة',
      'filterTrustAll': 'كل مستويات الموثوقية',
      'filterTrustStandard': 'موثوقية عادية',
      'filterTrustLowGeo': 'الموقع غير مؤكد',
      'trustLevelLabel': 'موثوقية البلاغ',
      'locationLabel': 'الموقع',
      'coordinatesLabel': 'الإحداثيات',
      'submittedAtLabel': 'تاريخ الإرسال',
      'geoMismatchNotice':
          'موقع التصوير لا يطابق العنوان. تحقّق من العنوان يدويًا.',
      'evidenceSectionTitle': 'الأدلة',
      'videoLabel': 'فيديو',
      'queueCountLabel': 'البلاغات في الطابور: {count}',
      'inspectorActionsTitle': 'إجراءات المفتش',
      'markInvalidAction': 'وضع علامة: لم يتم التأكيد',
      'mergeCaseAction': 'دمج مع بلاغ آخر',
      'dispatchTaskAction': 'تحديد زيارة ميدانية',
      'validatedOutcomeTitle': 'نتيجة الزيارة',
      'validateWarningAction': 'توجيه إنذار',
      'validateFineAction': 'فرض غرامة',
      'validateNoActionAction': 'إغلاق دون إجراء',
      'sensitiveActionTitle': 'تأكيد الإجراء',
      'sensitiveActionMessage': 'أدخل رمز التحقق لتأكيد هذا الإجراء.',
      'confirmSensitiveAction': 'تأكيد الإجراء',
      'cancelAction': 'إلغاء',
      'otpCodeLabel': 'رمز التحقق',
      'otpInvalid': 'رمز التحقق غير صالح.',
      'mockOtpHint': 'تجريبي: رمز التحقق {code}',
      'actionAppliedNotice': 'تم حفظ الإجراء.',
      'actionFailedMessage': 'تعذر تنفيذ هذا الإجراء.',
      'reportClosedNotice': 'هذا البلاغ مغلق ولا تتوفر إجراءات إضافية.',
      'actionNoteLabel': 'ملاحظة الإجراء',
      'mergeCaseDialogTitle': 'دمج مع بلاغ آخر',
      'mergeCaseIdLabel': 'رقم البلاغ',
      'mergeCaseNote': 'دُمج مع البلاغ {caseId}',
      'helpTitle': 'المساعدة والأسئلة',
      'openHelpAction': 'مساعدة',
      'kpiSectionTitle': 'نظرة على الطوابير',
      'kpiTriageOpen': 'جديدة',
      'kpiLowTrust': 'الموقع غير مؤكد',
      'kpiDispatchActive': 'زيارات ميدانية نشطة',
      'kpiDispatchDone': 'زيارات مكتملة',
      'faqQuestionOtp': 'ما رمز التحقق الذي أُدخله؟',
      'faqAnswerOtp': 'في النسخة التجريبية الرمز دائمًا 123456.',
      'faqQuestionTriage': 'ما هي «البلاغات الجديدة»؟',
      'faqAnswerTriage':
          'بلاغات السكان عن المخالفات التي لم يراجعها أحد بعد. راجع الصور والموقع وموثوقية البلاغ، ثم حدّد زيارة ميدانية أو ادمجه مع بلاغ آخر أو أغلقه.',
      'faqQuestionDispatch': 'ما هي «الزيارات الميدانية»؟',
      'faqAnswerDispatch':
          'الزيارات الميدانية المسندة إليك. في الموقع اضغط «بدء الزيارة الميدانية»، وبعد الفحص سجّل النتيجة: إنذار أو غرامة أو إغلاق دون إجراء.',
      'faqQuestionSync': 'كيف أرى البيانات نفسها الموجودة في البوابة؟',
      'faqAnswerSync':
          'في بوابة الموظفين احفظ البيانات التجريبية في ملف (الإعدادات ← البيانات التجريبية). ثم هنا: المساعدة ← الوضع التجريبي ← «تحميل البيانات التجريبية من ملف».',
      'faqQuestionIds': 'لماذا تتطابق أرقام البلاغات مع تطبيق السكان؟',
      'faqAnswerIds':
          'في النسخة التجريبية يرى السكان وموظفو البلدية والمفتشون البلاغات نفسها، لذلك يمكن متابعة البلاغ من البداية إلى النهاية.',
      'demoModeTitle': 'الوضع التجريبي',
      'demoModeIntro':
          'هذه نسخة تجريبية: البيانات وهمية ولا تُرسَل الإجراءات إلى أي جهة.',
      'demoLoadFromFileAction': 'تحميل البيانات التجريبية من ملف',
      'demoLoadFromFileHelp':
          'اختر الملف المحفوظ في بوابة الموظفين (الإعدادات ← البيانات التجريبية) لرؤية البلاغات نفسها كما في البوابة.',
      'demoLoadSuccess': 'تم تحميل البيانات التجريبية.',
      'demoLoadFailed':
          'تعذر تحميل الملف. تأكّد من أنه ملف بيانات تجريبية من بوابة الموظفين.',
      'demoVersionMismatch':
          'حُفظ الملف في الإصدار {snapshotVersion}، بينما يستخدم التطبيق الإصدار {currentVersion}. احفظ البيانات التجريبية في البوابة مرة أخرى.',
      'demoCredentialsHint': 'دخول تجريبي: {email} / {password}',
      'inspectorDefaultName': 'مفتش البلدية',
      'statusTriage': 'تم الاستلام',
      'statusReviewRequired': 'يتطلب مراجعة',
      'statusDispatchTask': 'تم تحديد زيارة ميدانية',
      'statusFieldInProgress': 'المفتش في الموقع',
      'statusInvalid': 'لم يتم التأكيد',
      'statusMerged': 'دُمج مع بلاغ آخر',
      'statusValidatedWarning': 'تم توجيه إنذار',
      'statusValidatedFine': 'تم فرض غرامة',
      'statusValidatedNoAction': 'أُغلق دون إجراء',
      'trustValueStandard': 'عادية',
      'trustValueLowLocation': 'الموقع غير مؤكد',
      'appVersionLine':
          'الإصدار {version} (البناء {build}) · البيانات التجريبية {seed}',
      'demoRibbon': 'تجريبي',
    },
  };

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const delegate = _AppLocalizationsDelegate();

  String _text(String key) {
    final languageCode = locale.languageCode;
    final values = _strings[languageCode] ?? _strings['en']!;
    return isolateBrand(
      values[key] ?? _strings['en']![key] ?? key,
      languageCode,
    );
  }

  String get brandTagline => _text('brandTagline');
  String get inspectorAppBadge => _text('inspectorAppBadge');
  String get signIn => _text('signIn');
  String get emailLabel => _text('emailLabel');
  String get passwordLabel => _text('passwordLabel');
  String get signInAction => _text('signInAction');
  String get signOutAction => _text('signOutAction');
  String get languageLabel => _text('languageLabel');
  String get invalidCredentials => _text('invalidCredentials');
  String get unknownError => _text('unknownError');
  String get inspectorHomeTitle => _text('inspectorHomeTitle');
  String get inspectorHomeSubtitle => _text('inspectorHomeSubtitle');
  String get badgeIdLabel => _text('badgeIdLabel');
  String get openTriageQueueAction => _text('openTriageQueueAction');
  String get openDispatchQueueAction => _text('openDispatchQueueAction');
  String get dispatchQueueTitle => _text('dispatchQueueTitle');
  String get dispatchTaskDetail => _text('dispatchTaskDetail');
  String get dispatchTaskNotFound => _text('dispatchTaskNotFound');
  String get emptyDispatchQueue => _text('emptyDispatchQueue');
  String get filterDispatchAssigned => _text('filterDispatchAssigned');
  String get filterDispatchInField => _text('filterDispatchInField');
  String get filterDispatchCompleted => _text('filterDispatchCompleted');
  String get startFieldVisitAction => _text('startFieldVisitAction');
  String get dispatchActionsTitle => _text('dispatchActionsTitle');
  String get oversightNoteLabel => _text('oversightNoteLabel');
  String get triageQueueTitle => _text('triageQueueTitle');
  String get triageReportDetail => _text('triageReportDetail');
  String get triageReportNotFound => _text('triageReportNotFound');
  String get emptyTriageQueue => _text('emptyTriageQueue');
  String get loadErrorMessage => _text('loadErrorMessage');
  String get retryAction => _text('retryAction');
  String get filterAll => _text('filterAll');
  String get filterTriage => _text('filterTriage');
  String get filterReviewRequired => _text('filterReviewRequired');
  String get filterTrustAll => _text('filterTrustAll');
  String get filterTrustStandard => _text('filterTrustStandard');
  String get filterTrustLowGeo => _text('filterTrustLowGeo');
  String get trustLevelLabel => _text('trustLevelLabel');
  String get locationLabel => _text('locationLabel');
  String get coordinatesLabel => _text('coordinatesLabel');
  String get submittedAtLabel => _text('submittedAtLabel');
  String get geoMismatchNotice => _text('geoMismatchNotice');
  String get evidenceSectionTitle => _text('evidenceSectionTitle');
  String get videoLabel => _text('videoLabel');

  String queueCountLabel(int count) =>
      _text('queueCountLabel').replaceAll('{count}', '$count');

  String get demoModeTitle => _text('demoModeTitle');
  String get demoModeIntro => _text('demoModeIntro');
  String get demoLoadFromFileAction => _text('demoLoadFromFileAction');
  String get demoLoadFromFileHelp => _text('demoLoadFromFileHelp');
  String get demoLoadSuccess => _text('demoLoadSuccess');
  String get demoLoadFailed => _text('demoLoadFailed');
  String get inspectorDefaultName => _text('inspectorDefaultName');

  String demoVersionMismatch(String snapshotVersion, String currentVersion) =>
      _text('demoVersionMismatch')
          .replaceAll('{snapshotVersion}', ltrIsolate(snapshotVersion))
          .replaceAll('{currentVersion}', ltrIsolate(currentVersion));

  String demoCredentialsHint(String email, String password) =>
      _text('demoCredentialsHint')
          .replaceAll('{email}', ltrIsolate(email))
          .replaceAll('{password}', ltrIsolate(password));

  /// "Version 0.2.0 (build 4) · demo data 1.7.0"; numbers stay LTR in he/ar.
  String appVersionLine({
    required String version,
    required String build,
    required String seed,
  }) =>
      _text('appVersionLine')
          .replaceAll('{version}', ltrIsolate(version))
          .replaceAll('{build}', ltrIsolate(build))
          .replaceAll('{seed}', ltrIsolate(seed));

  /// Corner ribbon on demo builds.
  String get demoRibbon => _text('demoRibbon');

  /// Shown instead of a status code that has no translation (never the raw code).
  static const unknownStatusLabel = '—';

  /// Report status code → plain label (stage 2.9a). Unknown codes → [unknownStatusLabel].
  String localizedStatus(String raw) {
    switch (raw.toLowerCase().trim()) {
      case 'triage':
        return _text('statusTriage');
      case 'review_required':
        return _text('statusReviewRequired');
      case 'dispatch_task':
        return _text('statusDispatchTask');
      case 'field_in_progress':
        return _text('statusFieldInProgress');
      case 'invalid':
        return _text('statusInvalid');
      case 'merged_with_existing_case':
      case 'merged':
        return _text('statusMerged');
      case 'validated_warning':
        return _text('statusValidatedWarning');
      case 'validated_fine':
        return _text('statusValidatedFine');
      case 'validated_no_action':
        return _text('statusValidatedNoAction');
      default:
        debugPrint('AppLocalizations: no label for status "$raw"');
        return unknownStatusLabel;
    }
  }

  /// Location trust code → plain label (stage 2.9b).
  String trustValue(String raw) {
    switch (raw.toLowerCase().trim()) {
      case 'standard':
        return _text('trustValueStandard');
      case 'low_geo_confidence':
        return _text('trustValueLowLocation');
      default:
        debugPrint('AppLocalizations: no label for trust value "$raw"');
        return unknownStatusLabel;
    }
  }

  String mockOtpHint(String code) =>
      _text('mockOtpHint').replaceAll('{code}', code);

  String mergeCaseNote(String caseId) =>
      _text('mergeCaseNote').replaceAll('{caseId}', ltrIsolate(caseId));

  String get inspectorActionsTitle => _text('inspectorActionsTitle');
  String get markInvalidAction => _text('markInvalidAction');
  String get mergeCaseAction => _text('mergeCaseAction');
  String get dispatchTaskAction => _text('dispatchTaskAction');
  String get validatedOutcomeTitle => _text('validatedOutcomeTitle');
  String get validateWarningAction => _text('validateWarningAction');
  String get validateFineAction => _text('validateFineAction');
  String get validateNoActionAction => _text('validateNoActionAction');
  String get sensitiveActionTitle => _text('sensitiveActionTitle');
  String get sensitiveActionMessage => _text('sensitiveActionMessage');
  String get confirmSensitiveAction => _text('confirmSensitiveAction');
  String get cancelAction => _text('cancelAction');
  String get otpCodeLabel => _text('otpCodeLabel');
  String get otpInvalid => _text('otpInvalid');
  String get actionAppliedNotice => _text('actionAppliedNotice');
  String get actionFailedMessage => _text('actionFailedMessage');
  String get reportClosedNotice => _text('reportClosedNotice');
  String get actionNoteLabel => _text('actionNoteLabel');
  String get mergeCaseDialogTitle => _text('mergeCaseDialogTitle');
  String get mergeCaseIdLabel => _text('mergeCaseIdLabel');
  String get helpTitle => _text('helpTitle');
  String get openHelpAction => _text('openHelpAction');
  String get kpiSectionTitle => _text('kpiSectionTitle');
  String get kpiTriageOpen => _text('kpiTriageOpen');
  String get kpiLowTrust => _text('kpiLowTrust');
  String get kpiDispatchActive => _text('kpiDispatchActive');
  String get kpiDispatchDone => _text('kpiDispatchDone');
  String get faqQuestionOtp => _text('faqQuestionOtp');
  String get faqAnswerOtp => _text('faqAnswerOtp');
  String get faqQuestionTriage => _text('faqQuestionTriage');
  String get faqAnswerTriage => _text('faqAnswerTriage');
  String get faqQuestionDispatch => _text('faqQuestionDispatch');
  String get faqAnswerDispatch => _text('faqAnswerDispatch');
  String get faqQuestionSync => _text('faqQuestionSync');
  String get faqAnswerSync => _text('faqAnswerSync');
  String get faqQuestionIds => _text('faqQuestionIds');
  String get faqAnswerIds => _text('faqAnswerIds');
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return AppLocalizations.supportedLocales
        .map((item) => item.languageCode)
        .contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) {
    return false;
  }
}

import 'package:material_ui/material_ui.dart';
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
      'a11yStmtTitle': 'Accessibility statement',
      'a11yStmtPending': 'to be confirmed',
      'a11yStmtNotice':
          'To be confirmed: the accessibility coordinator’s details and ways to get in touch. They must be filled in before the real launch.',
      'a11yStmtSecDone': 'What is done',
      'a11yStmtSecChecked': 'How it was checked',
      'a11yStmtSecLimits': 'Known limitations',
      'a11yStmtSecReport': 'How to report a problem or ask for help',
      'a11yStmtReport':
          'If something in the app is not accessible, you can write or call us, ask us to fix the inaccessible part, or ask for the information in another way. The contact details will be given before the real launch.',
      'a11yStmtFieldEmail': 'Email',
      'a11yStmtFieldPhone': 'Phone',
      'a11yStmtFieldName': 'Name',
      'a11yStmtSecCoord': 'Accessibility coordinator',
      'a11yStmtSecDate': 'Date of this statement',
      'a11yStmtDate': '14.12.2026',
      'a11yStmtSiteLead':
          'The accessibility statement of the G.E.S.H.E.R. website opens in the browser.',
      'a11yStmtSiteAction': 'Open the statement on the website',
      'a11yStmtLim1': 'This is a demo version with made-up data.',
      'a11yStmtLim3':
          'The app exists only for Android; there is no iOS version yet.',
      'a11yStmtIntro':
          'This is a demo version of the G.E.S.H.E.R. inspector app with made-up data. We want everyone to be able to use the app and follow the Israeli standard IS 5568, level AA (based on WCAG 2.0), which applies to apps as far as it is applicable. This statement describes what is already done, how it was checked and what is still missing.',
      'a11yStmtChecked':
          'Automated tests (text contrast, size and labels of tappable elements on the main screens, four languages) and a manual check on an Android emulator.',
      'a11yStmtLim2': 'The app has not yet been checked with a screen reader.',
      'a11yStmtLim4': 'A large system font has not been checked separately.',
      'a11yStmtLim5':
          'The residents’ website and the staff web portal are not covered by this statement; the website has its own.',
      'a11yStmtDone1':
          'Text contrast on the main screens (sign-in, home, new reports, report card, field visit card, help) is checked by automated tests in four languages.',
      'a11yStmtDone2':
          'Tappable elements on these screens are at least 48 × 48 dp and have a text label (checked by automated tests).',
      'a11yStmtDone3':
          'The interface is in four languages (Russian, English, Hebrew, Arabic); the language is chosen in the language menu and the choice is remembered. Hebrew and Arabic read right to left and the arrows are mirrored.',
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
      'inspectorHomeTitle': 'Home',
      'inspectorHomeSubtitle':
          'Review violation reports and record the outcome of field visits.',
      'badgeIdLabel': 'Badge number',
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
      'kpiTriageOpen': 'New reports',
      'myDispatchTitle': 'My field visits',
      'newReportsWaitingOne': '{count} waiting for review',
      'newReportsWaitingMany': '{count} waiting for review',
      'myDispatchSummaryOne': '{assigned} assigned, {onSite} on site',
      'myDispatchSummaryMany': '{assigned} assigned, {onSite} on site',
      'dispatchCountLabel': 'Field visits: {count}',
      'addressLabel': 'Address',
      'routeAction': 'Directions',
      'routeToAddress': 'Directions to {address}',
      'routeFailed':
          'Could not open the route. Install a maps app and try again.',
      'photoHeading': 'Photo',
      'photoAlt': 'Photo for the report "{title}"',
      'photoOpenHint': 'Open full screen',
      'photoClose': 'Close',
      'mergeCaseIdHint': 'For example, 104',
      'mergeCaseIdRequired': 'Enter the report number.',
      'kpiLowTrust': 'Location not confirmed',
      'kpiDispatchAssigned': 'Visit scheduled',
      'kpiDispatchDone': 'Visits completed',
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
          'In the staff portal, save the demo data to a file (Settings › Demo data). Then here: Help › Demo mode › “Load demo data from a file”.',
      'faqQuestionIds': 'Why do report numbers match the resident app?',
      'faqAnswerIds':
          'In the demo version residents, city staff and inspectors see the same reports, so you can follow a report all the way through.',
      'demoModeTitle': 'Demo mode',
      'demoModeIntro':
          'This is a demo version: the data is fictional and actions are not sent anywhere.',
      'demoLoadFromFileAction': 'Load demo data from a file',
      'demoLoadFromFileHelp':
          'Pick the file saved in the staff portal (Settings › Demo data) to see the same reports as in the portal.',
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
      'a11yStmtTitle': 'הצהרת נגישות',
      'a11yStmtPending': 'להשלמה',
      'a11yStmtNotice':
          'להשלמה: פרטי רכז הנגישות ודרכי הקשר. יש להשלים אותם לפני ההשקה האמיתית.',
      'a11yStmtSecDone': 'מה נעשה',
      'a11yStmtSecChecked': 'איך בדקנו',
      'a11yStmtSecLimits': 'מגבלות ידועות',
      'a11yStmtSecReport': 'דיווח על בעיית נגישות וקבלת עזרה',
      'a11yStmtReport':
          'אם משהו באפליקציה אינו נגיש, אפשר לפנות אלינו בכתב או בטלפון, לבקש לתקן את הרכיב הלא נגיש או לבקש את המידע בדרך אחרת. דרכי הקשר ייקבעו לפני ההשקה האמיתית.',
      'a11yStmtFieldEmail': 'דוא״ל',
      'a11yStmtFieldPhone': 'טלפון',
      'a11yStmtFieldName': 'שם',
      'a11yStmtSecCoord': 'רכז נגישות',
      'a11yStmtSecDate': 'תאריך עדכון ההצהרה',
      'a11yStmtDate': '14.12.2026',
      'a11yStmtSiteLead': 'הצהרת הנגישות של אתר G.E.S.H.E.R. נפתחת בדפדפן.',
      'a11yStmtSiteAction': 'פתיחת ההצהרה באתר',
      'a11yStmtLim1': 'זוהי גרסת הדגמה עם נתונים בדויים.',
      'a11yStmtLim3': 'האפליקציה קיימת רק ל-Android; גרסה ל-iOS עדיין אין.',
      'a11yStmtIntro':
          'זוהי גרסת הדגמה של אפליקציית הפקחים של G.E.S.H.E.R. עם נתונים בדויים. אנו שואפים שכולם יוכלו להשתמש באפליקציה, ופועלים לפי התקן הישראלי ת״י 5568, רמה AA (המבוסס על WCAG 2.0), החל על אפליקציות ככל שהוא ישים. כאן מתואר מה כבר נעשה, איך זה נבדק ומה עדיין חסר.',
      'a11yStmtChecked':
          'בדיקות אוטומטיות (ניגודיות טקסט, גודל ותוויות של רכיבים לחיצים במסכים הראשיים, ארבע שפות) ובדיקה ידנית באמולטור של Android.',
      'a11yStmtLim2': 'האפליקציה עדיין לא נבדקה עם קורא מסך.',
      'a11yStmtLim4': 'גופן מערכת גדול לא נבדק בנפרד.',
      'a11yStmtLim5':
          'אתר התושבים ופורטל העובדים אינם כלולים בהצהרה זו; לאתר יש הצהרה משלו.',
      'a11yStmtDone1':
          'ניגודיות הטקסט במסכים הראשיים (כניסה, מסך הבית, דיווחים חדשים, כרטיס דיווח, כרטיס ביקור שטח, עזרה) נבדקת בבדיקות אוטומטיות בארבע שפות.',
      'a11yStmtDone2':
          'רכיבים שאפשר ללחוץ עליהם במסכים אלה אינם קטנים מ-48 × 48 פיקסלים לוגיים ויש להם תווית טקסט (נבדק בבדיקות אוטומטיות).',
      'a11yStmtDone3':
          'הממשק בארבע שפות (רוסית, אנגלית, עברית וערבית); השפה נבחרת בתפריט השפה והבחירה נשמרת. עברית וערבית נקראות מימין לשמאל והחצים מתהפכים.',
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
      'inspectorHomeTitle': 'בית',
      'inspectorHomeSubtitle':
          'בדיקת דיווחים על הפרות ותיעוד תוצאות הביקורים בשטח.',
      'badgeIdLabel': 'מספר תג',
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
      'kpiTriageOpen': 'דיווחים חדשים',
      'myDispatchTitle': 'הביקורים שלי בשטח',
      'newReportsWaitingOne': '{count} ממתין לבדיקה',
      'newReportsWaitingMany': '{count} ממתינים לבדיקה',
      'myDispatchSummaryOne': '{assigned} הוקצה, {onSite} בשטח',
      'myDispatchSummaryMany': '{assigned} הוקצו, {onSite} בשטח',
      'dispatchCountLabel': 'ביקורים בשטח: {count}',
      'addressLabel': 'כתובת',
      'routeAction': 'ניווט',
      'routeToAddress': 'ניווט אל {address}',
      'routeFailed': 'לא ניתן לפתוח את המסלול. התקינו אפליקציית מפות ונסו שוב.',
      'photoHeading': 'תמונה',
      'photoAlt': 'תמונה לדיווח "{title}"',
      'photoOpenHint': 'פתיחה במסך מלא',
      'photoClose': 'סגירה',
      'mergeCaseIdHint': 'לדוגמה, 104',
      'mergeCaseIdRequired': 'הזינו את מספר הדיווח.',
      'kpiLowTrust': 'המיקום לא אומת',
      'kpiDispatchAssigned': 'ביקור בשטח נקבע',
      'kpiDispatchDone': 'ביקורים שהושלמו',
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
          'בפורטל העובדים שמרו את נתוני ההדגמה לקובץ (הגדרות ‹ נתוני הדגמה). ואז כאן: עזרה ‹ מצב הדגמה ‹ „טעינת נתוני הדגמה מקובץ“.',
      'faqQuestionIds': 'למה מספרי הדיווחים זהים לאפליקציית התושבים?',
      'faqAnswerIds':
          'בגרסת ההדגמה תושבים, עובדי העירייה ופקחים רואים את אותם דיווחים, כך שאפשר לעקוב אחרי דיווח לאורך כל הדרך.',
      'demoModeTitle': 'מצב הדגמה',
      'demoModeIntro':
          'זו גרסת הדגמה: הנתונים בדויים והפעולות לא נשלחות לשום מקום.',
      'demoLoadFromFileAction': 'טעינת נתוני הדגמה מקובץ',
      'demoLoadFromFileHelp':
          'בחרו את הקובץ שנשמר בפורטל העובדים (הגדרות ‹ נתוני הדגמה) כדי לראות את אותם דיווחים כמו בפורטל.',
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
      'a11yStmtTitle': 'Заявление о доступности',
      'a11yStmtPending': 'уточняется',
      'a11yStmtNotice':
          'Уточняется: контакты координатора доступности и способы связи. Их нужно заполнить до настоящего запуска.',
      'a11yStmtSecDone': 'Что сделано',
      'a11yStmtSecChecked': 'Как проверяли',
      'a11yStmtSecLimits': 'Известные ограничения',
      'a11yStmtSecReport': 'Как сообщить о проблеме или попросить помощь',
      'a11yStmtReport':
          'Если что-то в приложении недоступно, вы можете написать или позвонить нам, попросить исправить недоступное или получить информацию другим способом. Способы связи будут указаны до настоящего запуска.',
      'a11yStmtFieldEmail': 'Эл. почта',
      'a11yStmtFieldPhone': 'Телефон',
      'a11yStmtFieldName': 'Имя',
      'a11yStmtSecCoord': 'Координатор доступности',
      'a11yStmtSecDate': 'Дата обновления заявления',
      'a11yStmtDate': '14.12.2026',
      'a11yStmtSiteLead':
          'Заявление о доступности сайта G.E.S.H.E.R. открывается в браузере.',
      'a11yStmtSiteAction': 'Открыть заявление на сайте',
      'a11yStmtLim1': 'Это демонстрационная версия с вымышленными данными.',
      'a11yStmtLim3':
          'Приложение есть только для Android; версии для iOS пока нет.',
      'a11yStmtIntro':
          'Это демонстрационная версия приложения инспектора G.E.S.H.E.R. с вымышленными данными. Мы стремимся, чтобы приложением могли пользоваться все, и ориентируемся на израильский стандарт № 5568, уровень AA (он основан на WCAG 2.0); к приложениям он применяется в той мере, в какой это возможно. Здесь описано, что уже сделано, как это проверяли и чего ещё нет.',
      'a11yStmtChecked':
          'Автоматические тесты (контраст текста, размер и подписи нажимаемых элементов на основных экранах, четыре языка) и ручная проверка на эмуляторе Android.',
      'a11yStmtLim2': 'Экранным чтецом приложение ещё не проверяли.',
      'a11yStmtLim4': 'Крупный системный шрифт отдельно не проверяли.',
      'a11yStmtLim5':
          'Сайт для жителей и веб-портал сотрудников в это заявление не входят; у сайта есть своё заявление.',
      'a11yStmtDone1':
          'Контраст текста на основных экранах (вход, главная, новые сообщения, карточка сообщения, карточка выезда, справка) проверяется автотестами на четырёх языках.',
      'a11yStmtDone2':
          'Нажимаемые элементы на этих экранах не меньше 48 × 48 условных пикселей и имеют текстовую подпись (проверяется автотестами).',
      'a11yStmtDone3':
          'Интерфейс на четырёх языках (русский, английский, иврит, арабский); язык выбирается в меню языка, выбор запоминается. Иврит и арабский читаются справа налево, стрелки в них зеркальны.',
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
      'inspectorHomeTitle': 'Главная',
      'inspectorHomeSubtitle':
          'Проверяйте сообщения о нарушениях и фиксируйте результат выезда.',
      'badgeIdLabel': 'Номер жетона',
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
      'kpiTriageOpen': 'Новые сообщения',
      'myDispatchTitle': 'Мои выезды',
      'newReportsWaitingOne': '{count} ждёт проверки',
      'newReportsWaitingMany': '{count} ждут проверки',
      'myDispatchSummaryOne': '{assigned} назначен, {onSite} на месте',
      'myDispatchSummaryMany': '{assigned} назначено, {onSite} на месте',
      'dispatchCountLabel': 'Выездов: {count}',
      'addressLabel': 'Адрес',
      'routeAction': 'Маршрут',
      'routeToAddress': 'Маршрут: {address}',
      'routeFailed':
          'Не удалось открыть маршрут. Установите приложение с картами и попробуйте ещё раз.',
      'photoHeading': 'Фото',
      'photoAlt': 'Фото к сообщению «{title}»',
      'photoOpenHint': 'Открыть на весь экран',
      'photoClose': 'Закрыть',
      'mergeCaseIdHint': 'Например, 104',
      'mergeCaseIdRequired': 'Введите номер сообщения.',
      'kpiLowTrust': 'Место не подтверждено',
      'kpiDispatchAssigned': 'Выезд назначен',
      'kpiDispatchDone': 'Выездов завершено',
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
          'В портале сотрудников сохраните демо-данные в файл (Настройки › Демо-данные). Затем здесь: Справка › Демо-режим › «Загрузить демо-данные из файла».',
      'faqQuestionIds':
          'Почему номера сообщений совпадают с приложением жителя?',
      'faqAnswerIds':
          'В демонстрационной версии жители, сотрудники мэрии и инспекторы видят одни и те же сообщения — так можно проследить путь сообщения от начала до конца.',
      'demoModeTitle': 'Демо-режим',
      'demoModeIntro':
          'Это демонстрационная версия: данные вымышлены, действия никуда не отправляются.',
      'demoLoadFromFileAction': 'Загрузить демо-данные из файла',
      'demoLoadFromFileHelp':
          'Выберите файл, сохранённый в портале сотрудников (Настройки › Демо-данные), чтобы видеть те же сообщения, что и в портале.',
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
      'a11yStmtTitle': 'بيان إمكانية الوصول',
      'a11yStmtPending': 'قيد التحديد',
      'a11yStmtNotice':
          'قيد التحديد: بيانات منسّق إمكانية الوصول ووسائل التواصل. يجب استكمالها قبل الإطلاق الفعلي.',
      'a11yStmtSecDone': 'ما أُنجز',
      'a11yStmtSecChecked': 'كيف جرى الفحص',
      'a11yStmtSecLimits': 'قيود معروفة',
      'a11yStmtSecReport': 'الإبلاغ عن مشكلة وطلب المساعدة',
      'a11yStmtReport':
          'إذا تعذّر استخدام جزء من التطبيق، يمكنك مراسلتنا أو الاتصال بنا، أو طلب إصلاح الجزء غير المتاح، أو طلب المعلومة بطريقة أخرى. ستُحدَّد وسائل التواصل قبل الإطلاق الفعلي.',
      'a11yStmtFieldEmail': 'البريد الإلكتروني',
      'a11yStmtFieldPhone': 'الهاتف',
      'a11yStmtFieldName': 'الاسم',
      'a11yStmtSecCoord': 'منسّق إمكانية الوصول',
      'a11yStmtSecDate': 'تاريخ تحديث البيان',
      'a11yStmtDate': '14.12.2026',
      'a11yStmtSiteLead':
          'يُفتح بيان إمكانية الوصول لموقع G.E.S.H.E.R. في المتصفح.',
      'a11yStmtSiteAction': 'فتح البيان في الموقع',
      'a11yStmtLim1': 'هذه نسخة تجريبية ببيانات وهمية.',
      'a11yStmtLim3':
          'التطبيق متوفر لنظام Android فقط؛ ولا توجد نسخة لنظام iOS بعد.',
      'a11yStmtIntro':
          'هذه نسخة تجريبية من تطبيق المفتشين G.E.S.H.E.R. ببيانات وهمية. نسعى لأن يتمكن الجميع من استخدام التطبيق، ونعتمد المعيار الإسرائيلي رقم 5568 بمستوى AA (المبني على WCAG 2.0)، وهو يُطبَّق على التطبيقات بقدر ما ينطبق. يوضح هذا البيان ما أُنجز وكيف جرى الفحص وما ينقص بعد.',
      'a11yStmtChecked':
          'اختبارات آلية (تباين النص وحجم وتسميات العناصر القابلة للّمس في الشاشات الرئيسية، بأربع لغات) وفحص يدوي على محاكي Android.',
      'a11yStmtLim2': 'لم يُفحص التطبيق بعد بقارئ شاشة.',
      'a11yStmtLim4': 'لم يُفحص الخط الكبير للنظام بشكل منفصل.',
      'a11yStmtLim5':
          'موقع السكان وبوابة الموظفين غير مشمولين بهذا البيان؛ وللموقع بيانه الخاص.',
      'a11yStmtDone1':
          'تباين النص في الشاشات الرئيسية (الدخول، الرئيسية، البلاغات الجديدة، بطاقة البلاغ، بطاقة الزيارة الميدانية، المساعدة) يُفحص بالاختبارات الآلية بأربع لغات.',
      'a11yStmtDone2':
          'العناصر القابلة للّمس في هذه الشاشات لا تقل عن 48 × 48 بكسلًا منطقيًا ولها تسمية نصية (يُفحص بالاختبارات الآلية).',
      'a11yStmtDone3':
          'الواجهة بأربع لغات (الروسية والإنجليزية والعبرية والعربية)؛ وتُختار اللغة من قائمة اللغة ويُحفظ الاختيار. العبرية والعربية تُقرآن من اليمين إلى اليسار والأسهم معكوسة.',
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
      'inspectorHomeTitle': 'الرئيسية',
      'inspectorHomeSubtitle':
          'مراجعة بلاغات المخالفات وتسجيل نتائج الزيارات الميدانية.',
      'badgeIdLabel': 'رقم الشارة',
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
      'kpiTriageOpen': 'بلاغات جديدة',
      'myDispatchTitle': 'زياراتي الميدانية',
      'newReportsWaitingOne': '{count} بانتظار المراجعة',
      'newReportsWaitingMany': '{count} بانتظار المراجعة',
      'myDispatchSummaryOne': '{assigned} معيّنة، {onSite} في الموقع',
      'myDispatchSummaryMany': '{assigned} معيّنة، {onSite} في الموقع',
      'dispatchCountLabel': 'الزيارات الميدانية: {count}',
      'addressLabel': 'العنوان',
      'routeAction': 'المسار',
      'routeToAddress': 'المسار إلى {address}',
      'routeFailed': 'تعذّر فتح المسار. ثبّت تطبيق خرائط وحاول مرة أخرى.',
      'photoHeading': 'صورة',
      'photoAlt': 'صورة للبلاغ "{title}"',
      'photoOpenHint': 'فتح بملء الشاشة',
      'photoClose': 'إغلاق',
      'mergeCaseIdHint': 'مثلًا 104',
      'mergeCaseIdRequired': 'أدخل رقم البلاغ.',
      'kpiLowTrust': 'الموقع غير مؤكد',
      'kpiDispatchAssigned': 'تم تحديد زيارة',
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
          'في بوابة الموظفين احفظ البيانات التجريبية في ملف (الإعدادات ‹ البيانات التجريبية). ثم هنا: المساعدة ‹ الوضع التجريبي ‹ «تحميل البيانات التجريبية من ملف».',
      'faqQuestionIds': 'لماذا تتطابق أرقام البلاغات مع تطبيق السكان؟',
      'faqAnswerIds':
          'في النسخة التجريبية يرى السكان وموظفو البلدية والمفتشون البلاغات نفسها، لذلك يمكن متابعة البلاغ من البداية إلى النهاية.',
      'demoModeTitle': 'الوضع التجريبي',
      'demoModeIntro':
          'هذه نسخة تجريبية: البيانات وهمية ولا تُرسَل الإجراءات إلى أي جهة.',
      'demoLoadFromFileAction': 'تحميل البيانات التجريبية من ملف',
      'demoLoadFromFileHelp':
          'اختر الملف المحفوظ في بوابة الموظفين (الإعدادات ‹ البيانات التجريبية) لرؤية البلاغات نفسها كما في البوابة.',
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

  // Accessibility statement (stage 6.1).
  String get a11yStmtTitle => _text('a11yStmtTitle');
  String get a11yStmtPending => _text('a11yStmtPending');
  String get a11yStmtNotice => _text('a11yStmtNotice');
  String get a11yStmtSecDone => _text('a11yStmtSecDone');
  String get a11yStmtSecChecked => _text('a11yStmtSecChecked');
  String get a11yStmtSecLimits => _text('a11yStmtSecLimits');
  String get a11yStmtSecReport => _text('a11yStmtSecReport');
  String get a11yStmtReport => _text('a11yStmtReport');
  String get a11yStmtFieldEmail => _text('a11yStmtFieldEmail');
  String get a11yStmtFieldPhone => _text('a11yStmtFieldPhone');
  String get a11yStmtFieldName => _text('a11yStmtFieldName');
  String get a11yStmtSecCoord => _text('a11yStmtSecCoord');
  String get a11yStmtSecDate => _text('a11yStmtSecDate');
  String get a11yStmtDate => _text('a11yStmtDate');
  String get a11yStmtSiteLead => _text('a11yStmtSiteLead');
  String get a11yStmtSiteAction => _text('a11yStmtSiteAction');
  String get a11yStmtLim1 => _text('a11yStmtLim1');
  String get a11yStmtLim3 => _text('a11yStmtLim3');
  String get a11yStmtIntro => _text('a11yStmtIntro');
  String get a11yStmtChecked => _text('a11yStmtChecked');
  String get a11yStmtLim2 => _text('a11yStmtLim2');
  String get a11yStmtLim4 => _text('a11yStmtLim4');
  String get a11yStmtLim5 => _text('a11yStmtLim5');
  String get a11yStmtDone1 => _text('a11yStmtDone1');
  String get a11yStmtDone2 => _text('a11yStmtDone2');
  String get a11yStmtDone3 => _text('a11yStmtDone3');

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

  String get myDispatchTitle => _text('myDispatchTitle');
  String get addressLabel => _text('addressLabel');
  String get routeAction => _text('routeAction');
  String get routeFailed => _text('routeFailed');
  String get photoHeading => _text('photoHeading');
  String get photoOpenHint => _text('photoOpenHint');
  String get photoClose => _text('photoClose');
  String get mergeCaseIdHint => _text('mergeCaseIdHint');
  String get mergeCaseIdRequired => _text('mergeCaseIdRequired');

  String dispatchCountLabel(int count) =>
      _text('dispatchCountLabel').replaceAll('{count}', '$count');

  String routeToAddress(String address) =>
      _text('routeToAddress').replaceAll('{address}', address);

  String photoAlt(String title) =>
      _text('photoAlt').replaceAll('{title}', title);

  /// Singular form: Russian "1, 21, 31 … but not 11" ("ждёт"); Hebrew exactly 1;
  /// English and Arabic have one wording for every number.
  bool _isOne(int n) {
    switch (locale.languageCode) {
      case 'ru':
        return n % 10 == 1 && n % 100 != 11;
      case 'he':
        return n == 1;
      default:
        return false;
    }
  }

  /// "3 waiting for review" (home row "New reports").
  String newReportsWaiting(int count) => _text(
    _isOne(count) ? 'newReportsWaitingOne' : 'newReportsWaitingMany',
  ).replaceAll('{count}', '$count');

  /// "1 assigned, 0 on site" (home row "My field visits"): the verb agrees with the first number.
  String myDispatchSummary({required int assigned, required int onSite}) =>
      _text(
        _isOne(assigned) ? 'myDispatchSummaryOne' : 'myDispatchSummaryMany',
      ).replaceAll('{assigned}', '$assigned').replaceAll('{onSite}', '$onSite');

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
  }) => _text('appVersionLine')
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
  String get kpiTriageOpen => _text('kpiTriageOpen');
  String get kpiLowTrust => _text('kpiLowTrust');
  String get kpiDispatchAssigned => _text('kpiDispatchAssigned');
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

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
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

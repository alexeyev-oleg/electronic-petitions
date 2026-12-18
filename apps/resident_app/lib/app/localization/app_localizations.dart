import 'package:flutter/widgets.dart';
import '../../core/utils/bidi.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static const supportedLocales = <Locale>[
    Locale('en'),
    Locale('he'),
    Locale('ru'),
    Locale('ar'),
  ];

  static const delegate = _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    final localizations = Localizations.of<AppLocalizations>(
      context,
      AppLocalizations,
    );
    assert(localizations != null, 'AppLocalizations not found in context.');
    return localizations!;
  }

  /// Raw string table (language → key → value) for tests, e.g. the
  /// tester's jargon scanner. Not for production code.
  @visibleForTesting
  static Map<String, Map<String, String>> get debugTable => _localizedValues;

  static const _localizedValues = <String, Map<String, String>>{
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
          'This is a demo version of the G.E.S.H.E.R. resident app with made-up data. We want everyone to be able to use the app and follow the Israeli standard IS 5568, level AA (based on WCAG 2.0), which applies to apps as far as it is applicable. This statement describes what is already done, how it was checked and what is still missing.',
      'a11yStmtChecked':
          'Automated tests (text contrast, size and labels of tappable elements on the main screens, four languages) and a manual check on an Android emulator.',
      'a11yStmtLim2': 'The app has not yet been checked with a screen reader.',
      'a11yStmtLim4': 'A large system font has not been checked separately.',
      'a11yStmtLim5':
          'The website and the staff web portal are not covered by this statement; the website has its own.',
      'a11yStmtDone1':
          'Text contrast on the main screens (sign-in, home, initiative list and card, help) is checked by automated tests in four languages.',
      'a11yStmtDone2':
          'Tappable elements on these screens are at least 48 × 48 dp and have a text label (checked by automated tests).',
      'a11yStmtDone3':
          'The interface is in four languages (Russian, English, Hebrew, Arabic); the language is chosen in Settings. Hebrew and Arabic read right to left and the arrows are mirrored.',
      'a11yStmtDone4':
          'Screen titles wrap onto a second line and are never cut off; the bottom menu labels fit at a width of 360 dp (checked by automated tests).',
      'brandTagline': 'Your voice. Your city.',
      'signIn': 'Sign in',
      'signUp': 'Create account',
      'email': 'Email',
      'password': 'Password',
      'forgotPassword': 'Forgot password',
      'forgotPasswordHelp':
          'Enter your email and we\'ll send you a link to reset your password.',
      'sendResetLink': 'Send reset link',
      'resetLinkSentNotice':
          'In the demo version no email is sent. In the full version the link will arrive in your inbox.',
      'logout': 'Log out',
      'homeTitle': 'Home',
      'petitions': 'Initiatives',
      'myPetitions': 'My initiatives',
      'createPetition': 'Create initiative',
      'tabCreate': 'Create',
      'tabMyRequests': 'My requests',
      'tabProfile': 'Profile',
      'settingsTitle': 'Settings',
      'profileBadgeVerified': 'Verified resident',
      'profileBadgeIncomplete': 'Verification incomplete',
      'profileStatSupported': 'Supported',
      'profileStatCreated': 'Created',
      'profileStatRequests': 'Requests',
      'profileNeedPhone': 'Verify your phone number to support initiatives.',
      'profileNeedKyc': 'Complete the identity check to support initiatives.',
      'profileNoNotifications': 'No notifications yet',
      'requestsFilterViolations': 'Violations',
      'requestsEmptyAll': 'You have not created anything yet.',
      'filterSupported': 'Supported by me',
      'petitionsEmptySupported': 'You have not supported any initiative yet.',
      'petitionsBrowse': 'Browse initiatives',
      'requestsEmptyReports': 'No complaints or violation reports yet.',
      'myRequestsTitle': 'My requests',
      'homeGreeting': 'Hello!',
      'homeSearchHint': 'Find an initiative',
      'homeRecommended': 'Recommended for you',
      'homeSeeAll': 'See all',
      'homeNoRecommended': 'No published initiatives yet.',
      'homeQuickActions': 'Quick actions',
      'petitionNumber': 'No. {number}',
      'daysLeftOne': '{n} day left',
      'daysLeftTwo': '{n} days left',
      'daysLeftFew': '{n} days left',
      'daysLeftMany': '{n} days left',
      'collectionEnded': 'Signature collection has ended',
      'lastDayToSign': 'Last day to sign',
      'statusDetailsLink': 'More about the status',
      'petitionSupportAction': 'Support the initiative',
      'petitionSupportedLabel': 'You supported this initiative',
      'petitionNeedPhone': 'To support the initiative, verify your phone.',
      'petitionNeedKyc':
          'To support the initiative, complete the identity check.',
      'petitionOnModeration':
          'The initiative is being reviewed. Signatures open after publication.',
      'petitionDraftNote': 'A draft is visible only to you.',
      'petitionMunicipalNote':
          'Signatures collected. The municipality is preparing its answer.',
      'petitionOfficialResponseTitle': 'Municipality answer',
      'petitionRejectionTitle': 'Reason for rejection',
      'petitionModeratorNoteTitle': 'Moderator comment',
      'petitionStatusTitle': 'Initiative status',
      'stepSubmit': 'Submission',
      'stepModeration': 'Moderation',
      'stepCollect': 'Signature collection',
      'stepReview': 'Review',
      'stepAnswer': 'Answer',
      'stepOf': 'Step {n} of {total}',
      'wizStep1': 'Basic information',
      'wizStep2': 'Location',
      'wizStep3': 'Photos and files',
      'wizStep4': 'Review',
      'wizTitleLabel': 'Initiative title',
      'wizCategoryLabel': 'Category',
      'wizCategoryPick': 'Choose a category',
      'wizSummaryLabel': 'Initiative description',
      'wizDistrictLabel': 'Neighbourhood',
      'wizDistrictPick': 'Choose a neighbourhood',
      'wizAddressLabel': 'Address or landmark (optional)',
      'wizAddressRequiredLabel': 'Address or landmark',
      'wizErrAddress': 'Address is not entered',
      'wizGeoOutside':
          'The place is outside the city. Enter an address or landmark manually.',
      'wizToReview': 'To review',
      'petitionAttachmentMaxReached': 'Maximum added: {max}',
      'wizCoverHint': 'The first photo becomes the cover.',
      'wizNext': 'Next',
      'wizBack': 'Back',
      'wizSubmit': 'Send for moderation',
      'wizEdit': 'Edit',
      'wizWhatNext':
          'What happens next: moderation, publication, signature collection.',
      'wizErrTitle': 'Title is not filled in',
      'wizErrCategory': 'Category is not selected',
      'wizErrSummary': 'Description is not filled in',
      'wizErrDistrict': 'Neighbourhood is not selected',
      'wizDraftTitle': 'Save a draft?',
      'wizDraftBody':
          'You have started filling in the initiative. Save a draft to continue later.',
      'wizDraftSave': 'Save draft',
      'wizDraftDelete': 'Delete',
      'wizDraftContinue': 'Keep editing',
      'wizDraftSaved': 'Draft saved.',
      'wizDraftDeleted': 'Draft deleted.',
      'wizUntitled': 'Untitled',
      'draftCreatedOn': 'Draft from {date}',
      'wizSubmitted': 'The initiative was sent for moderation.',
      'wizNoFiles': 'No files added.',
      'wizNoAddress': 'No address given.',
      'stepDone': 'completed',
      'stepCurrent': 'current step',
      'stepFuture': 'not reached yet',
      'statusTextDraftTitle': 'The draft has not been submitted yet',
      'statusTextDraftBody':
          'Only you can see this initiative. Submit it for moderation when you are ready.',
      'statusTextModerationTitle': 'Under review',
      'statusTextModerationBody':
          'Your initiative is being checked against the platform rules. This usually takes a few days. Once it is published, signature collection opens.',
      'statusTextPublishedTitle': 'Collecting signatures',
      'statusTextPublishedBody':
          'The initiative is published and residents can support it. When enough signatures are collected, the municipality will review it.',
      'statusTextMunicipalTitle': 'Municipal review',
      'statusTextMunicipalBody':
          'Signatures are collected. The municipality is studying the initiative and preparing its answer.',
      'statusTextImplementedTitle': 'The initiative is implemented',
      'statusTextImplementedBody':
          'The municipality made a decision and carried it out. Details are in the municipality answer on the initiative page.',
      'statusTextRejectedTitle': 'The initiative was rejected',
      'statusTextRejectedBody':
          'The initiative did not go further. The reason is shown on the initiative page.',
      'signaturesOfGoal': '{count} of {goal} signatures',
      'notificationsUnread': 'Notifications, {count} new',
      'notificationsUnreadOne': 'Notifications, {count} new',
      'notificationsUnreadTwo': 'Notifications, {count} new',
      'notificationsUnreadMany': 'Notifications, {count} new',
      'categoryBlag': 'Urban improvement',
      'categoryTransport': 'Transport',
      'categoryEcology': 'Ecology',
      'createSheetTitle': 'What would you like to create?',
      'createSheetPetition': 'Initiative',
      'createSheetPetitionHint':
          'Propose a change in the city and collect signatures',
      'createSheetComplaint': 'Complaint',
      'createSheetComplaintHint':
          'Report a problem: a broken light, a pothole, litter',
      'createSheetViolation': 'Violation report',
      'createSheetViolationHint':
          'Report a broken rule, for example a car on the sidewalk',
      'myComplaints': 'My complaints',
      'myViolationReports': 'My violation reports',
      'petitionDetail': 'Initiative',
      'petitionTitle': 'Initiative title',
      'petitionSummary': 'Short description',
      'petitionNotFound': 'Initiative not found.',
      'noPetitionsYet': 'You haven\'t created any initiatives yet.',
      'statusPublished': 'Published',
      'statusModerationReview': 'Under review',
      'statusDraft': 'Draft',
      'statusTriage': 'Received',
      'statusInProgress': 'In progress',
      'statusResolved': 'Resolved',
      'statusReviewRequired': 'Needs review',
      'statusDispatchTask': 'Field visit scheduled',
      'statusRejected': 'Rejected',
      'statusFieldInProgress': 'Inspector on site',
      'statusValidated': 'Violation confirmed',
      'statusMerged': 'Merged with another report',
      'signatureCountLabel': 'Signatures',
      'betaSignaturePlaceholder':
          'You can sign initiatives after an identity check.',
      'complaints': 'Complaints',
      'createComplaint': 'Create complaint',
      'complaintDetail': 'Complaint',
      'complaintTitle': 'Complaint title',
      'complaintDescription': 'Complaint description',
      'complaintNotFound': 'Complaint not found.',
      'locationLabel': 'Location',
      'manualAddress': 'Address',
      'useCurrentLocation': 'Use current location',
      'captureLocationFailed':
          'Could not capture location. Enter address manually.',
      'attachMedia': 'Attach media',
      'takePhoto': 'Take photo',
      'takeVideo': 'Record video',
      'pickFromGallery': 'Choose from gallery',
      'pickVideoFromGallery': 'Choose video from gallery',
      'attachedMediaCount': 'Attached media',
      'videoLabel': 'Video',
      'confirmLocationTitle': 'Confirm the location',
      'confirmLocationHelp':
          'Review the map preview and address before submitting.',
      'confirmLocationAction': 'Confirm location',
      'editLocationAction': 'Edit location',
      'geoCaptured': 'Location detected',
      'geoAccuracy': '{m} m',
      'geoMismatchDetected':
          'This location seems to be outside the city. Please enter the address manually.',
      'manualAddressRequired': 'Please enter the address manually.',
      'enforcement': 'Report a Violation',
      'createEnforcementReport': 'Create violation report',
      'enforcementReportDetail': 'Violation report',
      'enforcementReportNotFound': 'Violation report not found.',
      'enforcementTitle': 'Violation title',
      'enforcementDescription': 'Violation description',
      'reviewEvidence': 'Review evidence',
      'submitReport': 'Submit report',
      'trustLevelLabel': 'Report reliability',
      'standardTrust': 'Standard',
      'lowGeoConfidence': 'Location is approximate',
      'locationMismatchToggle': 'The location may be inaccurate',
      'locationMismatchHelp':
          'Turn this on if the detected location may be wrong; you will then enter the address manually.',
      'manualAddressRequiredNotice':
          'Please enter the address manually: the photo location may not match it.',
      'profile': 'Profile',
      'inbox': 'Notifications',
      'noNotificationsYet': 'No notifications yet.',
      'language': 'Language',
      'accountInformation': 'Account information',
      'notificationPreferences': 'Notification preferences',
      'emailNotifications': 'Email notifications',
      'pushNotifications': 'Phone notifications',
      'mockModeNotice': 'This is a demo version: the data is fictional.',
      'onboardingNext': 'Next',
      'onboardingGetStarted': 'Get started',
      'onboardingLanguagePrompt': 'Choose your language',
      'onboardingSlideWelcomeTitle': 'Welcome',
      'onboardingSlideWelcomeBody':
          'Initiatives, complaints and violation reports — a direct line to your municipality.',
      'onboardingSlidePetitionsTitle': 'Residents\' initiatives',
      'onboardingSlidePetitionsBody':
          'Browse your neighbours\' initiatives, follow their status and sign the ones that matter to you.',
      'onboardingSlideComplaintsTitle': 'City complaints',
      'onboardingSlideComplaintsBody':
          'Report city problems with photos and an exact address, and follow how they are solved.',
      'onboardingSlideViolationsTitle': 'Report violations',
      'onboardingSlideViolationsBody':
          'Saw a violation? Send photos to the municipal inspectors.',
      'helpAndSupport': 'Help and support',
      'aboutApp': 'About the app',
      'helpFaq': 'FAQ',
      'aboutDescription':
          'G.E.S.H.E.R. helps residents work with the municipality on city matters: initiatives, complaints and violation reports.',
      'emailRequired': 'Email is required.',
      'emailInvalid': 'Enter a valid email address.',
      'passwordRequired': 'Password is required.',
      'passwordTooShort': 'Password must be at least 8 characters.',
      'emailVerificationPending':
          'We\'re waiting for you to confirm your email. Some actions are unavailable until then.',
      'loadErrorMessage': 'Could not load data. Try again.',
      'retryAction': 'Retry',
      'emptyComplaints': 'No complaints yet.',
      'emptyEnforcementReports': 'No violation reports yet.',
      'simulateLoadError': 'Show a list loading error',
      'simulateLoadErrorHelp':
          'For demos: shows what happens when a list fails to load.',
      'importMockSnapshot': 'Load demo data from a file',
      'importMockSnapshotHelp':
          'Choose a file saved in the staff portal to see the same initiatives, complaints and reports here.',
      'importMockSnapshotSuccess': 'Demo data loaded.',
      'importMockSnapshotFailed':
          'Could not load the file. Make sure it was saved in the staff portal of this version.',
      'exportMockSnapshot': 'Save demo data to a file',
      'exportMockSnapshotHelp':
          'Save the initiatives, complaints, reports and notifications from this phone to a file.',
      'exportMockSnapshotSuccess': 'Demo data file saved.',
      'exportMockSnapshotFailed': 'Could not save the file.',
      'phoneVerificationTitle': 'Phone verification',
      'phoneVerificationHelp':
          'Verify your phone number — it\'s the first step to signing initiatives.',
      'phoneNumberLabel': 'Phone number',
      'phoneRequired': 'Phone number is required.',
      'phoneInvalid': 'Enter a valid phone number.',
      'sendOtpAction': 'Send code',
      'otpCodeLabel': 'Verification code',
      'otpRequired': 'Verification code is required.',
      'otpInvalid': 'Enter the 6-digit verification code.',
      'otpSentNotice': 'We\'ve sent you a verification code.',
      'verifyPhoneAction': 'Verify phone',
      'phoneVerifiedLabel': 'Verified phone',
      'phoneVerifiedNotice': 'Phone number verified.',
      'phoneMismatchError':
          'Phone number does not match the sent code request.',
      'mockOtpHint': 'Demo: verification code {code}',
      'secureVerificationTitle': 'Account verification',
      'verifyPhoneCta': 'Verify phone number',
      'kycVerificationTitle': 'Identity check',
      'kycVerificationHelp': 'Complete an identity check to sign initiatives.',
      'kycStatusLabel': 'Check status',
      'kycStatusNotStarted': 'Not started',
      'kycStatusPending': 'Pending review',
      'kycStatusApproved': 'Approved',
      'kycStatusManualReview': 'Being checked by staff',
      'kycStatusRejected': 'Rejected',
      'phoneRequiredBeforeKyc':
          'Verify your phone number before starting identity verification.',
      'kycDocumentStepTitle': 'Document and selfie capture',
      'documentNumberLabel': 'Government ID number',
      'documentNumberRequired': 'Document number is required.',
      'documentNumberInvalid': 'Enter a valid document number.',
      'simulateDocumentCapture': 'Photograph the document (demo)',
      'simulateSelfieCapture': 'Take a selfie (demo)',
      'submitKycAction': 'Submit for checking',
      'kycApprovedHint': 'You can sign initiatives.',
      'kycCheckingHint': 'We are checking your documents…',
      'kycApprovedNotice': 'Identity check passed.',
      'startKycAction': 'Start identity check',
      'phoneVerificationBanner':
          'Verify your phone number to sign initiatives.',
      'kycRequiredBanner':
          'One last step: complete an identity check to sign initiatives.',
      'signPetitionAction': 'Sign the initiative',
      'petitionSignedNotice': 'You signed the initiative.',
      'petitionSignedLabel': 'You signed this initiative',
      'sharePetitionTitle': 'Share initiative',
      'sharePetitionAction': 'Share',
      'shareViaEmail': 'Email',
      'shareViaWhatsApp': 'WhatsApp',
      'shareViaTelegram': 'Telegram',
      'sharePetitionFailed': 'Could not open the share app.',
      'petitionQrTitle': 'Initiative QR code',
      'showPetitionQrAction': 'QR code',
      'copyPetitionLink': 'Copy link',
      'petitionLinkCopied': 'Link copied',
      'kycRequiredForAction': 'This requires an identity check.',
      'secureSessionRequired': 'Please verify your phone number first.',
      'sensitiveActionTitle': 'Confirm the action',
      'sensitiveActionMessage': 'Enter the verification code to continue.',
      'confirmSensitiveAction': 'Confirm action',
      'cancelAction': 'Cancel',
      'searchPetitions': 'Search initiatives',
      'filterAll': 'All',
      'filterPublished': 'Published',
      'filterInReview': 'Under review',
      'filterDraft': 'Draft',
      'noPetitionsMatch': 'No initiatives match your search.',
      'contactFeedbackTitle': 'Contact & feedback',
      'contactFeedbackIntro':
          'Write to the project team: what you liked and what to improve. In the demo version the message is saved only on this phone.',
      'contactNameLabel': 'Name',
      'contactEmailLabel': 'Email',
      'contactMessageLabel': 'Message',
      'contactSubmit': 'Send message',
      'contactSuccess': 'Message saved on this phone.',
      'contactMockNotice':
          'In the full version messages will be delivered to the project team.',
      'contactNameRequired': 'Enter your name.',
      'contactEmailRequired': 'Enter your email.',
      'contactMessageRequired': 'Enter a message.',
      'publicWebLabel': 'Public website',
      'onboardingSlideWebTitle': 'Public website',
      'onboardingSlideWebBody':
          'Browse published initiatives and guides on the G.E.S.H.E.R. citizen site while mobile actions stay in the app.',
      'onboardingOpenWebAction': 'Open public site',
      'simulatePushAction': 'Show a test notification',
      'openNotificationAction': 'Open',
      'petitionAttachmentsTitle': 'Attachments',
      'petitionAttachmentsHelp':
          'Add photos or documents: PDF, Word, or Excel (up to 5 total).',
      'attachPetitionFile': 'Attach file',
      'petitionAttachmentLimitReached':
          'You can attach up to 5 files in total.',
      'petitionAttachmentTypeNotAllowed':
          'Only photos, PDF, Word, and Excel files are supported.',
      'petitionAttachmentCountLabel': '{current} / {max} attachments',
      'petitionAttachmentPhotosLabel': 'Photos',
      'petitionAttachmentDocumentsLabel': 'Documents',
      'petitionAttachmentTypePdf': 'PDF',
      'petitionAttachmentTypeDoc': 'Word',
      'petitionAttachmentTypeExcel': 'Excel',
      'statusImplemented': 'Implemented',
      'statusMunicipalReview': 'Municipal review',
      'demoModeTitle': 'Demo mode',
      'demoModeIntro':
          'Tools for demos. This section won\'t be in the full version.',
      'loginDemoHint':
          'Demo version: any email and a password of 8 or more characters will work.',
      'snapshotVersionMismatch':
          'The file was saved in version {snapshotVersion}, but the app is version {currentVersion}. Save the demo data in the portal again.',
      'submittedOn': 'Submitted {date}',
      'appVersionLine': 'Version {version} (build {build}) · demo data {seed}',
      'demoRibbon': 'Demo',
      'statusNotStarted': 'Not started',
      'statusPending': 'Under review',
      'statusManualReview': 'Staff review',
      'statusApproved': 'Verified',
      'statusInvalid': 'Not confirmed',
      'statusSubmitted': 'Submitted',
      'requestSubmittedOn': 'Date submitted: {date}',
      'statusHint_submitted': 'Sent. Awaiting review by a staff member.',
      'statusHint_triage':
          'Received. Staff are working out who will handle it.',
      'statusHint_review_required':
          'A staff member is checking it: the place or details need to be clarified.',
      'statusHint_dispatch_task':
          'An inspector visit has been scheduled to check it.',
      'statusHint_field_in_progress':
          'The inspector is at the place and is checking it.',
      'statusHint_in_progress':
          'It is being handled; no decision has been made yet.',
      'statusHint_resolved': 'The matter is resolved.',
      'statusHint_validated': 'The violation is confirmed.',
      'statusHint_validated_warning':
          'The violation is confirmed; the offender was given a warning.',
      'statusHint_validated_fine':
          'The violation is confirmed; a fine was issued.',
      'statusHint_validated_no_action':
          'The check is finished; no action is needed.',
      'statusHint_merged':
          'It is merged with another report about the same place and is handled together with it.',
      'statusHint_rejected': 'It was rejected.',
      'statusHint_invalid': 'The violation was not confirmed.',
      'statusValidatedWarning': 'Warning issued',
      'statusValidatedFine': 'Fine issued',
      'statusValidatedNoAction': 'Closed, no action',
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
          'זוהי גרסת הדגמה של אפליקציית התושבים של G.E.S.H.E.R. עם נתונים בדויים. אנו שואפים שכולם יוכלו להשתמש באפליקציה, ופועלים לפי התקן הישראלי ת״י 5568, רמה AA (המבוסס על WCAG 2.0), החל על אפליקציות ככל שהוא ישים. כאן מתואר מה כבר נעשה, איך זה נבדק ומה עדיין חסר.',
      'a11yStmtChecked':
          'בדיקות אוטומטיות (ניגודיות טקסט, גודל ותוויות של רכיבים לחיצים במסכים הראשיים, ארבע שפות) ובדיקה ידנית באמולטור של Android.',
      'a11yStmtLim2': 'האפליקציה עדיין לא נבדקה עם קורא מסך.',
      'a11yStmtLim4': 'גופן מערכת גדול לא נבדק בנפרד.',
      'a11yStmtLim5':
          'האתר ופורטל העובדים אינם כלולים בהצהרה זו; לאתר יש הצהרה משלו.',
      'a11yStmtDone1':
          'ניגודיות הטקסט במסכים הראשיים (כניסה, מסך הבית, רשימת היוזמות וכרטיס יוזמה, עזרה) נבדקת בבדיקות אוטומטיות בארבע שפות.',
      'a11yStmtDone2':
          'רכיבים שאפשר ללחוץ עליהם במסכים אלה אינם קטנים מ-48 × 48 פיקסלים לוגיים ויש להם תווית טקסט (נבדק בבדיקות אוטומטיות).',
      'a11yStmtDone3':
          'הממשק בארבע שפות (רוסית, אנגלית, עברית וערבית); השפה נבחרת בהגדרות. עברית וערבית נקראות מימין לשמאל והחצים מתהפכים.',
      'a11yStmtDone4':
          'כותרות המסכים עוברות לשורה שנייה ואינן נחתכות, ותוויות התפריט התחתון נכנסות ברוחב של 360 פיקסלים לוגיים (נבדק בבדיקות אוטומטיות).',
      'brandTagline': 'הקול שלך. העיר שלך.',
      'signIn': 'התחברות',
      'signUp': 'יצירת חשבון',
      'email': 'אימייל',
      'password': 'סיסמה',
      'forgotPassword': 'שכחתי סיסמה',
      'forgotPasswordHelp':
          'הזינו את כתובת האימייל ונשלח לכם קישור לאיפוס הסיסמה.',
      'sendResetLink': 'שליחת קישור איפוס',
      'resetLinkSentNotice':
          'בגרסת ההדגמה לא נשלח אימייל. בגרסה המלאה הקישור יישלח לתיבת הדואר שלכם.',
      'logout': 'התנתקות',
      'homeTitle': 'בית',
      'petitions': 'יוזמות',
      'myPetitions': 'היוזמות שלי',
      'createPetition': 'יצירת יוזמה',
      'tabCreate': 'יצירה',
      'tabMyRequests': 'הפניות שלי',
      'tabProfile': 'פרופיל',
      'settingsTitle': 'הגדרות',
      'profileBadgeVerified': 'תושב מאומת',
      'profileBadgeIncomplete': 'האימות לא הושלם',
      'profileStatSupported': 'תמכתי',
      'profileStatCreated': 'יצרתי',
      'profileStatRequests': 'פניות',
      'profileNeedPhone': 'אמתו את מספר הטלפון כדי לתמוך ביוזמות.',
      'profileNeedKyc': 'השלימו אימות זהות כדי לתמוך ביוזמות.',
      'profileNoNotifications': 'אין התראות עדיין',
      'requestsFilterViolations': 'הפרות',
      'requestsEmptyAll': 'עוד לא יצרתם דבר.',
      'filterSupported': 'שתמכתי בהן',
      'petitionsEmptySupported': 'עדיין לא תמכת באף יוזמה.',
      'petitionsBrowse': 'לצפייה ביוזמות',
      'requestsEmptyReports': 'עדיין אין תלונות או דיווחי הפרות.',
      'myRequestsTitle': 'הפניות שלי',
      'homeGreeting': 'שלום!',
      'homeSearchHint': 'חיפוש יוזמה',
      'homeRecommended': 'מומלץ עבורך',
      'homeSeeAll': 'הכל',
      'homeNoRecommended': 'עדיין אין יוזמות שפורסמו.',
      'homeQuickActions': 'פעולות מהירות',
      'petitionNumber': 'מס׳ {number}',
      'daysLeftOne': 'נותר יום אחד',
      'daysLeftTwo': 'נותרו יומיים',
      'daysLeftFew': 'נותרו {n} ימים',
      'daysLeftMany': 'נותרו {n} ימים',
      'collectionEnded': 'איסוף החתימות הסתיים',
      'lastDayToSign': 'היום האחרון לחתימה',
      'statusDetailsLink': 'עוד על הסטטוס',
      'petitionSupportAction': 'תמכו ביוזמה',
      'petitionSupportedLabel': 'תמכתם ביוזמה זו',
      'petitionNeedPhone': 'כדי לתמוך ביוזמה, אמתו את מספר הטלפון.',
      'petitionNeedKyc': 'כדי לתמוך ביוזמה, עברו אימות זהות.',
      'petitionOnModeration': 'היוזמה נבדקת. אפשר יהיה לחתום לאחר הפרסום.',
      'petitionDraftNote': 'טיוטה גלויה רק לכם.',
      'petitionMunicipalNote': 'החתימות נאספו. העירייה מכינה תשובה.',
      'petitionOfficialResponseTitle': 'תשובת העירייה',
      'petitionRejectionTitle': 'סיבת הדחייה',
      'petitionModeratorNoteTitle': 'הערת המודרטור',
      'petitionStatusTitle': 'סטטוס היוזמה',
      'stepSubmit': 'הגשה',
      'stepModeration': 'בדיקה',
      'stepCollect': 'איסוף חתימות',
      'stepReview': 'בחינה',
      'stepAnswer': 'תשובה',
      'stepOf': 'שלב {n} מתוך {total}',
      'wizStep1': 'מידע בסיסי',
      'wizStep2': 'מיקום',
      'wizStep3': 'תמונות וקבצים',
      'wizStep4': 'סקירה',
      'wizTitleLabel': 'שם היוזמה',
      'wizCategoryLabel': 'קטגוריה',
      'wizCategoryPick': 'בחרו קטגוריה',
      'wizSummaryLabel': 'תיאור היוזמה',
      'wizDistrictLabel': 'שכונה',
      'wizDistrictPick': 'בחרו שכונה',
      'wizAddressLabel': 'כתובת או ציון דרך (לא חובה)',
      'wizAddressRequiredLabel': 'כתובת או ציון דרך',
      'wizErrAddress': 'הכתובת לא הוזנה',
      'wizGeoOutside': 'המקום מחוץ לעיר. הזינו כתובת או ציון דרך ידנית.',
      'wizToReview': 'לסקירה',
      'petitionAttachmentMaxReached': 'נוסף המקסימום: {max}',
      'wizCoverHint': 'התמונה הראשונה תהיה תמונת הנושא.',
      'wizNext': 'הבא',
      'wizBack': 'חזרה',
      'wizSubmit': 'שליחה לבדיקה',
      'wizEdit': 'עריכה',
      'wizWhatNext': 'מה קורה אחר כך: בדיקה, פרסום, איסוף חתימות.',
      'wizErrTitle': 'השם לא מולא',
      'wizErrCategory': 'הקטגוריה לא נבחרה',
      'wizErrSummary': 'התיאור לא מולא',
      'wizErrDistrict': 'השכונה לא נבחרה',
      'wizDraftTitle': 'לשמור טיוטה?',
      'wizDraftBody':
          'התחלתם למלא את היוזמה. שמרו טיוטה כדי להמשיך מאוחר יותר.',
      'wizDraftSave': 'שמירת טיוטה',
      'wizDraftDelete': 'מחיקה',
      'wizDraftContinue': 'להמשיך',
      'wizDraftSaved': 'הטיוטה נשמרה.',
      'wizDraftDeleted': 'הטיוטה נמחקה.',
      'wizUntitled': 'ללא שם',
      'draftCreatedOn': 'טיוטה מתאריך {date}',
      'wizSubmitted': 'היוזמה נשלחה לבדיקה.',
      'wizNoFiles': 'לא נוספו קבצים.',
      'wizNoAddress': 'לא צוינה כתובת.',
      'stepDone': 'הושלם',
      'stepCurrent': 'השלב הנוכחי',
      'stepFuture': 'עוד לא הגענו לכאן',
      'statusTextDraftTitle': 'הטיוטה עדיין לא הוגשה',
      'statusTextDraftBody':
          'רק אתם רואים את היוזמה. שלחו אותה לבדיקה כשתהיו מוכנים.',
      'statusTextModerationTitle': 'בבדיקה',
      'statusTextModerationBody':
          'היוזמה שלכם נבדקת מול כללי הפלטפורמה. זה נמשך בדרך כלל כמה ימים. לאחר הפרסום יתחיל איסוף החתימות.',
      'statusTextPublishedTitle': 'איסוף חתימות',
      'statusTextPublishedBody':
          'היוזמה פורסמה והתושבים יכולים לתמוך בה. כשיאספו מספיק חתימות, העירייה תבחן אותה.',
      'statusTextMunicipalTitle': 'בבחינת העירייה',
      'statusTextMunicipalBody':
          'החתימות נאספו. העירייה לומדת את היוזמה ומכינה תשובה.',
      'statusTextImplementedTitle': 'היוזמה יושמה',
      'statusTextImplementedBody':
          'העירייה קיבלה החלטה וביצעה אותה. הפרטים בתשובת העירייה בעמוד היוזמה.',
      'statusTextRejectedTitle': 'היוזמה נדחתה',
      'statusTextRejectedBody': 'היוזמה לא התקדמה. הסיבה מופיעה בעמוד היוזמה.',
      'signaturesOfGoal': '{count} מתוך {goal} חתימות',
      'notificationsUnread': 'התראות, {count} חדשות',
      'notificationsUnreadOne': 'התראות, {count} חדשה',
      'notificationsUnreadTwo': 'התראות, {count} חדשות',
      'notificationsUnreadMany': 'התראות, {count} חדשות',
      'categoryBlag': 'שיפור עירוני',
      'categoryTransport': 'תחבורה',
      'categoryEcology': 'אקולוגיה',
      'createSheetTitle': 'מה תרצו ליצור?',
      'createSheetPetition': 'יוזמה',
      'createSheetPetitionHint': 'הציעו שינוי בעיר ואספו חתימות',
      'createSheetComplaint': 'תלונה',
      'createSheetComplaintHint': 'דווחו על בעיה: פנס שבור, בור בכביש, פסולת',
      'createSheetViolation': 'דיווח על הפרה',
      'createSheetViolationHint': 'דווחו על הפרת כללים, למשל רכב על המדרכה',
      'myComplaints': 'התלונות שלי',
      'myViolationReports': 'הדיווחים שלי על הפרות',
      'petitionDetail': 'יוזמה',
      'petitionTitle': 'שם היוזמה',
      'petitionSummary': 'תיאור קצר',
      'petitionNotFound': 'היוזמה לא נמצאה.',
      'noPetitionsYet': 'עדיין לא יצרתם יוזמות.',
      'statusPublished': 'פורסם',
      'statusModerationReview': 'בבדיקה',
      'statusDraft': 'טיוטה',
      'statusTriage': 'התקבל',
      'statusInProgress': 'בטיפול',
      'statusResolved': 'טופל',
      'statusReviewRequired': 'דורש בדיקה',
      'statusDispatchTask': 'נקבע ביקור בשטח',
      'statusRejected': 'נדחה',
      'statusFieldInProgress': 'פקח בשטח',
      'statusValidated': 'ההפרה אושרה',
      'statusMerged': 'אוחד עם דיווח אחר',
      'signatureCountLabel': 'חתימות',
      'betaSignaturePlaceholder': 'אפשר לחתום על יוזמות לאחר אימות זהות.',
      'complaints': 'תלונות',
      'createComplaint': 'יצירת תלונה',
      'complaintDetail': 'תלונה',
      'complaintTitle': 'כותרת התלונה',
      'complaintDescription': 'תיאור התלונה',
      'complaintNotFound': 'התלונה לא נמצאה.',
      'locationLabel': 'מיקום',
      'manualAddress': 'כתובת',
      'useCurrentLocation': 'שימוש במיקום הנוכחי',
      'captureLocationFailed': 'לא ניתן לקבל מיקום. הזינו כתובת ידנית.',
      'attachMedia': 'צירוף מדיה',
      'takePhoto': 'צילום תמונה',
      'takeVideo': 'צילום וידאו',
      'pickFromGallery': 'בחירה מהגלריה',
      'pickVideoFromGallery': 'בחירת וידאו מהגלריה',
      'attachedMediaCount': 'מדיה מצורפת',
      'videoLabel': 'וידאו',
      'confirmLocationTitle': 'אישור המיקום',
      'confirmLocationHelp': 'בדקו את תצוגת המפה והכתובת לפני השליחה.',
      'confirmLocationAction': 'אישור המיקום',
      'editLocationAction': 'עריכת המיקום',
      'geoCaptured': 'המיקום זוהה',
      'geoAccuracy': '{m} מ׳',
      'geoMismatchDetected':
          'נראה שהמיקום מחוץ לתחום העיר. נא להזין את הכתובת ידנית.',
      'manualAddressRequired': 'נא להזין את הכתובת ידנית.',
      'enforcement': 'דיווח על הפרה',
      'createEnforcementReport': 'יצירת דיווח על הפרה',
      'enforcementReportDetail': 'דיווח על הפרה',
      'enforcementReportNotFound': 'דיווח ההפרה לא נמצא.',
      'enforcementTitle': 'כותרת ההפרה',
      'enforcementDescription': 'תיאור ההפרה',
      'reviewEvidence': 'סקירת ראיות',
      'submitReport': 'שליחת דיווח',
      'trustLevelLabel': 'אמינות הדיווח',
      'standardTrust': 'רגילה',
      'lowGeoConfidence': 'המיקום נקבע בצורה לא מדויקת',
      'locationMismatchToggle': 'ייתכן שהמיקום אינו מדויק',
      'locationMismatchHelp':
          'סמנו אם המיקום שזוהה עלול להיות שגוי — אז תצטרכו להזין כתובת ידנית.',
      'manualAddressRequiredNotice':
          'נא להזין את הכתובת ידנית: ייתכן שמיקום הצילום לא תואם לה.',
      'profile': 'פרופיל',
      'inbox': 'התראות',
      'noNotificationsYet': 'עדיין אין התראות.',
      'language': 'שפה',
      'accountInformation': 'פרטי חשבון',
      'notificationPreferences': 'העדפות התראות',
      'emailNotifications': 'התראות אימייל',
      'pushNotifications': 'התראות בטלפון',
      'mockModeNotice': 'זוהי גרסת הדגמה: הנתונים בדויים.',
      'onboardingNext': 'הבא',
      'onboardingGetStarted': 'התחלה',
      'onboardingLanguagePrompt': 'בחרו שפה',
      'onboardingSlideWelcomeTitle': 'ברוכים הבאים',
      'onboardingSlideWelcomeBody':
          'יוזמות, תלונות ודיווחים על הפרות — קשר ישיר עם העירייה.',
      'onboardingSlidePetitionsTitle': 'יוזמות תושבים',
      'onboardingSlidePetitionsBody':
          'עיינו ביוזמות של השכנים, עקבו אחר הסטטוס שלהן וחתמו על אלה שחשובות לכם.',
      'onboardingSlideComplaintsTitle': 'תלונות עירוניות',
      'onboardingSlideComplaintsBody':
          'דווחו על בעיות בעיר עם תמונות וכתובת מדויקת, ועקבו אחר הטיפול בהן.',
      'onboardingSlideViolationsTitle': 'דיווח על הפרות',
      'onboardingSlideViolationsBody': 'ראיתם הפרה? שלחו תמונות לפקחי העירייה.',
      'helpAndSupport': 'עזרה ותמיכה',
      'aboutApp': 'אודות האפליקציה',
      'helpFaq': 'שאלות נפוצות',
      'aboutDescription':
          'G.E.S.H.E.R. עוזרת לתושבים לטפל בנושאים עירוניים יחד עם העירייה: יוזמות, תלונות ודיווחים על הפרות.',
      'emailRequired': 'נדרש להזין אימייל.',
      'emailInvalid': 'הזינו כתובת אימייל תקינה.',
      'passwordRequired': 'נדרש להזין סיסמה.',
      'passwordTooShort': 'הסיסמה חייבת להכיל לפחות 8 תווים.',
      'emailVerificationPending':
          'אנחנו ממתינים לאישור כתובת האימייל שלכם. עד אז חלק מהפעולות לא זמינות.',
      'loadErrorMessage': 'לא ניתן לטעון נתונים. נסו שוב.',
      'retryAction': 'נסו שוב',
      'emptyComplaints': 'עדיין אין תלונות.',
      'emptyEnforcementReports': 'עדיין אין דיווחי הפרות.',
      'simulateLoadError': 'הצגת שגיאה בטעינת רשימה',
      'simulateLoadErrorHelp': 'להדגמה: מה קורה כשרשימה לא נטענת.',
      'importMockSnapshot': 'טעינת נתוני הדגמה מקובץ',
      'importMockSnapshotHelp':
          'בחרו קובץ שנשמר בפורטל העובדים כדי לראות כאן את אותן יוזמות, תלונות ודיווחים.',
      'importMockSnapshotSuccess': 'נתוני ההדגמה נטענו.',
      'importMockSnapshotFailed':
          'לא ניתן לטעון את הקובץ. ודאו שהוא נשמר בפורטל העובדים באותה גרסה.',
      'exportMockSnapshot': 'שמירת נתוני ההדגמה לקובץ',
      'exportMockSnapshotHelp':
          'שמרו לקובץ את היוזמות, התלונות, הדיווחים וההתראות מהטלפון הזה.',
      'exportMockSnapshotSuccess': 'קובץ נתוני ההדגמה נשמר.',
      'exportMockSnapshotFailed': 'לא ניתן לשמור את הקובץ.',
      'phoneVerificationTitle': 'אימות טלפון',
      'phoneVerificationHelp':
          'אמתו את מספר הטלפון — זה הצעד הראשון לחתימה על יוזמות.',
      'phoneNumberLabel': 'מספר טלפון',
      'phoneRequired': 'נדרש מספר טלפון.',
      'phoneInvalid': 'הזינו מספר טלפון תקין.',
      'sendOtpAction': 'שליחת קוד',
      'otpCodeLabel': 'קוד אימות',
      'otpRequired': 'נדרש קוד אימות.',
      'otpInvalid': 'הזינו קוד אימות בן 6 ספרות.',
      'otpSentNotice': 'שלחנו לכם קוד אימות.',
      'verifyPhoneAction': 'אימות טלפון',
      'phoneVerifiedLabel': 'טלפון מאומת',
      'phoneVerifiedNotice': 'מספר הטלפון אומת.',
      'phoneMismatchError': 'מספר הטלפון אינו תואם לבקשת הקוד.',
      'mockOtpHint': 'הדגמה: קוד האימות {code}',
      'secureVerificationTitle': 'אימות החשבון',
      'verifyPhoneCta': 'אימות מספר טלפון',
      'kycVerificationTitle': 'אימות זהות',
      'kycVerificationHelp': 'השלימו אימות זהות כדי לחתום על יוזמות.',
      'kycStatusLabel': 'סטטוס האימות',
      'kycStatusNotStarted': 'לא התחיל',
      'kycStatusPending': 'ממתין לבדיקה',
      'kycStatusApproved': 'מאושר',
      'kycStatusManualReview': 'בבדיקת עובד/ת',
      'kycStatusRejected': 'נדחה',
      'phoneRequiredBeforeKyc': 'יש לאמת טלפון לפני תחילת אימות זהות.',
      'kycDocumentStepTitle': 'צילום מסמך וסלפי',
      'documentNumberLabel': 'מספר תעודת זהות',
      'documentNumberRequired': 'נדרש מספר מסמך.',
      'documentNumberInvalid': 'הזינו מספר מסמך תקין.',
      'simulateDocumentCapture': 'צילום התעודה (הדגמה)',
      'simulateSelfieCapture': 'צילום סלפי (הדגמה)',
      'submitKycAction': 'שליחה לאימות',
      'kycApprovedHint': 'ניתן לחתום על יוזמות.',
      'kycCheckingHint': 'אנחנו בודקים את המסמכים…',
      'kycApprovedNotice': 'אימות הזהות הושלם.',
      'startKycAction': 'התחלת אימות זהות',
      'phoneVerificationBanner': 'אמתו את מספר הטלפון כדי לחתום על יוזמות.',
      'kycRequiredBanner':
          'נשאר צעד אחד: השלימו אימות זהות כדי לחתום על יוזמות.',
      'signPetitionAction': 'חתימה על היוזמה',
      'petitionSignedNotice': 'חתמתם על היוזמה.',
      'petitionSignedLabel': 'חתמתם על יוזמה זו',
      'sharePetitionTitle': 'שיתוף היוזמה',
      'sharePetitionAction': 'שיתוף',
      'shareViaEmail': 'אימייל',
      'shareViaWhatsApp': 'WhatsApp',
      'shareViaTelegram': 'Telegram',
      'sharePetitionFailed': 'לא ניתן לפתוח את אפליקציית השיתוף.',
      'petitionQrTitle': 'קוד QR של היוזמה',
      'showPetitionQrAction': 'קוד QR',
      'copyPetitionLink': 'העתקת קישור',
      'petitionLinkCopied': 'הקישור הועתק',
      'kycRequiredForAction': 'הפעולה הזו דורשת אימות זהות.',
      'secureSessionRequired': 'נא לאמת קודם את מספר הטלפון.',
      'sensitiveActionTitle': 'אישור הפעולה',
      'sensitiveActionMessage': 'הזינו את קוד האימות כדי להמשיך.',
      'confirmSensitiveAction': 'אישור פעולה',
      'cancelAction': 'ביטול',
      'searchPetitions': 'חיפוש יוזמות',
      'filterAll': 'הכל',
      'filterPublished': 'פורסמו',
      'filterInReview': 'בבדיקה',
      'filterDraft': 'טיוטה',
      'noPetitionsMatch': 'לא נמצאו יוזמות התואמות לחיפוש.',
      'contactFeedbackTitle': 'יצירת קשר',
      'contactFeedbackIntro':
          'כתבו לצוות הפרויקט מה אהבתם ומה כדאי לשפר. בגרסת ההדגמה ההודעה נשמרת רק בטלפון הזה.',
      'contactNameLabel': 'שם',
      'contactEmailLabel': 'אימייל',
      'contactMessageLabel': 'הודעה',
      'contactSubmit': 'שליחה',
      'contactSuccess': 'ההודעה נשמרה בטלפון הזה.',
      'contactMockNotice': 'בגרסה המלאה ההודעות יגיעו לצוות הפרויקט.',
      'contactNameRequired': 'הזינו שם.',
      'contactEmailRequired': 'הזינו אימייל.',
      'contactMessageRequired': 'הזינו הודעה.',
      'publicWebLabel': 'אתר ציבורי',
      'onboardingSlideWebTitle': 'אתר ציבורי',
      'onboardingSlideWebBody': 'עיינו ביוזמות ומדריכים באתר G.E.S.H.E.R.',
      'onboardingOpenWebAction': 'פתיחת האתר',
      'simulatePushAction': 'הצגת התראת בדיקה',
      'openNotificationAction': 'פתיחה',
      'petitionAttachmentsTitle': 'קבצים מצורפים',
      'petitionAttachmentsHelp':
          'ניתן לצרף תמונות או מסמכים: PDF, Word או Excel (עד 5 בסך הכל).',
      'attachPetitionFile': 'צירוף קובץ',
      'petitionAttachmentLimitReached': 'ניתן לצרף עד 5 קבצים בסך הכל.',
      'petitionAttachmentTypeNotAllowed':
          'הפורמטים הנתמכים: תמונות, PDF, Word, Excel.',
      'petitionAttachmentCountLabel': '{current} / {max} קבצים מצורפים',
      'petitionAttachmentPhotosLabel': 'תמונות',
      'petitionAttachmentDocumentsLabel': 'מסמכים',
      'petitionAttachmentTypePdf': 'PDF',
      'petitionAttachmentTypeDoc': 'Word',
      'petitionAttachmentTypeExcel': 'Excel',
      'statusImplemented': 'יושם',
      'statusMunicipalReview': 'בבחינת העירייה',
      'demoModeTitle': 'מצב הדגמה',
      'demoModeIntro': 'כלים להדגמה. בגרסה המלאה האזור הזה לא יופיע.',
      'loginDemoHint':
          'גרסת הדגמה: כל כתובת אימייל וסיסמה באורך 8 תווים לפחות יעבדו.',
      'snapshotVersionMismatch':
          'הקובץ נשמר בגרסה {snapshotVersion}, והאפליקציה בגרסה {currentVersion}. שמרו שוב את נתוני ההדגמה בפורטל.',
      'submittedOn': 'הוגשה {date}',
      'appVersionLine': 'גרסה {version} (בנייה {build}) · נתוני הדגמה {seed}',
      'demoRibbon': 'הדגמה',
      'statusNotStarted': 'לא התחיל',
      'statusPending': 'בבדיקה',
      'statusManualReview': 'בבדיקת עובד',
      'statusApproved': 'אומת',
      'statusInvalid': 'לא אושר',
      'statusSubmitted': 'נשלח',
      'requestSubmittedOn': 'תאריך הגשה: {date}',
      'statusHint_submitted': 'נשלח. ממתין לבדיקה של איש צוות.',
      'statusHint_triage': 'התקבל. אנשי הצוות מחליטים מי יטפל בפנייה.',
      'statusHint_review_required':
          'איש צוות בודק: צריך לברר את המקום או הפרטים.',
      'statusHint_dispatch_task': 'נקבע ביקור של פקח לצורך הבדיקה.',
      'statusHint_field_in_progress': 'הפקח נמצא במקום ובודק.',
      'statusHint_in_progress': 'בטיפול, עדיין לא התקבלה החלטה.',
      'statusHint_resolved': 'הנושא טופל.',
      'statusHint_validated': 'ההפרה אושרה.',
      'statusHint_validated_warning': 'ההפרה אושרה, ולמפר ניתנה אזהרה.',
      'statusHint_validated_fine': 'ההפרה אושרה, ונרשם קנס.',
      'statusHint_validated_no_action': 'הבדיקה הסתיימה, אין צורך בצעדים.',
      'statusHint_merged': 'אוחד עם דיווח אחר על אותו מקום ומטופל יחד איתו.',
      'statusHint_rejected': 'נדחה.',
      'statusHint_invalid': 'ההפרה לא אושרה.',
      'statusValidatedWarning': 'ניתנה אזהרה',
      'statusValidatedFine': 'ניתן קנס',
      'statusValidatedNoAction': 'נסגר ללא צעדים',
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
          'Это демонстрационная версия приложения жителя G.E.S.H.E.R. с вымышленными данными. Мы стремимся, чтобы приложением могли пользоваться все, и ориентируемся на израильский стандарт № 5568, уровень AA (он основан на WCAG 2.0); к приложениям он применяется в той мере, в какой это возможно. Здесь описано, что уже сделано, как это проверяли и чего ещё нет.',
      'a11yStmtChecked':
          'Автоматические тесты (контраст текста, размер и подписи нажимаемых элементов на основных экранах, четыре языка) и ручная проверка на эмуляторе Android.',
      'a11yStmtLim2': 'Экранным чтецом приложение ещё не проверяли.',
      'a11yStmtLim4': 'Крупный системный шрифт отдельно не проверяли.',
      'a11yStmtLim5':
          'Сайт и веб-портал сотрудников в это заявление не входят; у сайта есть своё заявление.',
      'a11yStmtDone1':
          'Контраст текста на основных экранах (вход, главная, список и карточка инициативы, справка) проверяется автотестами на четырёх языках.',
      'a11yStmtDone2':
          'Нажимаемые элементы на этих экранах не меньше 48 × 48 условных пикселей и имеют текстовую подпись (проверяется автотестами).',
      'a11yStmtDone3':
          'Интерфейс на четырёх языках (русский, английский, иврит, арабский); язык выбирается в настройках. Иврит и арабский читаются справа налево, стрелки в них зеркальны.',
      'a11yStmtDone4':
          'Заголовки экранов переносятся на вторую строку и не обрезаются, подписи нижнего меню помещаются при ширине 360 условных пикселей (проверяется автотестами).',
      'brandTagline': 'Ваш голос. Ваш город.',
      'signIn': 'Войти',
      'signUp': 'Создать аккаунт',
      'email': 'Email',
      'password': 'Пароль',
      'forgotPassword': 'Забыли пароль',
      'forgotPasswordHelp':
          'Введите email — мы пришлём ссылку для сброса пароля.',
      'sendResetLink': 'Отправить ссылку',
      'resetLinkSentNotice':
          'В демо-версии письмо не отправляется. В рабочей версии ссылка придёт на ваш email.',
      'logout': 'Выйти',
      'homeTitle': 'Главная',
      'petitions': 'Инициативы',
      'myPetitions': 'Мои инициативы',
      'createPetition': 'Создать инициативу',
      'tabCreate': 'Создать',
      'tabMyRequests': 'Обращения',
      'tabProfile': 'Профиль',
      'settingsTitle': 'Настройки',
      'profileBadgeVerified': 'Проверенный житель',
      'profileBadgeIncomplete': 'Проверка не завершена',
      'profileStatSupported': 'Поддержал',
      'profileStatCreated': 'Создал',
      'profileStatRequests': 'Обращений',
      'profileNeedPhone': 'Подтвердите телефон, чтобы поддерживать инициативы.',
      'profileNeedKyc':
          'Пройдите проверку личности, чтобы поддерживать инициативы.',
      'profileNoNotifications': 'Пока нет уведомлений',
      'requestsFilterViolations': 'Нарушения',
      'requestsEmptyAll': 'Вы пока ничего не создали.',
      'filterSupported': 'Я поддержал',
      'petitionsEmptySupported': 'Вы пока не поддержали ни одной инициативы.',
      'petitionsBrowse': 'Смотреть инициативы',
      'requestsEmptyReports': 'Жалоб и сообщений о нарушениях пока нет.',
      'myRequestsTitle': 'Мои обращения',
      'homeGreeting': 'Здравствуйте!',
      'homeSearchHint': 'Найти инициативу',
      'homeRecommended': 'Рекомендуем вам',
      'homeSeeAll': 'Все',
      'homeNoRecommended': 'Опубликованных инициатив пока нет.',
      'homeQuickActions': 'Быстрые действия',
      'petitionNumber': '№ {number}',
      'daysLeftOne': 'Остался {n} день',
      'daysLeftTwo': 'Осталось {n} дня',
      'daysLeftFew': 'Осталось {n} дня',
      'daysLeftMany': 'Осталось {n} дней',
      'collectionEnded': 'Сбор подписей завершён',
      'lastDayToSign': 'Последний день сбора подписей',
      'statusDetailsLink': 'Подробнее о статусе',
      'petitionSupportAction': 'Поддержать инициативу',
      'petitionSupportedLabel': 'Вы поддержали',
      'petitionNeedPhone': 'Чтобы поддержать инициативу, подтвердите телефон.',
      'petitionNeedKyc':
          'Чтобы поддержать инициативу, пройдите проверку личности.',
      'petitionOnModeration':
          'Инициатива на проверке, подписи откроются после публикации.',
      'petitionDraftNote': 'Черновик виден только вам.',
      'petitionMunicipalNote': 'Подписи собраны. Муниципалитет готовит ответ.',
      'petitionOfficialResponseTitle': 'Ответ муниципалитета',
      'petitionRejectionTitle': 'Причина отказа',
      'petitionModeratorNoteTitle': 'Комментарий модератора',
      'petitionStatusTitle': 'Статус инициативы',
      'stepSubmit': 'Подача',
      'stepModeration': 'Модерация',
      'stepCollect': 'Сбор подписей',
      'stepReview': 'Рассмотрение',
      'stepAnswer': 'Ответ',
      'stepOf': 'Шаг {n} из {total}',
      'wizStep1': 'Основная информация',
      'wizStep2': 'Место',
      'wizStep3': 'Фото и файлы',
      'wizStep4': 'Проверка',
      'wizTitleLabel': 'Название инициативы',
      'wizCategoryLabel': 'Категория',
      'wizCategoryPick': 'Выберите категорию',
      'wizSummaryLabel': 'Описание инициативы',
      'wizDistrictLabel': 'Район',
      'wizDistrictPick': 'Выберите район',
      'wizAddressLabel': 'Адрес или ориентир (необязательно)',
      'wizAddressRequiredLabel': 'Адрес или ориентир',
      'wizErrAddress': 'Адрес не указан',
      'wizGeoOutside':
          'Место за пределами города. Укажите адрес или ориентир вручную.',
      'wizToReview': 'К проверке',
      'petitionAttachmentMaxReached': 'Добавлено максимум: {max}',
      'wizCoverHint': 'Первое фото станет обложкой.',
      'wizNext': 'Далее',
      'wizBack': 'Назад',
      'wizSubmit': 'Отправить на модерацию',
      'wizEdit': 'Изменить',
      'wizWhatNext': 'Что будет дальше: модерация, публикация, сбор подписей.',
      'wizErrTitle': 'Название не заполнено',
      'wizErrCategory': 'Категория не выбрана',
      'wizErrSummary': 'Описание не заполнено',
      'wizErrDistrict': 'Район не выбран',
      'wizDraftTitle': 'Сохранить черновик?',
      'wizDraftBody':
          'Вы начали заполнять инициативу. Сохраните черновик, чтобы продолжить позже.',
      'wizDraftSave': 'Сохранить черновик',
      'wizDraftDelete': 'Удалить',
      'wizDraftContinue': 'Продолжить',
      'wizDraftSaved': 'Черновик сохранён.',
      'wizDraftDeleted': 'Черновик удалён.',
      'wizUntitled': 'Без названия',
      'draftCreatedOn': 'Черновик от {date}',
      'wizSubmitted': 'Инициатива отправлена на модерацию.',
      'wizNoFiles': 'Файлы не добавлены.',
      'wizNoAddress': 'Адрес не указан.',
      'stepDone': 'пройден',
      'stepCurrent': 'текущий шаг',
      'stepFuture': 'впереди',
      'statusTextDraftTitle': 'Черновик ещё не подан',
      'statusTextDraftBody':
          'Инициативу видите только вы. Отправьте её на модерацию, когда будете готовы.',
      'statusTextModerationTitle': 'На проверке',
      'statusTextModerationBody':
          'Ваша инициатива проверяется на соответствие правилам платформы. Обычно это занимает несколько дней. После публикации откроется сбор подписей.',
      'statusTextPublishedTitle': 'Идёт сбор подписей',
      'statusTextPublishedBody':
          'Инициатива опубликована, жители могут её поддержать. Когда наберётся достаточно подписей, её рассмотрит муниципалитет.',
      'statusTextMunicipalTitle': 'Рассмотрение муниципалитетом',
      'statusTextMunicipalBody':
          'Подписи собраны. Муниципалитет изучает инициативу и готовит ответ.',
      'statusTextImplementedTitle': 'Инициатива реализована',
      'statusTextImplementedBody':
          'Муниципалитет принял решение и выполнил его. Подробности — в ответе муниципалитета на странице инициативы.',
      'statusTextRejectedTitle': 'Инициатива отклонена',
      'statusTextRejectedBody':
          'Дальше инициатива не пошла. Причина указана на странице инициативы.',
      'signaturesOfGoal': '{count} из {goal} подписей',
      'notificationsUnread': 'Уведомления, {count} {new}',
      'notificationsUnreadOne': 'Уведомления, {count} {new}',
      'notificationsUnreadTwo': 'Уведомления, {count} {new}',
      'notificationsUnreadMany': 'Уведомления, {count} {new}',
      'categoryBlag': 'Благоустройство',
      'categoryTransport': 'Транспорт',
      'categoryEcology': 'Экология',
      'createSheetTitle': 'Что вы хотите создать?',
      'createSheetPetition': 'Инициатива',
      'createSheetPetitionHint':
          'Предложите изменение в городе и соберите подписи',
      'createSheetComplaint': 'Жалоба',
      'createSheetComplaintHint':
          'Сообщите о проблеме: сломанный фонарь, яма, мусор',
      'createSheetViolation': 'Сообщение о нарушении',
      'createSheetViolationHint':
          'Сообщите о нарушении правил, например о машине на тротуаре',
      'myComplaints': 'Мои жалобы',
      'myViolationReports': 'Мои сообщения о нарушениях',
      'petitionDetail': 'Инициатива',
      'petitionTitle': 'Название инициативы',
      'petitionSummary': 'Краткое описание',
      'petitionNotFound': 'Инициатива не найдена.',
      'noPetitionsYet': 'Вы ещё не создали ни одной инициативы.',
      'statusPublished': 'Опубликовано',
      'statusModerationReview': 'На проверке',
      'statusDraft': 'Черновик',
      'statusTriage': 'Принято',
      'statusInProgress': 'В работе',
      'statusResolved': 'Решено',
      'statusReviewRequired': 'Нужна проверка',
      'statusDispatchTask': 'Назначен выезд',
      'statusRejected': 'Отклонено',
      'statusFieldInProgress': 'Инспектор на месте',
      'statusValidated': 'Нарушение подтверждено',
      'statusMerged': 'Объединено с другим сообщением',
      'signatureCountLabel': 'Подписи',
      'betaSignaturePlaceholder':
          'Подписать инициативу можно после проверки личности.',
      'complaints': 'Жалобы',
      'createComplaint': 'Создать жалобу',
      'complaintDetail': 'Жалоба',
      'complaintTitle': 'Название жалобы',
      'complaintDescription': 'Описание жалобы',
      'complaintNotFound': 'Жалоба не найдена.',
      'locationLabel': 'Место',
      'manualAddress': 'Адрес',
      'useCurrentLocation': 'Использовать текущую геопозицию',
      'captureLocationFailed':
          'Не удалось получить геопозицию. Введите адрес вручную.',
      'attachMedia': 'Прикрепить медиа',
      'takePhoto': 'Сделать фото',
      'takeVideo': 'Записать видео',
      'pickFromGallery': 'Выбрать из галереи',
      'pickVideoFromGallery': 'Выбрать видео из галереи',
      'attachedMediaCount': 'Прикреплённые медиа',
      'videoLabel': 'Видео',
      'confirmLocationTitle': 'Подтвердите место',
      'confirmLocationHelp': 'Проверьте карту и адрес перед отправкой.',
      'confirmLocationAction': 'Подтвердить место',
      'editLocationAction': 'Изменить место',
      'geoCaptured': 'Геопозиция определена',
      'geoAccuracy': '{m} м',
      'geoMismatchDetected':
          'Похоже, место находится за пределами города. Укажите адрес вручную.',
      'manualAddressRequired': 'Укажите адрес вручную.',
      'enforcement': 'Сообщить о нарушении',
      'createEnforcementReport': 'Создать сообщение о нарушении',
      'enforcementReportDetail': 'Сообщение о нарушении',
      'enforcementReportNotFound': 'Сообщение о нарушении не найдено.',
      'enforcementTitle': 'Название нарушения',
      'enforcementDescription': 'Описание нарушения',
      'reviewEvidence': 'Проверить материалы',
      'submitReport': 'Отправить сообщение',
      'trustLevelLabel': 'Надёжность сообщения',
      'standardTrust': 'Обычная',
      'lowGeoConfidence': 'Место определено неточно',
      'locationMismatchToggle': 'Место может быть определено неточно',
      'locationMismatchHelp':
          'Отметьте, если место определилось неверно, — тогда нужно будет указать адрес вручную.',
      'manualAddressRequiredNotice':
          'Укажите адрес вручную: место съёмки может не совпадать с адресом.',
      'profile': 'Профиль',
      'inbox': 'Уведомления',
      'noNotificationsYet': 'Уведомлений пока нет.',
      'language': 'Язык',
      'accountInformation': 'Информация об аккаунте',
      'notificationPreferences': 'Настройки уведомлений',
      'emailNotifications': 'Уведомления по email',
      'pushNotifications': 'Уведомления на телефоне',
      'mockModeNotice': 'Это демонстрационная версия: данные вымышлены.',
      'onboardingNext': 'Далее',
      'onboardingGetStarted': 'Начать',
      'onboardingLanguagePrompt': 'Выберите язык',
      'onboardingSlideWelcomeTitle': 'Добро пожаловать',
      'onboardingSlideWelcomeBody':
          'Инициативы, жалобы и сообщения о нарушениях — прямая связь с мэрией.',
      'onboardingSlidePetitionsTitle': 'Инициативы жителей',
      'onboardingSlidePetitionsBody':
          'Смотрите инициативы соседей, следите за их статусом и подписывайте те, что важны для вас.',
      'onboardingSlideComplaintsTitle': 'Городские жалобы',
      'onboardingSlideComplaintsBody':
          'Сообщайте о городских проблемах с фото и точным адресом — и следите, как их решают.',
      'onboardingSlideViolationsTitle': 'Сообщения о нарушениях',
      'onboardingSlideViolationsBody':
          'Увидели нарушение — отправьте фото инспекторам мэрии.',
      'helpAndSupport': 'Помощь и поддержка',
      'aboutApp': 'О приложении',
      'helpFaq': 'Частые вопросы',
      'aboutDescription':
          'G.E.S.H.E.R. помогает жителям решать городские вопросы вместе с мэрией: инициативы, жалобы и сообщения о нарушениях.',
      'emailRequired': 'Укажите email.',
      'emailInvalid': 'Введите корректный email.',
      'passwordRequired': 'Укажите пароль.',
      'passwordTooShort': 'Пароль должен содержать минимум 8 символов.',
      'emailVerificationPending':
          'Мы ждём подтверждения вашего email. До этого часть действий недоступна.',
      'loadErrorMessage': 'Не удалось загрузить данные. Попробуйте снова.',
      'retryAction': 'Повторить',
      'emptyComplaints': 'Жалоб пока нет.',
      'emptyEnforcementReports': 'Сообщений о нарушениях пока нет.',
      'simulateLoadError': 'Показать ошибку загрузки списка',
      'simulateLoadErrorHelp':
          'Для демонстрации: как приложение ведёт себя, если список не загрузился.',
      'importMockSnapshot': 'Загрузить демо-данные из файла',
      'importMockSnapshotHelp':
          'Выберите файл, сохранённый в портале сотрудников: в приложении появятся те же инициативы, жалобы и сообщения.',
      'importMockSnapshotSuccess': 'Демо-данные загружены.',
      'importMockSnapshotFailed':
          'Не удалось загрузить файл. Проверьте, что он сохранён в портале сотрудников этой версии.',
      'exportMockSnapshot': 'Сохранить демо-данные в файл',
      'exportMockSnapshotHelp':
          'Сохраните инициативы, жалобы, сообщения и уведомления с этого телефона в файл.',
      'exportMockSnapshotSuccess': 'Файл с демо-данными сохранён.',
      'exportMockSnapshotFailed': 'Не удалось сохранить файл.',
      'phoneVerificationTitle': 'Подтверждение телефона',
      'phoneVerificationHelp':
          'Подтвердите номер телефона — это первый шаг, чтобы подписывать инициативы.',
      'phoneNumberLabel': 'Номер телефона',
      'phoneRequired': 'Укажите номер телефона.',
      'phoneInvalid': 'Введите корректный номер телефона.',
      'sendOtpAction': 'Отправить код',
      'otpCodeLabel': 'Код подтверждения',
      'otpRequired': 'Укажите код подтверждения.',
      'otpInvalid': 'Введите 6-значный код.',
      'otpSentNotice': 'Мы отправили код подтверждения.',
      'verifyPhoneAction': 'Подтвердить телефон',
      'phoneVerifiedLabel': 'Подтверждённый телефон',
      'phoneVerifiedNotice': 'Телефон подтверждён.',
      'phoneMismatchError': 'Номер телефона не совпадает с запросом кода.',
      'mockOtpHint': 'Демо: код подтверждения {code}',
      'secureVerificationTitle': 'Подтверждение аккаунта',
      'verifyPhoneCta': 'Подтвердить телефон',
      'kycVerificationTitle': 'Проверка личности',
      'kycVerificationHelp':
          'Пройдите проверку личности, чтобы подписывать инициативы.',
      'kycStatusLabel': 'Статус проверки',
      'kycStatusNotStarted': 'Не начата',
      'kycStatusPending': 'На проверке',
      'kycStatusApproved': 'Одобрена',
      'kycStatusManualReview': 'Проверяет сотрудник',
      'kycStatusRejected': 'Отклонена',
      'phoneRequiredBeforeKyc': 'Сначала подтвердите телефон.',
      'kycDocumentStepTitle': 'Документ и селфи',
      'documentNumberLabel': 'Номер удостоверения',
      'documentNumberRequired': 'Укажите номер документа.',
      'documentNumberInvalid': 'Введите корректный номер документа.',
      'simulateDocumentCapture': 'Сфотографировать документ (демо)',
      'simulateSelfieCapture': 'Сделать селфи (демо)',
      'submitKycAction': 'Отправить на проверку',
      'kycApprovedHint': 'Вы можете подписывать инициативы.',
      'kycCheckingHint': 'Проверяем документы…',
      'kycApprovedNotice': 'Проверка личности пройдена.',
      'startKycAction': 'Пройти проверку личности',
      'phoneVerificationBanner':
          'Подтвердите номер телефона, чтобы подписывать инициативы.',
      'kycRequiredBanner':
          'Остался последний шаг: пройдите проверку личности, чтобы подписывать инициативы.',
      'signPetitionAction': 'Подписать инициативу',
      'petitionSignedNotice': 'Вы подписали инициативу.',
      'petitionSignedLabel': 'Вы подписали эту инициативу',
      'sharePetitionTitle': 'Поделиться инициативой',
      'sharePetitionAction': 'Поделиться',
      'shareViaEmail': 'Email',
      'shareViaWhatsApp': 'WhatsApp',
      'shareViaTelegram': 'Telegram',
      'sharePetitionFailed': 'Не удалось открыть приложение для отправки.',
      'petitionQrTitle': 'QR-код инициативы',
      'showPetitionQrAction': 'QR-код',
      'copyPetitionLink': 'Копировать ссылку',
      'petitionLinkCopied': 'Ссылка скопирована',
      'kycRequiredForAction': 'Для этого нужна проверка личности.',
      'secureSessionRequired': 'Сначала подтвердите номер телефона.',
      'sensitiveActionTitle': 'Подтвердите действие',
      'sensitiveActionMessage': 'Введите код подтверждения, чтобы продолжить.',
      'confirmSensitiveAction': 'Подтвердить',
      'cancelAction': 'Отмена',
      'searchPetitions': 'Поиск инициатив',
      'filterAll': 'Все',
      'filterPublished': 'Опубликованные',
      'filterInReview': 'На проверке',
      'filterDraft': 'Черновики',
      'noPetitionsMatch': 'Нет инициатив по вашему запросу.',
      'contactFeedbackTitle': 'Контакты и обратная связь',
      'contactFeedbackIntro':
          'Напишите команде проекта: что понравилось и что улучшить. В демо-версии сообщение сохраняется только на этом телефоне.',
      'contactNameLabel': 'Имя',
      'contactEmailLabel': 'Email',
      'contactMessageLabel': 'Сообщение',
      'contactSubmit': 'Отправить',
      'contactSuccess': 'Сообщение сохранено на этом телефоне.',
      'contactMockNotice':
          'В рабочей версии сообщения будут приходить команде проекта.',
      'contactNameRequired': 'Укажите имя.',
      'contactEmailRequired': 'Укажите email.',
      'contactMessageRequired': 'Введите сообщение.',
      'publicWebLabel': 'Публичный сайт',
      'onboardingSlideWebTitle': 'Публичный сайт',
      'onboardingSlideWebBody':
          'Смотрите опубликованные инициативы и справку на сайте G.E.S.H.E.R., а действия — в приложении.',
      'onboardingOpenWebAction': 'Открыть сайт',
      'simulatePushAction': 'Показать тестовое уведомление',
      'openNotificationAction': 'Открыть',
      'petitionAttachmentsTitle': 'Вложения',
      'petitionAttachmentsHelp':
          'Фото или документы: PDF, Word или Excel (не более 5 всего).',
      'attachPetitionFile': 'Прикрепить файл',
      'petitionAttachmentLimitReached': 'Можно прикрепить не более 5 файлов.',
      'petitionAttachmentTypeNotAllowed':
          'Поддерживаются только фото, PDF, Word и Excel.',
      'petitionAttachmentCountLabel': '{current} / {max} вложений',
      'petitionAttachmentPhotosLabel': 'Фото',
      'petitionAttachmentDocumentsLabel': 'Документы',
      'petitionAttachmentTypePdf': 'PDF',
      'petitionAttachmentTypeDoc': 'Word',
      'petitionAttachmentTypeExcel': 'Excel',
      'statusImplemented': 'Реализовано',
      'statusMunicipalReview': 'Рассмотрение',
      'demoModeTitle': 'Демо-режим',
      'demoModeIntro':
          'Инструменты для демонстрации. В рабочей версии этого раздела не будет.',
      'loginDemoHint':
          'Демо-версия: подойдёт любой email и пароль от 8 символов.',
      'snapshotVersionMismatch':
          'Файл сохранён в версии {snapshotVersion}, а приложение — версии {currentVersion}. Сохраните демо-данные в портале заново.',
      'submittedOn': 'Подана {date}',
      'appVersionLine':
          'Версия {version} (сборка {build}) · демо-данные {seed}',
      'demoRibbon': 'Демо',
      'statusNotStarted': 'Не начато',
      'statusPending': 'На проверке',
      'statusManualReview': 'Проверяет сотрудник',
      'statusApproved': 'Подтверждено',
      'statusInvalid': 'Не подтвердилось',
      'statusSubmitted': 'Отправлено',
      'requestSubmittedOn': 'Дата подачи: {date}',
      'statusHint_submitted': 'Отправлено. Ожидает рассмотрения сотрудником.',
      'statusHint_triage': 'Принято. Сотрудники определяют, кто этим займётся.',
      'statusHint_review_required':
          'Сотрудник проверяет сообщение: нужно уточнить место или данные.',
      'statusHint_dispatch_task': 'Для проверки назначен выезд инспектора.',
      'statusHint_field_in_progress':
          'Инспектор на месте и проверяет сообщение.',
      'statusHint_in_progress': 'Этим занимаются, решение ещё не принято.',
      'statusHint_resolved': 'Вопрос решён.',
      'statusHint_validated': 'Нарушение подтверждено.',
      'statusHint_validated_warning':
          'Нарушение подтверждено, нарушителю вынесено предупреждение.',
      'statusHint_validated_fine': 'Нарушение подтверждено, выписан штраф.',
      'statusHint_validated_no_action':
          'Проверка закончена, никаких мер не требуется.',
      'statusHint_merged':
          'Объединено с другим сообщением о том же месте и рассматривается вместе с ним.',
      'statusHint_rejected': 'Отклонено.',
      'statusHint_invalid': 'Нарушение не подтвердилось.',
      'statusValidatedWarning': 'Вынесено предупреждение',
      'statusValidatedFine': 'Выписан штраф',
      'statusValidatedNoAction': 'Закрыто без мер',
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
          'هذه نسخة تجريبية من تطبيق السكان G.E.S.H.E.R. ببيانات وهمية. نسعى لأن يتمكن الجميع من استخدام التطبيق، ونعتمد المعيار الإسرائيلي رقم 5568 بمستوى AA (المبني على WCAG 2.0)، وهو يُطبَّق على التطبيقات بقدر ما ينطبق. يوضح هذا البيان ما أُنجز وكيف جرى الفحص وما ينقص بعد.',
      'a11yStmtChecked':
          'اختبارات آلية (تباين النص وحجم وتسميات العناصر القابلة للّمس في الشاشات الرئيسية، بأربع لغات) وفحص يدوي على محاكي Android.',
      'a11yStmtLim2': 'لم يُفحص التطبيق بعد بقارئ شاشة.',
      'a11yStmtLim4': 'لم يُفحص الخط الكبير للنظام بشكل منفصل.',
      'a11yStmtLim5':
          'الموقع وبوابة الموظفين غير مشمولين بهذا البيان؛ وللموقع بيانه الخاص.',
      'a11yStmtDone1':
          'تباين النص في الشاشات الرئيسية (الدخول، الرئيسية، قائمة المبادرات وبطاقة المبادرة، المساعدة) يُفحص بالاختبارات الآلية بأربع لغات.',
      'a11yStmtDone2':
          'العناصر القابلة للّمس في هذه الشاشات لا تقل عن 48 × 48 بكسلًا منطقيًا ولها تسمية نصية (يُفحص بالاختبارات الآلية).',
      'a11yStmtDone3':
          'الواجهة بأربع لغات (الروسية والإنجليزية والعبرية والعربية)؛ وتُختار اللغة من الإعدادات. العبرية والعربية تُقرآن من اليمين إلى اليسار والأسهم معكوسة.',
      'a11yStmtDone4':
          'عناوين الشاشات تنتقل إلى سطر ثانٍ ولا تُقطع، وتسميات القائمة السفلية تتسع عند عرض 360 بكسلًا منطقيًا (يُفحص بالاختبارات الآلية).',
      'brandTagline': 'صوتك. مدينتك.',
      'signIn': 'تسجيل الدخول',
      'signUp': 'إنشاء حساب',
      'email': 'البريد الإلكتروني',
      'password': 'كلمة المرور',
      'forgotPassword': 'نسيت كلمة المرور',
      'forgotPasswordHelp':
          'أدخل بريدك الإلكتروني وسنرسل لك رابطًا لإعادة تعيين كلمة المرور.',
      'sendResetLink': 'إرسال رابط الاستعادة',
      'resetLinkSentNotice':
          'في النسخة التجريبية لا تُرسل رسالة. في النسخة الكاملة سيصلك الرابط على بريدك الإلكتروني.',
      'logout': 'تسجيل الخروج',
      'homeTitle': 'الرئيسية',
      'petitions': 'المبادرات',
      'myPetitions': 'مبادراتي',
      'createPetition': 'إنشاء مبادرة',
      'tabCreate': 'إنشاء',
      'tabMyRequests': 'طلباتي',
      'tabProfile': 'حسابي',
      'settingsTitle': 'الإعدادات',
      'profileBadgeVerified': 'مقيم موثّق',
      'profileBadgeIncomplete': 'التحقق غير مكتمل',
      'profileStatSupported': 'دعمتُ',
      'profileStatCreated': 'أنشأتُ',
      'profileStatRequests': 'الطلبات',
      'profileNeedPhone': 'أكّد رقم هاتفك لتتمكن من دعم المبادرات.',
      'profileNeedKyc': 'أكمل التحقق من الهوية لتتمكن من دعم المبادرات.',
      'profileNoNotifications': 'لا توجد إشعارات بعد',
      'requestsFilterViolations': 'مخالفات',
      'requestsEmptyAll': 'لم تنشئ أي شيء بعد.',
      'filterSupported': 'دعمتُها',
      'petitionsEmptySupported': 'لم تدعم أي مبادرة بعد.',
      'petitionsBrowse': 'تصفّح المبادرات',
      'requestsEmptyReports': 'لا توجد شكاوى أو بلاغات مخالفات بعد.',
      'myRequestsTitle': 'طلباتي',
      'homeGreeting': 'مرحباً!',
      'homeSearchHint': 'ابحث عن مبادرة',
      'homeRecommended': 'موصى بها لك',
      'homeSeeAll': 'الكل',
      'homeNoRecommended': 'لا توجد مبادرات منشورة بعد.',
      'homeQuickActions': 'إجراءات سريعة',
      'petitionNumber': 'رقم {number}',
      'daysLeftOne': 'تبقّى يوم واحد',
      'daysLeftTwo': 'تبقّى يومان',
      'daysLeftFew': 'تبقّت {n} أيام',
      'daysLeftMany': 'تبقّى {n} يومًا',
      'collectionEnded': 'انتهى جمع التوقيعات',
      'lastDayToSign': 'اليوم الأخير لجمع التوقيعات',
      'statusDetailsLink': 'المزيد عن الحالة',
      'petitionSupportAction': 'دعم المبادرة',
      'petitionSupportedLabel': 'لقد دعمت المبادرة',
      'petitionNeedPhone': 'لدعم المبادرة، أكّد رقم هاتفك.',
      'petitionNeedKyc': 'لدعم المبادرة، أكمل التحقق من الهوية.',
      'petitionOnModeration':
          'المبادرة قيد المراجعة، وسيُفتح التوقيع بعد نشرها.',
      'petitionDraftNote': 'المسودة ظاهرة لك وحدك.',
      'petitionMunicipalNote': 'اكتمل جمع التوقيعات. البلدية تُعدّ ردّها.',
      'petitionOfficialResponseTitle': 'ردّ البلدية',
      'petitionRejectionTitle': 'سبب الرفض',
      'petitionModeratorNoteTitle': 'ملاحظة المشرف',
      'petitionStatusTitle': 'حالة المبادرة',
      'stepSubmit': 'التقديم',
      'stepModeration': 'المراجعة',
      'stepCollect': 'جمع التوقيعات',
      'stepReview': 'نظر البلدية',
      'stepAnswer': 'الرد',
      'stepOf': 'الخطوة {n} من {total}',
      'wizStep1': 'المعلومات الأساسية',
      'wizStep2': 'الموقع',
      'wizStep3': 'الصور والملفات',
      'wizStep4': 'المراجعة',
      'wizTitleLabel': 'عنوان المبادرة',
      'wizCategoryLabel': 'الفئة',
      'wizCategoryPick': 'اختر الفئة',
      'wizSummaryLabel': 'وصف المبادرة',
      'wizDistrictLabel': 'الحي',
      'wizDistrictPick': 'اختر الحي',
      'wizAddressLabel': 'العنوان أو معلم (اختياري)',
      'wizAddressRequiredLabel': 'العنوان أو معلم',
      'wizErrAddress': 'لم يتم إدخال عنوان المكان',
      'wizGeoOutside': 'الموقع خارج المدينة. أدخل العنوان أو المعلم يدويًا.',
      'wizToReview': 'إلى المراجعة',
      'petitionAttachmentMaxReached': 'تمت إضافة الحد الأقصى: {max}',
      'wizCoverHint': 'ستكون الصورة الأولى هي الغلاف.',
      'wizNext': 'التالي',
      'wizBack': 'رجوع',
      'wizSubmit': 'إرسال للمراجعة',
      'wizEdit': 'تعديل',
      'wizWhatNext': 'ما يحدث بعد ذلك: المراجعة، ثم النشر، ثم جمع التوقيعات.',
      'wizErrTitle': 'لم يتم إدخال العنوان',
      'wizErrCategory': 'لم يتم اختيار الفئة',
      'wizErrSummary': 'لم يتم إدخال الوصف',
      'wizErrDistrict': 'لم يتم اختيار الحي',
      'wizDraftTitle': 'حفظ كمسودة؟',
      'wizDraftBody': 'بدأت بتعبئة المبادرة. احفظ مسودة لتتابع لاحقًا.',
      'wizDraftSave': 'حفظ المسودة',
      'wizDraftDelete': 'حذف',
      'wizDraftContinue': 'متابعة',
      'wizDraftSaved': 'تم حفظ المسودة.',
      'wizDraftDeleted': 'تم حذف المسودة.',
      'wizUntitled': 'بلا عنوان',
      'draftCreatedOn': 'مسودة بتاريخ {date}',
      'wizSubmitted': 'أُرسلت المبادرة للمراجعة.',
      'wizNoFiles': 'لم تُضف ملفات.',
      'wizNoAddress': 'لم يُذكر عنوان.',
      'stepDone': 'مكتملة',
      'stepCurrent': 'الخطوة الحالية',
      'stepFuture': 'لم تبدأ بعد',
      'statusTextDraftTitle': 'المسودة لم تُقدَّم بعد',
      'statusTextDraftBody':
          'أنت وحدك ترى المبادرة. أرسلها إلى المراجعة عندما تكون جاهزًا.',
      'statusTextModerationTitle': 'قيد المراجعة',
      'statusTextModerationBody':
          'تجري مراجعة مبادرتك للتأكد من توافقها مع قواعد المنصة. يستغرق ذلك عادة بضعة أيام. بعد النشر يبدأ جمع التوقيعات.',
      'statusTextPublishedTitle': 'جمع التوقيعات جارٍ',
      'statusTextPublishedBody':
          'نُشرت المبادرة ويمكن للسكان دعمها. عند جمع عدد كافٍ من التوقيعات ستنظر فيها البلدية.',
      'statusTextMunicipalTitle': 'قيد نظر البلدية',
      'statusTextMunicipalBody':
          'اكتمل جمع التوقيعات. تدرس البلدية المبادرة وتُعدّ ردّها.',
      'statusTextImplementedTitle': 'تم تنفيذ المبادرة',
      'statusTextImplementedBody':
          'اتخذت البلدية قرارًا ونفّذته. التفاصيل في ردّ البلدية على صفحة المبادرة.',
      'statusTextRejectedTitle': 'رُفضت المبادرة',
      'statusTextRejectedBody':
          'لم تتقدم المبادرة أكثر. السبب مذكور على صفحة المبادرة.',
      'signaturesOfGoal': '{count} من {goal} توقيع',
      'notificationsUnread': 'الإشعارات، {count} جديدة',
      'notificationsUnreadOne': 'الإشعارات، جديد واحد',
      'notificationsUnreadTwo': 'الإشعارات، جديدان',
      'notificationsUnreadMany': 'الإشعارات، {count} جديدًا',
      'categoryBlag': 'تحسين المدينة',
      'categoryTransport': 'النقل',
      'categoryEcology': 'البيئة',
      'createSheetTitle': 'ماذا تريد أن تنشئ؟',
      'createSheetPetition': 'مبادرة',
      'createSheetPetitionHint': 'اقترحوا تغييرًا في المدينة واجمعوا التواقيع',
      'createSheetComplaint': 'شكوى',
      'createSheetComplaintHint':
          'أبلغوا عن مشكلة: عمود إنارة معطل أو حفرة أو نفايات',
      'createSheetViolation': 'بلاغ عن مخالفة',
      'createSheetViolationHint':
          'أبلغوا عن مخالفة للقواعد، مثل سيارة على الرصيف',
      'myComplaints': 'شكاواي',
      'myViolationReports': 'بلاغاتي عن المخالفات',
      'petitionDetail': 'مبادرة',
      'petitionTitle': 'عنوان المبادرة',
      'petitionSummary': 'وصف مختصر',
      'petitionNotFound': 'لم يتم العثور على المبادرة.',
      'noPetitionsYet': 'لم تنشئ أي مبادرة بعد.',
      'statusPublished': 'منشور',
      'statusModerationReview': 'قيد المراجعة',
      'statusDraft': 'مسودة',
      'statusTriage': 'تم الاستلام',
      'statusInProgress': 'قيد المعالجة',
      'statusResolved': 'تمت المعالجة',
      'statusReviewRequired': 'يتطلب مراجعة',
      'statusDispatchTask': 'تم تحديد زيارة ميدانية',
      'statusRejected': 'مرفوض',
      'statusFieldInProgress': 'المفتش في الموقع',
      'statusValidated': 'تم تأكيد المخالفة',
      'statusMerged': 'دُمج مع بلاغ آخر',
      'signatureCountLabel': 'عدد التوقيعات',
      'betaSignaturePlaceholder':
          'يمكنك التوقيع على المبادرات بعد التحقق من الهوية.',
      'complaints': 'الشكاوى',
      'createComplaint': 'إنشاء شكوى',
      'complaintDetail': 'شكوى',
      'complaintTitle': 'عنوان الشكوى',
      'complaintDescription': 'وصف الشكوى',
      'complaintNotFound': 'لم يتم العثور على الشكوى.',
      'locationLabel': 'الموقع',
      'manualAddress': 'العنوان',
      'useCurrentLocation': 'استخدام الموقع الحالي',
      'captureLocationFailed': 'تعذر الحصول على الموقع. أدخل العنوان يدوياً.',
      'attachMedia': 'إرفاق وسائط',
      'takePhoto': 'التقاط صورة',
      'takeVideo': 'تسجيل فيديو',
      'pickFromGallery': 'اختيار من المعرض',
      'pickVideoFromGallery': 'اختيار فيديو من المعرض',
      'attachedMediaCount': 'الوسائط المرفقة',
      'videoLabel': 'فيديو',
      'confirmLocationTitle': 'تأكيد الموقع',
      'confirmLocationHelp': 'راجع معاينة الخريطة والعنوان قبل الإرسال.',
      'confirmLocationAction': 'تأكيد الموقع',
      'editLocationAction': 'تعديل الموقع',
      'geoCaptured': 'تم تحديد الموقع',
      'geoAccuracy': '{m} م',
      'geoMismatchDetected':
          'يبدو أن الموقع خارج حدود المدينة. يرجى إدخال العنوان يدويًا.',
      'manualAddressRequired': 'يرجى إدخال العنوان يدويًا.',
      'enforcement': 'الإبلاغ عن مخالفة',
      'createEnforcementReport': 'إنشاء بلاغ مخالفة',
      'enforcementReportDetail': 'بلاغ عن مخالفة',
      'enforcementReportNotFound': 'لم يتم العثور على بلاغ المخالفة.',
      'enforcementTitle': 'عنوان المخالفة',
      'enforcementDescription': 'وصف المخالفة',
      'reviewEvidence': 'مراجعة الأدلة',
      'submitReport': 'إرسال البلاغ',
      'trustLevelLabel': 'موثوقية البلاغ',
      'standardTrust': 'عادية',
      'lowGeoConfidence': 'تم تحديد الموقع بشكل غير دقيق',
      'locationMismatchToggle': 'قد لا يكون الموقع دقيقًا',
      'locationMismatchHelp':
          'فعّل هذا الخيار إذا كان الموقع المحدد قد يكون خاطئًا، وعندها ستُدخل العنوان يدويًا.',
      'manualAddressRequiredNotice':
          'يرجى إدخال العنوان يدويًا: قد لا يطابق موقع التصوير العنوان.',
      'profile': 'الملف الشخصي',
      'inbox': 'الإشعارات',
      'noNotificationsYet': 'لا توجد إشعارات بعد.',
      'language': 'اللغة',
      'accountInformation': 'معلومات الحساب',
      'notificationPreferences': 'تفضيلات الإشعارات',
      'emailNotifications': 'إشعارات البريد الإلكتروني',
      'pushNotifications': 'إشعارات على الهاتف',
      'mockModeNotice': 'هذه نسخة تجريبية: البيانات وهمية.',
      'onboardingNext': 'التالي',
      'onboardingGetStarted': 'ابدأ',
      'onboardingLanguagePrompt': 'اختر اللغة',
      'onboardingSlideWelcomeTitle': 'مرحباً بك',
      'onboardingSlideWelcomeBody':
          'مبادرات وشكاوى وبلاغات عن مخالفات — تواصل مباشر مع البلدية.',
      'onboardingSlidePetitionsTitle': 'مبادرات السكان',
      'onboardingSlidePetitionsBody':
          'تصفّح مبادرات جيرانك وتابع حالتها ووقّع على ما يهمك منها.',
      'onboardingSlideComplaintsTitle': 'شكاوى البلدية',
      'onboardingSlideComplaintsBody':
          'أبلغ عن مشكلات المدينة بالصور والعنوان الدقيق، وتابع معالجتها.',
      'onboardingSlideViolationsTitle': 'الإبلاغ عن مخالفات',
      'onboardingSlideViolationsBody':
          'شاهدت مخالفة؟ أرسل الصور إلى مفتشي البلدية.',
      'helpAndSupport': 'المساعدة والدعم',
      'aboutApp': 'حول التطبيق',
      'helpFaq': 'الأسئلة الشائعة',
      'aboutDescription':
          'يساعد G.E.S.H.E.R. السكان على معالجة شؤون المدينة مع البلدية: مبادرات وشكاوى وبلاغات عن مخالفات.',
      'emailRequired': 'البريد الإلكتروني مطلوب.',
      'emailInvalid': 'أدخل بريداً إلكترونياً صالحاً.',
      'passwordRequired': 'كلمة المرور مطلوبة.',
      'passwordTooShort': 'يجب أن تحتوي كلمة المرور على 8 أحرف على الأقل.',
      'emailVerificationPending':
          'ننتظر تأكيد بريدك الإلكتروني. بعض الإجراءات غير متاحة حتى ذلك الحين.',
      'loadErrorMessage': 'تعذر تحميل البيانات. حاول مرة أخرى.',
      'retryAction': 'إعادة المحاولة',
      'emptyComplaints': 'لا توجد شكاوى بعد.',
      'emptyEnforcementReports': 'لا توجد بلاغات مخالفات بعد.',
      'simulateLoadError': 'عرض خطأ في تحميل القائمة',
      'simulateLoadErrorHelp':
          'للعرض التجريبي: ما يحدث عند تعذّر تحميل القائمة.',
      'importMockSnapshot': 'تحميل البيانات التجريبية من ملف',
      'importMockSnapshotHelp':
          'اختر ملفًا محفوظًا في بوابة الموظفين لترى هنا المبادرات والشكاوى والبلاغات نفسها.',
      'importMockSnapshotSuccess': 'تم تحميل البيانات التجريبية.',
      'importMockSnapshotFailed':
          'تعذّر تحميل الملف. تأكد من أنه محفوظ في بوابة الموظفين من الإصدار نفسه.',
      'exportMockSnapshot': 'حفظ البيانات التجريبية في ملف',
      'exportMockSnapshotHelp':
          'احفظ المبادرات والشكاوى والبلاغات والإشعارات من هذا الهاتف في ملف.',
      'exportMockSnapshotSuccess': 'تم حفظ ملف البيانات التجريبية.',
      'exportMockSnapshotFailed': 'تعذّر حفظ الملف.',
      'phoneVerificationTitle': 'تأكيد الهاتف',
      'phoneVerificationHelp':
          'أكّد رقم هاتفك، فهذه أول خطوة للتوقيع على المبادرات.',
      'phoneNumberLabel': 'رقم الهاتف',
      'phoneRequired': 'رقم الهاتف مطلوب.',
      'phoneInvalid': 'أدخل رقم هاتف صالحاً.',
      'sendOtpAction': 'إرسال الرمز',
      'otpCodeLabel': 'رمز التحقق',
      'otpRequired': 'رمز التحقق مطلوب.',
      'otpInvalid': 'أدخل رمزاً مكوناً من 6 أرقام.',
      'otpSentNotice': 'أرسلنا إليك رمز التحقق.',
      'verifyPhoneAction': 'تأكيد الهاتف',
      'phoneVerifiedLabel': 'الهاتف المؤكد',
      'phoneVerifiedNotice': 'تم تأكيد رقم الهاتف.',
      'phoneMismatchError': 'رقم الهاتف لا يطابق طلب الرمز.',
      'mockOtpHint': 'تجريبي: رمز التحقق {code}',
      'secureVerificationTitle': 'توثيق الحساب',
      'verifyPhoneCta': 'تأكيد رقم الهاتف',
      'kycVerificationTitle': 'التحقق من الهوية',
      'kycVerificationHelp':
          'أكمل التحقق من هويتك لتتمكن من التوقيع على المبادرات.',
      'kycStatusLabel': 'حالة التحقق',
      'kycStatusNotStarted': 'لم يبدأ',
      'kycStatusPending': 'قيد المراجعة',
      'kycStatusApproved': 'موافق عليه',
      'kycStatusManualReview': 'قيد المراجعة من موظف',
      'kycStatusRejected': 'مرفوض',
      'phoneRequiredBeforeKyc': 'يجب تأكيد الهاتف قبل بدء التحقق من الهوية.',
      'kycDocumentStepTitle': 'التقاط المستند والصورة الشخصية',
      'documentNumberLabel': 'رقم الهوية',
      'documentNumberRequired': 'رقم المستند مطلوب.',
      'documentNumberInvalid': 'أدخل رقم مستند صالحاً.',
      'simulateDocumentCapture': 'تصوير الوثيقة (تجريبي)',
      'simulateSelfieCapture': 'التقاط صورة شخصية (تجريبي)',
      'submitKycAction': 'إرسال للتحقق',
      'kycApprovedHint': 'يمكنك التوقيع على المبادرات.',
      'kycCheckingHint': 'نتحقق من مستنداتك…',
      'kycApprovedNotice': 'تم التحقق من الهوية.',
      'startKycAction': 'بدء التحقق من الهوية',
      'phoneVerificationBanner':
          'أكّد رقم هاتفك لتتمكن من التوقيع على المبادرات.',
      'kycRequiredBanner':
          'بقيت خطوة واحدة: أكمل التحقق من الهوية لتتمكن من التوقيع على المبادرات.',
      'signPetitionAction': 'التوقيع على المبادرة',
      'petitionSignedNotice': 'لقد وقّعت على المبادرة.',
      'petitionSignedLabel': 'وقّعت على هذه المبادرة',
      'sharePetitionTitle': 'مشاركة المبادرة',
      'sharePetitionAction': 'مشاركة',
      'shareViaEmail': 'البريد الإلكتروني',
      'shareViaWhatsApp': 'WhatsApp',
      'shareViaTelegram': 'Telegram',
      'sharePetitionFailed': 'تعذر فتح تطبيق المشاركة.',
      'petitionQrTitle': 'رمز QR للمبادرة',
      'showPetitionQrAction': 'رمز QR',
      'copyPetitionLink': 'نسخ الرابط',
      'petitionLinkCopied': 'تم نسخ الرابط',
      'kycRequiredForAction': 'يتطلب هذا الإجراء التحقق من الهوية.',
      'secureSessionRequired': 'يرجى تأكيد رقم هاتفك أولًا.',
      'sensitiveActionTitle': 'تأكيد الإجراء',
      'sensitiveActionMessage': 'أدخل رمز التحقق للمتابعة.',
      'confirmSensitiveAction': 'تأكيد الإجراء',
      'cancelAction': 'إلغاء',
      'searchPetitions': 'البحث في المبادرات',
      'filterAll': 'الكل',
      'filterPublished': 'منشورة',
      'filterInReview': 'قيد المراجعة',
      'filterDraft': 'مسودة',
      'noPetitionsMatch': 'لا توجد مبادرات تطابق بحثك.',
      'contactFeedbackTitle': 'اتصل بنا',
      'contactFeedbackIntro':
          'اكتب لفريق المشروع ما أعجبك وما يمكن تحسينه. في النسخة التجريبية تُحفظ الرسالة على هذا الهاتف فقط.',
      'contactNameLabel': 'الاسم',
      'contactEmailLabel': 'البريد الإلكتروني',
      'contactMessageLabel': 'الرسالة',
      'contactSubmit': 'إرسال',
      'contactSuccess': 'تم حفظ الرسالة على هذا الهاتف.',
      'contactMockNotice': 'في النسخة الكاملة ستصل الرسائل إلى فريق المشروع.',
      'contactNameRequired': 'أدخل الاسم.',
      'contactEmailRequired': 'أدخل البريد.',
      'contactMessageRequired': 'أدخل الرسالة.',
      'publicWebLabel': 'الموقع العام',
      'onboardingSlideWebTitle': 'الموقع العام',
      'onboardingSlideWebBody': 'تصفح المبادرات والأدلة على موقع G.E.S.H.E.R.',
      'onboardingOpenWebAction': 'فتح الموقع',
      'simulatePushAction': 'عرض إشعار تجريبي',
      'openNotificationAction': 'فتح',
      'petitionAttachmentsTitle': 'المرفقات',
      'petitionAttachmentsHelp':
          'أضف صوراً أو مستندات: PDF أو Word أو Excel (حتى 5 إجمالاً).',
      'attachPetitionFile': 'إرفاق ملف',
      'petitionAttachmentLimitReached': 'يمكنك إرفاق حتى 5 ملفات إجمالاً.',
      'petitionAttachmentTypeNotAllowed':
          'الصيغ المدعومة: الصور، PDF، Word، Excel.',
      'petitionAttachmentCountLabel': '{current} / {max} مرفقات',
      'petitionAttachmentPhotosLabel': 'صور',
      'petitionAttachmentDocumentsLabel': 'مستندات',
      'petitionAttachmentTypePdf': 'PDF',
      'petitionAttachmentTypeDoc': 'Word',
      'petitionAttachmentTypeExcel': 'Excel',
      'statusImplemented': 'تم التنفيذ',
      'statusMunicipalReview': 'قيد نظر البلدية',
      'demoModeTitle': 'الوضع التجريبي',
      'demoModeIntro':
          'أدوات للعرض التجريبي. لن يظهر هذا القسم في النسخة الكاملة.',
      'loginDemoHint':
          'نسخة تجريبية: يصلح أي بريد إلكتروني وكلمة مرور من 8 أحرف أو أكثر.',
      'snapshotVersionMismatch':
          'حُفظ الملف في الإصدار {snapshotVersion} بينما التطبيق في الإصدار {currentVersion}. احفظ البيانات التجريبية في البوابة من جديد.',
      'submittedOn': 'قُدِّمت في {date}',
      'appVersionLine':
          'الإصدار {version} (البناء {build}) · البيانات التجريبية {seed}',
      'demoRibbon': 'تجريبي',
      'statusNotStarted': 'لم يبدأ',
      'statusPending': 'قيد المراجعة',
      'statusManualReview': 'يراجعه موظف',
      'statusApproved': 'تم التحقق',
      'statusInvalid': 'لم يتم التأكيد',
      'statusSubmitted': 'تم الإرسال',
      'requestSubmittedOn': 'تاريخ التقديم: {date}',
      'statusHint_submitted': 'تم الإرسال. بانتظار مراجعة أحد الموظفين.',
      'statusHint_triage': 'تم الاستلام. يحدّد الموظفون من سيتولى المعالجة.',
      'statusHint_review_required':
          'قيد المراجعة لدى أحد الموظفين: يلزم توضيح المكان أو البيانات.',
      'statusHint_dispatch_task': 'تم تحديد زيارة مفتش للتحقق.',
      'statusHint_field_in_progress': 'المفتش في الموقع ويتحقق.',
      'statusHint_in_progress': 'قيد المعالجة ولم يُتخذ قرار بعد.',
      'statusHint_resolved': 'تمت معالجة الموضوع.',
      'statusHint_validated': 'تم تأكيد المخالفة.',
      'statusHint_validated_warning': 'تم تأكيد المخالفة وتوجيه إنذار للمخالف.',
      'statusHint_validated_fine': 'تم تأكيد المخالفة وتحرير غرامة.',
      'statusHint_validated_no_action': 'انتهى الفحص ولا حاجة لأي إجراء.',
      'statusHint_merged':
          'تم الدمج مع بلاغ آخر عن المكان نفسه وتجري المعالجة معًا.',
      'statusHint_rejected': 'تم الرفض.',
      'statusHint_invalid': 'لم تتأكد المخالفة.',
      'statusValidatedWarning': 'تم توجيه إنذار',
      'statusValidatedFine': 'تم فرض غرامة',
      'statusValidatedNoAction': 'أُغلق دون إجراء',
    },
  };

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
  String get a11yStmtDone4 => _text('a11yStmtDone4');

  String _text(String key) {
    final value =
        _localizedValues[locale.languageCode]?[key] ??
        _localizedValues['en']![key]!;
    return isolateBrand(value, locale.languageCode);
  }

  /// Like [_text], but null when there is no such string.
  String? _maybeText(String key) {
    final value =
        _localizedValues[locale.languageCode]?[key] ??
        _localizedValues['en']![key];
    return value == null ? null : isolateBrand(value, locale.languageCode);
  }

  String get brandTagline => _text('brandTagline');
  String get signIn => _text('signIn');
  String get signUp => _text('signUp');
  String get email => _text('email');
  String get password => _text('password');
  String get forgotPassword => _text('forgotPassword');
  String get forgotPasswordHelp => _text('forgotPasswordHelp');
  String get sendResetLink => _text('sendResetLink');
  String get resetLinkSentNotice => _text('resetLinkSentNotice');
  String get logout => _text('logout');
  String get homeTitle => _text('homeTitle');
  String get petitions => _text('petitions');
  String get myPetitions => _text('myPetitions');
  String get createPetition => _text('createPetition');
  String get tabCreate => _text('tabCreate');
  String get tabMyRequests => _text('tabMyRequests');
  String get tabProfile => _text('tabProfile');
  String get homeGreeting => _text('homeGreeting');
  String get homeSearchHint => _text('homeSearchHint');
  String get homeRecommended => _text('homeRecommended');
  String get homeSeeAll => _text('homeSeeAll');
  String get homeNoRecommended => _text('homeNoRecommended');
  String get homeQuickActions => _text('homeQuickActions');
  String get collectionEnded => _text('collectionEnded');
  String get lastDayToSign => _text('lastDayToSign');
  String get statusDetailsLink => _text('statusDetailsLink');
  String get petitionSupportAction => _text('petitionSupportAction');
  String get petitionSupportedLabel => _text('petitionSupportedLabel');
  String get petitionNeedPhone => _text('petitionNeedPhone');
  String get petitionNeedKyc => _text('petitionNeedKyc');
  String get petitionOnModeration => _text('petitionOnModeration');
  String get petitionDraftNote => _text('petitionDraftNote');
  String get petitionMunicipalNote => _text('petitionMunicipalNote');
  String get petitionOfficialResponseTitle =>
      _text('petitionOfficialResponseTitle');
  String get petitionRejectionTitle => _text('petitionRejectionTitle');
  String get petitionModeratorNoteTitle => _text('petitionModeratorNoteTitle');
  String get petitionStatusTitle => _text('petitionStatusTitle');
  String get stepSubmit => _text('stepSubmit');
  String get stepModeration => _text('stepModeration');
  String get stepCollect => _text('stepCollect');
  String get stepReview => _text('stepReview');
  String get stepAnswer => _text('stepAnswer');
  String get stepDone => _text('stepDone');
  String get stepCurrent => _text('stepCurrent');
  String get stepFuture => _text('stepFuture');
  String get statusTextDraftTitle => _text('statusTextDraftTitle');
  String get statusTextDraftBody => _text('statusTextDraftBody');
  String get statusTextModerationTitle => _text('statusTextModerationTitle');
  String get statusTextModerationBody => _text('statusTextModerationBody');
  String get statusTextPublishedTitle => _text('statusTextPublishedTitle');
  String get statusTextPublishedBody => _text('statusTextPublishedBody');
  String get statusTextMunicipalTitle => _text('statusTextMunicipalTitle');
  String get statusTextMunicipalBody => _text('statusTextMunicipalBody');
  String get statusTextImplementedTitle => _text('statusTextImplementedTitle');
  String get statusTextImplementedBody => _text('statusTextImplementedBody');
  String get statusTextRejectedTitle => _text('statusTextRejectedTitle');
  String get statusTextRejectedBody => _text('statusTextRejectedBody');
  String petitionNumber(String number) =>
      _text('petitionNumber').replaceAll('{number}', ltrIsolate(number));

  String get wizStep1 => _text('wizStep1');
  String get wizStep2 => _text('wizStep2');
  String get wizStep3 => _text('wizStep3');
  String get wizStep4 => _text('wizStep4');
  String get wizTitleLabel => _text('wizTitleLabel');
  String get wizCategoryLabel => _text('wizCategoryLabel');
  String get wizCategoryPick => _text('wizCategoryPick');
  String get wizSummaryLabel => _text('wizSummaryLabel');
  String get wizDistrictLabel => _text('wizDistrictLabel');
  String get wizDistrictPick => _text('wizDistrictPick');
  String get wizAddressLabel => _text('wizAddressLabel');
  String get wizAddressRequiredLabel => _text('wizAddressRequiredLabel');
  String get wizErrAddress => _text('wizErrAddress');
  String get wizGeoOutside => _text('wizGeoOutside');
  String get wizToReview => _text('wizToReview');
  String petitionAttachmentMaxReached(int max) => _text(
    'petitionAttachmentMaxReached',
  ).replaceAll('{max}', ltrIsolate('$max'));
  String get wizCoverHint => _text('wizCoverHint');
  String get wizNext => _text('wizNext');
  String get wizBack => _text('wizBack');
  String get wizSubmit => _text('wizSubmit');
  String get wizEdit => _text('wizEdit');
  String get wizWhatNext => _text('wizWhatNext');
  String get wizErrTitle => _text('wizErrTitle');
  String get wizErrCategory => _text('wizErrCategory');
  String get wizErrSummary => _text('wizErrSummary');
  String get wizErrDistrict => _text('wizErrDistrict');
  String get wizDraftTitle => _text('wizDraftTitle');
  String get wizDraftBody => _text('wizDraftBody');
  String get wizDraftSave => _text('wizDraftSave');
  String get wizDraftDelete => _text('wizDraftDelete');
  String get wizDraftContinue => _text('wizDraftContinue');
  String get wizDraftSaved => _text('wizDraftSaved');
  String get wizDraftDeleted => _text('wizDraftDeleted');
  String get wizUntitled => _text('wizUntitled');
  String draftCreatedOn(String date) =>
      _text('draftCreatedOn').replaceAll('{date}', ltrIsolate(date));
  String get wizSubmitted => _text('wizSubmitted');
  String get wizNoFiles => _text('wizNoFiles');
  String get wizNoAddress => _text('wizNoAddress');

  String stepOf(int n, int total) =>
      _text('stepOf').replaceAll('{n}', '$n').replaceAll('{total}', '$total');

  /// "N days left" in the right plural form of the language (ru, he, ar differ).
  String daysLeft(int n) {
    final key = switch (locale.languageCode) {
      'ru' =>
        n % 10 == 1 && n % 100 != 11
            ? 'daysLeftOne'
            : (n % 10 >= 2 && n % 10 <= 4 && (n % 100 < 12 || n % 100 > 14))
            ? 'daysLeftFew'
            : 'daysLeftMany',
      'he' =>
        n == 1 ? 'daysLeftOne' : (n == 2 ? 'daysLeftTwo' : 'daysLeftMany'),
      'ar' =>
        n == 1
            ? 'daysLeftOne'
            : n == 2
            ? 'daysLeftTwo'
            : (n % 100 >= 3 && n % 100 <= 10) || n == 0
            ? 'daysLeftFew'
            : 'daysLeftMany',
      _ => n == 1 ? 'daysLeftOne' : 'daysLeftMany',
    };
    return _text(key).replaceAll('{n}', '$n');
  }

  String signaturesOfGoal(int count, int goal) => _text(
    'signaturesOfGoal',
  ).replaceAll('{count}', '$count').replaceAll('{goal}', '$goal');

  /// Accessible name of the bell: the number of unread notifications.
  String notificationsUnreadLabel(int count) {
    // he: "1 חדשה" (singular), 2+ "חדשות"; ar: 1, 2, 3-10, 11+ differ.
    final key = switch (locale.languageCode) {
      'he' => count == 1 ? 'notificationsUnreadOne' : 'notificationsUnread',
      'ar' =>
        count == 1
            ? 'notificationsUnreadOne'
            : count == 2
            ? 'notificationsUnreadTwo'
            : (count % 100 >= 3 && count % 100 <= 10)
            ? 'notificationsUnread'
            : 'notificationsUnreadMany',
      _ => 'notificationsUnread',
    };
    return _text(
      key,
    ).replaceAll('{count}', '$count').replaceAll('{new}', _russianNew(count));
  }

  /// "новое" after 1, 21, 31... (not 11), otherwise "новых".
  static String _russianNew(int n) =>
      n % 10 == 1 && n % 100 != 11 ? 'новое' : 'новых';

  /// Category label by seed key; the wording is the public site's.
  String localizedCategory(String? key) {
    switch (key) {
      case 'blagoustroystvo':
        return _text('categoryBlag');
      case 'transport':
        return _text('categoryTransport');
      case 'ecology':
        return _text('categoryEcology');
      default:
        return '';
    }
  }

  String get myRequestsTitle => _text('myRequestsTitle');
  String get requestsEmptyReports => _text('requestsEmptyReports');
  String get settingsTitle => _text('settingsTitle');
  String get profileBadgeVerified => _text('profileBadgeVerified');
  String get profileBadgeIncomplete => _text('profileBadgeIncomplete');
  String get profileStatSupported => _text('profileStatSupported');
  String get profileStatCreated => _text('profileStatCreated');
  String get profileStatRequests => _text('profileStatRequests');
  String get profileNeedPhone => _text('profileNeedPhone');
  String get profileNeedKyc => _text('profileNeedKyc');
  String get profileNoNotifications => _text('profileNoNotifications');
  String get requestsFilterViolations => _text('requestsFilterViolations');
  String get requestsEmptyAll => _text('requestsEmptyAll');
  String get filterSupported => _text('filterSupported');
  String get petitionsEmptySupported => _text('petitionsEmptySupported');
  String get petitionsBrowse => _text('petitionsBrowse');
  String get createSheetTitle => _text('createSheetTitle');
  String get createSheetPetition => _text('createSheetPetition');
  String get createSheetPetitionHint => _text('createSheetPetitionHint');
  String get createSheetComplaint => _text('createSheetComplaint');
  String get createSheetComplaintHint => _text('createSheetComplaintHint');
  String get createSheetViolation => _text('createSheetViolation');
  String get createSheetViolationHint => _text('createSheetViolationHint');
  String get myComplaints => _text('myComplaints');
  String get myViolationReports => _text('myViolationReports');
  String get petitionDetail => _text('petitionDetail');
  String get petitionTitle => _text('petitionTitle');
  String get petitionSummary => _text('petitionSummary');
  String get petitionNotFound => _text('petitionNotFound');
  String get noPetitionsYet => _text('noPetitionsYet');
  String get statusPublished => _text('statusPublished');
  String get statusModerationReview => _text('statusModerationReview');
  String get statusDraft => _text('statusDraft');
  String get statusTriage => _text('statusTriage');
  String get statusInProgress => _text('statusInProgress');
  String get statusResolved => _text('statusResolved');
  String get statusReviewRequired => _text('statusReviewRequired');
  String get statusDispatchTask => _text('statusDispatchTask');
  String get statusRejected => _text('statusRejected');
  String get statusFieldInProgress => _text('statusFieldInProgress');
  String get statusValidated => _text('statusValidated');
  String get statusMerged => _text('statusMerged');

  /// Localized label for mock seed status codes (`published`, `draft`, …).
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

  String localizedStatus(String raw) {
    switch (raw.toLowerCase().trim()) {
      case 'published':
        return statusPublished;
      case 'implemented':
        return statusImplemented;
      case 'municipal_review':
        return statusMunicipalReview;
      case 'moderation_review':
        return statusModerationReview;
      case 'draft':
        return statusDraft;
      case 'triage':
        return statusTriage;
      case 'in_progress':
        return statusInProgress;
      case 'resolved':
        return statusResolved;
      case 'review_required':
        return statusReviewRequired;
      case 'dispatch_task':
        return statusDispatchTask;
      case 'rejected':
        return statusRejected;
      case 'field_in_progress':
        return statusFieldInProgress;
      case 'validated':
        return statusValidated;
      case 'merged':
      case 'merged_with_existing_case':
        return statusMerged;
      case 'invalid':
        return _text('statusInvalid');
      case 'validated_warning':
        return _text('statusValidatedWarning');
      case 'validated_fine':
        return _text('statusValidatedFine');
      case 'validated_no_action':
        return _text('statusValidatedNoAction');
      // Identity verification (KycStatus).
      case 'not_started':
        return _text('statusNotStarted');
      case 'pending':
        return _text('statusPending');
      case 'manual_review':
        return _text('statusManualReview');
      case 'approved':
        return _text('statusApproved');
      case 'submitted':
      case 'submitted_with_media':
        return _text('statusSubmitted');
      default:
        debugPrint('AppLocalizations: no label for status "$raw"');
        return unknownStatusLabel;
    }
  }

  /// One plain sentence on what the current status of a complaint or a
  /// violation report means; null for a status without a sentence.
  String? statusHint(String raw) {
    var key = raw.toLowerCase().trim();
    if (key == 'merged_with_existing_case') key = 'merged';
    if (key == 'submitted_with_media') key = 'submitted';
    final text = _maybeText('statusHint_$key');
    return text;
  }

  String get signatureCountLabel => _text('signatureCountLabel');
  String get betaSignaturePlaceholder => _text('betaSignaturePlaceholder');
  String get complaints => _text('complaints');
  String get createComplaint => _text('createComplaint');
  String get complaintDetail => _text('complaintDetail');
  String get complaintTitle => _text('complaintTitle');
  String get complaintDescription => _text('complaintDescription');
  String get complaintNotFound => _text('complaintNotFound');
  String get locationLabel => _text('locationLabel');
  String get manualAddress => _text('manualAddress');
  String get useCurrentLocation => _text('useCurrentLocation');
  String get captureLocationFailed => _text('captureLocationFailed');
  String get attachMedia => _text('attachMedia');
  String get takePhoto => _text('takePhoto');
  String get takeVideo => _text('takeVideo');
  String get pickFromGallery => _text('pickFromGallery');
  String get pickVideoFromGallery => _text('pickVideoFromGallery');
  String get attachedMediaCount => _text('attachedMediaCount');
  String get videoLabel => _text('videoLabel');
  String get confirmLocationTitle => _text('confirmLocationTitle');
  String get confirmLocationHelp => _text('confirmLocationHelp');
  String get confirmLocationAction => _text('confirmLocationAction');
  String get editLocationAction => _text('editLocationAction');
  String get geoCaptured => _text('geoCaptured');
  String geoAccuracy(int meters) =>
      _text('geoAccuracy').replaceAll('{m}', ltrIsolate('±$meters'));
  String get geoMismatchDetected => _text('geoMismatchDetected');
  String get manualAddressRequired => _text('manualAddressRequired');
  String get enforcement => _text('enforcement');
  String get createEnforcementReport => _text('createEnforcementReport');
  String get enforcementReportDetail => _text('enforcementReportDetail');
  String get enforcementReportNotFound => _text('enforcementReportNotFound');
  String get enforcementTitle => _text('enforcementTitle');
  String get enforcementDescription => _text('enforcementDescription');
  String get reviewEvidence => _text('reviewEvidence');
  String get submitReport => _text('submitReport');
  String get trustLevelLabel => _text('trustLevelLabel');
  String get standardTrust => _text('standardTrust');
  String get lowGeoConfidence => _text('lowGeoConfidence');

  /// The report reliability in plain words. The stored code stays as it is for
  /// the inspector; the resident never sees it. Unknown codes read as standard.
  String trustLabelText(String code) =>
      code == 'low_geo_confidence' ? lowGeoConfidence : standardTrust;
  String get locationMismatchToggle => _text('locationMismatchToggle');
  String get locationMismatchHelp => _text('locationMismatchHelp');
  String get manualAddressRequiredNotice =>
      _text('manualAddressRequiredNotice');
  String get profile => _text('profile');
  String get inbox => _text('inbox');
  String get noNotificationsYet => _text('noNotificationsYet');
  String get language => _text('language');
  String get accountInformation => _text('accountInformation');
  String get notificationPreferences => _text('notificationPreferences');
  String get emailNotifications => _text('emailNotifications');
  String get pushNotifications => _text('pushNotifications');
  String get mockModeNotice => _text('mockModeNotice');
  String get onboardingNext => _text('onboardingNext');
  String get onboardingGetStarted => _text('onboardingGetStarted');
  String get onboardingLanguagePrompt => _text('onboardingLanguagePrompt');
  String get onboardingSlideWelcomeTitle =>
      _text('onboardingSlideWelcomeTitle');
  String get onboardingSlideWelcomeBody => _text('onboardingSlideWelcomeBody');
  String get onboardingSlidePetitionsTitle =>
      _text('onboardingSlidePetitionsTitle');
  String get onboardingSlidePetitionsBody =>
      _text('onboardingSlidePetitionsBody');
  String get onboardingSlideComplaintsTitle =>
      _text('onboardingSlideComplaintsTitle');
  String get onboardingSlideComplaintsBody =>
      _text('onboardingSlideComplaintsBody');
  String get onboardingSlideViolationsTitle =>
      _text('onboardingSlideViolationsTitle');
  String get onboardingSlideViolationsBody =>
      _text('onboardingSlideViolationsBody');
  String get helpAndSupport => _text('helpAndSupport');
  String get aboutApp => _text('aboutApp');
  String get helpFaq => _text('helpFaq');
  String get aboutDescription => _text('aboutDescription');
  String get emailRequired => _text('emailRequired');
  String get emailInvalid => _text('emailInvalid');
  String get passwordRequired => _text('passwordRequired');
  String get passwordTooShort => _text('passwordTooShort');
  String get emailVerificationPending => _text('emailVerificationPending');
  String get loadErrorMessage => _text('loadErrorMessage');
  String get retryAction => _text('retryAction');
  String get emptyComplaints => _text('emptyComplaints');
  String get emptyEnforcementReports => _text('emptyEnforcementReports');
  String get simulateLoadError => _text('simulateLoadError');
  String get simulateLoadErrorHelp => _text('simulateLoadErrorHelp');
  String get importMockSnapshot => _text('importMockSnapshot');
  String get importMockSnapshotHelp => _text('importMockSnapshotHelp');
  String get importMockSnapshotSuccess => _text('importMockSnapshotSuccess');
  String get importMockSnapshotFailed => _text('importMockSnapshotFailed');
  String get exportMockSnapshot => _text('exportMockSnapshot');
  String get exportMockSnapshotHelp => _text('exportMockSnapshotHelp');
  String get exportMockSnapshotSuccess => _text('exportMockSnapshotSuccess');
  String get exportMockSnapshotFailed => _text('exportMockSnapshotFailed');
  String get phoneVerificationTitle => _text('phoneVerificationTitle');
  String get phoneVerificationHelp => _text('phoneVerificationHelp');
  String get phoneNumberLabel => _text('phoneNumberLabel');
  String get phoneRequired => _text('phoneRequired');
  String get phoneInvalid => _text('phoneInvalid');
  String get sendOtpAction => _text('sendOtpAction');
  String get otpCodeLabel => _text('otpCodeLabel');
  String get otpRequired => _text('otpRequired');
  String get otpInvalid => _text('otpInvalid');
  String get otpSentNotice => _text('otpSentNotice');
  String get verifyPhoneAction => _text('verifyPhoneAction');
  String get phoneVerifiedLabel => _text('phoneVerifiedLabel');
  String get phoneVerifiedNotice => _text('phoneVerifiedNotice');
  String get phoneMismatchError => _text('phoneMismatchError');
  String get statusImplemented => _text('statusImplemented');
  String get statusMunicipalReview => _text('statusMunicipalReview');
  String get demoModeTitle => _text('demoModeTitle');
  String get demoModeIntro => _text('demoModeIntro');
  String get loginDemoHint => _text('loginDemoHint');

  String snapshotVersionMismatch(
    String snapshotVersion,
    String currentVersion,
  ) => _text('snapshotVersionMismatch')
      .replaceAll('{snapshotVersion}', ltrIsolate(snapshotVersion))
      .replaceAll('{currentVersion}', ltrIsolate(currentVersion));

  /// "Подано 12.05.2024" — the date is isolated so it keeps its order in RTL.
  String requestSubmittedOn(String date) =>
      _text('requestSubmittedOn').replaceAll('{date}', ltrIsolate(date));
  String submittedOn(String date) =>
      _text('submittedOn').replaceAll('{date}', ltrIsolate(date));

  String mockOtpHint(String code) =>
      _text('mockOtpHint').replaceAll('{code}', code);

  String petitionAttachmentCount(int current, int max) => _text(
    'petitionAttachmentCountLabel',
  ).replaceAll('{current} / {max}', ltrIsolate('$current / $max'));
  String get secureVerificationTitle => _text('secureVerificationTitle');
  String get verifyPhoneCta => _text('verifyPhoneCta');
  String get kycVerificationTitle => _text('kycVerificationTitle');
  String get kycVerificationHelp => _text('kycVerificationHelp');
  String get kycStatusLabel => _text('kycStatusLabel');
  String get kycStatusNotStarted => _text('kycStatusNotStarted');
  String get kycStatusPending => _text('kycStatusPending');
  String get kycStatusApproved => _text('kycStatusApproved');
  String get kycStatusManualReview => _text('kycStatusManualReview');
  String get kycStatusRejected => _text('kycStatusRejected');
  String get phoneRequiredBeforeKyc => _text('phoneRequiredBeforeKyc');
  String get kycDocumentStepTitle => _text('kycDocumentStepTitle');
  String get documentNumberLabel => _text('documentNumberLabel');
  String get documentNumberRequired => _text('documentNumberRequired');
  String get documentNumberInvalid => _text('documentNumberInvalid');
  String get simulateDocumentCapture => _text('simulateDocumentCapture');
  String get simulateSelfieCapture => _text('simulateSelfieCapture');
  String get submitKycAction => _text('submitKycAction');
  String get kycApprovedNotice => _text('kycApprovedNotice');
  String get kycApprovedHint => _text('kycApprovedHint');
  String get kycCheckingHint => _text('kycCheckingHint');
  String get startKycAction => _text('startKycAction');
  String get phoneVerificationBanner => _text('phoneVerificationBanner');
  String get kycRequiredBanner => _text('kycRequiredBanner');
  String get signPetitionAction => _text('signPetitionAction');
  String get petitionSignedNotice => _text('petitionSignedNotice');
  String get petitionSignedLabel => _text('petitionSignedLabel');
  String get sharePetitionTitle => _text('sharePetitionTitle');
  String get sharePetitionAction => _text('sharePetitionAction');
  String get shareViaEmail => _text('shareViaEmail');
  String get shareViaWhatsApp => _text('shareViaWhatsApp');
  String get shareViaTelegram => _text('shareViaTelegram');
  String get sharePetitionFailed => _text('sharePetitionFailed');
  String get petitionQrTitle => _text('petitionQrTitle');
  String get showPetitionQrAction => _text('showPetitionQrAction');
  String get copyPetitionLink => _text('copyPetitionLink');
  String get petitionLinkCopied => _text('petitionLinkCopied');
  String get kycRequiredForAction => _text('kycRequiredForAction');
  String get secureSessionRequired => _text('secureSessionRequired');
  String get sensitiveActionTitle => _text('sensitiveActionTitle');
  String get sensitiveActionMessage => _text('sensitiveActionMessage');
  String get confirmSensitiveAction => _text('confirmSensitiveAction');
  String get cancelAction => _text('cancelAction');
  String get searchPetitions => _text('searchPetitions');
  String get filterAll => _text('filterAll');
  String get filterPublished => _text('filterPublished');
  String get filterInReview => _text('filterInReview');
  String get filterDraft => _text('filterDraft');
  String get noPetitionsMatch => _text('noPetitionsMatch');
  String get contactFeedbackTitle => _text('contactFeedbackTitle');
  String get contactFeedbackIntro => _text('contactFeedbackIntro');
  String get contactNameLabel => _text('contactNameLabel');
  String get contactEmailLabel => _text('contactEmailLabel');
  String get contactMessageLabel => _text('contactMessageLabel');
  String get contactSubmit => _text('contactSubmit');
  String get contactSuccess => _text('contactSuccess');
  String get contactMockNotice => _text('contactMockNotice');
  String get contactNameRequired => _text('contactNameRequired');
  String get contactEmailRequired => _text('contactEmailRequired');
  String get contactMessageRequired => _text('contactMessageRequired');
  String get publicWebLabel => _text('publicWebLabel');
  String get onboardingSlideWebTitle => _text('onboardingSlideWebTitle');
  String get onboardingSlideWebBody => _text('onboardingSlideWebBody');
  String get onboardingOpenWebAction => _text('onboardingOpenWebAction');
  String get simulatePushAction => _text('simulatePushAction');
  String get openNotificationAction => _text('openNotificationAction');
  String get petitionAttachmentsTitle => _text('petitionAttachmentsTitle');
  String get petitionAttachmentsHelp => _text('petitionAttachmentsHelp');
  String get attachPetitionFile => _text('attachPetitionFile');
  String get petitionAttachmentLimitReached =>
      _text('petitionAttachmentLimitReached');
  String get petitionAttachmentTypeNotAllowed =>
      _text('petitionAttachmentTypeNotAllowed');
  String get petitionAttachmentPhotosLabel =>
      _text('petitionAttachmentPhotosLabel');
  String get petitionAttachmentDocumentsLabel =>
      _text('petitionAttachmentDocumentsLabel');
  String get petitionAttachmentTypePdf => _text('petitionAttachmentTypePdf');
  String get petitionAttachmentTypeDoc => _text('petitionAttachmentTypeDoc');
  String get petitionAttachmentTypeExcel =>
      _text('petitionAttachmentTypeExcel');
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

/*
 * Text of the accessibility statement (accessibility.html), four languages.
 * Written for the demo: every claim below is covered by a test or was checked by hand (docs/web/before-real-launch.md).
 * Places that are still open are marked with PENDING_MARK in the text and listed in docs/web/before-real-launch.md.
 * Section shape: { title, items?: [...], paragraphs?: [...], fields?: [label, ...] }.
 * `fields` are rows whose value is not known yet and is shown as a prominent "to be confirmed" chip.
 */
const ACCESSIBILITY_CONTENT = {
  ru: {
    title: 'Заявление о доступности',
    pending: 'уточняется',
    intro:
      'Это демонстрационная версия сайта G.E.S.H.E.R. с вымышленными данными. Мы стремимся, чтобы сайтом могли пользоваться все, и ориентируемся на израильский стандарт № 5568, уровень AA (он основан на WCAG 2.0). Здесь описано, что уже сделано, как это проверяли и чего ещё нет.',
    notice:
      'Уточняется: контакты координатора доступности и способы связи. Их нужно заполнить до настоящего запуска.',
    sections: [
      {
        title: 'Что сделано на сайте',
        items: [
          'Вся работа с сайтом возможна с клавиатуры, фокус виден.',
          'Первой по клавише табуляции идёт ссылка «Перейти к содержимому».',
          'Контраст текста не ниже 4,5:1 (проверяется автотестами).',
          'Заголовки идут по уровням, у каждого раздела есть заголовок.',
          'У страницы задан язык и направление; иврит и арабский читаются справа налево.',
          'У значимых картинок есть описание, декоративные скрыты от экранных чтецов.',
          'Содержимое не прокручивается вбок начиная с ширины 320 пикселей.',
          'Страницу можно увеличить до 200% без потери содержимого.',
        ],
      },
      {
        title: 'Как проверяли',
        paragraphs: [
          'Автоматическая проверка специальными программами на всех страницах сайта на четырёх языках (русский, английский, иврит, арабский) и ручная проверка клавиатурой.',
        ],
      },
      {
        title: 'Известные ограничения',
        items: [
          'Это демонстрационная версия с вымышленными данными.',
          'Экранным чтецом сайт ещё не проверяли.',
          'Портал сотрудников в это заявление не входит. У приложений жителя и инспектора есть свои заявления внутри приложений.',
        ],
      },
      {
        title: 'Как сообщить о проблеме или попросить помощь',
        paragraphs: [
          'Если что-то на сайте недоступно, вы можете написать или позвонить нам, попросить исправить недоступное или получить информацию другим способом. Способы связи будут указаны до настоящего запуска.',
          'Форма на странице «Контакты» в демонстрационной версии ничего не отправляет, поэтому ответа мы не обещаем.',
        ],
        fields: ['Эл. почта', 'Телефон'],
      },
      {
        title: 'Координатор доступности',
        fields: ['Имя', 'Телефон', 'Эл. почта'],
      },
      { title: 'Дата обновления заявления', date: '2026-12-14' },
    ],
  },
  en: {
    title: 'Accessibility statement',
    pending: 'to be confirmed',
    intro:
      'This is a demo version of the G.E.S.H.E.R. website with made-up data. We want everyone to be able to use the site and follow the Israeli standard IS 5568, level AA (based on WCAG 2.0). This statement describes what is already done, how it was checked and what is still missing.',
    notice:
      'To be confirmed: the accessibility coordinator’s details and ways to get in touch. They must be filled in before the real launch.',
    sections: [
      {
        title: 'What is done on the site',
        items: [
          'The whole site works from the keyboard and the focus is visible.',
          'The first link you reach with the keyboard is “Skip to main content”.',
          'Text contrast is at least 4.5:1 (checked by automated tests).',
          'Headings follow the levels and every section has a heading.',
          'Each page sets its language and direction; Hebrew and Arabic read right to left.',
          'Meaningful pictures have a text description; decorative ones are hidden from screen readers.',
          'Nothing scrolls sideways from a width of 320 pixels.',
          'The page can be enlarged up to 200% without losing content.',
        ],
      },
      {
        title: 'How it was checked',
        paragraphs: [
          'Automated checks with accessibility checking tools on every page of the site in four languages (Russian, English, Hebrew, Arabic) and a manual keyboard check.',
        ],
      },
      {
        title: 'Known limitations',
        items: [
          'This is a demo version with made-up data.',
          'The site has not yet been checked with a screen reader.',
          'The staff portal is not covered by this statement. The resident app and the inspector app have their own statements inside the apps.',
        ],
      },
      {
        title: 'How to report a problem or ask for help',
        paragraphs: [
          'If something on the site is not accessible, you can write or call us, ask us to fix the inaccessible part, or ask for the information in another way. The contact details will be given before the real launch.',
          'The form on the Contact page sends nothing in the demo version, so we do not promise a reply.',
        ],
        fields: ['Email', 'Phone'],
      },
      {
        title: 'Accessibility coordinator',
        fields: ['Name', 'Phone', 'Email'],
      },
      { title: 'Date of this statement', date: '2026-12-14' },
    ],
  },
  he: {
    title: 'הצהרת נגישות',
    pending: 'להשלמה',
    intro:
      'זוהי גרסת הדגמה של אתר G.E.S.H.E.R. עם נתונים בדויים. אנו שואפים שכולם יוכלו להשתמש באתר, ופועלים לפי התקן הישראלי ת״י 5568, רמה AA (המבוסס על WCAG 2.0). כאן מתואר מה כבר נעשה, איך זה נבדק ומה עדיין חסר.',
    notice:
      'להשלמה: פרטי רכז הנגישות ודרכי הקשר. יש להשלים אותם לפני ההשקה האמיתית.',
    sections: [
      {
        title: 'מה נעשה באתר',
        items: [
          'אפשר להשתמש בכל האתר מהמקלדת, והמיקוד גלוי.',
          'הקישור הראשון בלחיצה על מקש הטאב הוא ״דלג לתוכן הראשי״.',
          'ניגודיות הטקסט היא לפחות 4.5:1 (נבדקת בבדיקות אוטומטיות).',
          'הכותרות מסודרות לפי רמות, ולכל פרק יש כותרת.',
          'בכל דף מוגדרים שפה וכיוון; עברית וערבית נקראות מימין לשמאל.',
          'לתמונות משמעותיות יש תיאור טקסטואלי, ותמונות דקורטיביות מוסתרות מקוראי מסך.',
          'אין גלילה אופקית מרוחב של 320 פיקסלים.',
          'אפשר להגדיל את הדף עד 200% בלי לאבד תוכן.',
        ],
      },
      {
        title: 'איך בדקנו',
        paragraphs: [
          'בדיקה אוטומטית בכלי בדיקת נגישות בכל דפי האתר בארבע שפות (רוסית, אנגלית, עברית וערבית) ובדיקה ידנית עם מקלדת.',
        ],
      },
      {
        title: 'מגבלות ידועות',
        items: [
          'זוהי גרסת הדגמה עם נתונים בדויים.',
          'האתר עדיין לא נבדק עם קורא מסך.',
          'פורטל העובדים אינו כלול בהצהרה זו. לאפליקציית התושבים ולאפליקציית הפקחים יש הצהרות משלהן בתוך האפליקציות.',
        ],
      },
      {
        title: 'דיווח על בעיית נגישות וקבלת עזרה',
        paragraphs: [
          'אם משהו באתר אינו נגיש, אפשר לפנות אלינו בכתב או בטלפון, לבקש לתקן את הרכיב הלא נגיש או לבקש את המידע בדרך אחרת. דרכי הקשר ייקבעו לפני ההשקה האמיתית.',
          'הטופס בדף ״יצירת קשר״ אינו שולח דבר בגרסת ההדגמה, ולכן איננו מבטיחים מענה.',
        ],
        fields: ['דוא״ל', 'טלפון'],
      },
      {
        title: 'רכז נגישות',
        fields: ['שם', 'טלפון', 'דוא״ל'],
      },
      { title: 'תאריך עדכון ההצהרה', date: '2026-12-14' },
    ],
  },
  ar: {
    title: 'بيان إمكانية الوصول',
    pending: 'قيد التحديد',
    intro:
      'هذه نسخة تجريبية من موقع G.E.S.H.E.R. ببيانات وهمية. نسعى لأن يتمكن الجميع من استخدام الموقع، ونعتمد المعيار الإسرائيلي رقم 5568 بمستوى AA (المبني على WCAG 2.0). يوضح هذا البيان ما أُنجز وكيف جرى الفحص وما ينقص بعد.',
    notice:
      'قيد التحديد: بيانات منسّق إمكانية الوصول ووسائل التواصل. يجب استكمالها قبل الإطلاق الفعلي.',
    sections: [
      {
        title: 'ما أُنجز في الموقع',
        items: [
          'يمكن استخدام الموقع كله بلوحة المفاتيح، والتركيز ظاهر.',
          'أول رابط عند الضغط على مفتاح التبويب هو «انتقل إلى المحتوى الرئيسي».',
          'تباين النص لا يقل عن 4.5:1 (يُفحص بالاختبارات الآلية).',
          'العناوين مرتبة حسب المستويات، ولكل قسم عنوان.',
          'لغة كل صفحة واتجاهها محدّدان؛ العبرية والعربية تُقرآن من اليمين إلى اليسار.',
          'للصور المهمة نص بديل، والصور الزخرفية مخفية عن قارئات الشاشة.',
          'لا يوجد تمرير أفقي ابتداءً من عرض 320 بكسل.',
          'يمكن تكبير الصفحة حتى 200% دون فقدان المحتوى.',
        ],
      },
      {
        title: 'كيف جرى الفحص',
        paragraphs: [
          'فحص آلي ببرامج متخصصة لجميع صفحات الموقع بأربع لغات (الروسية والإنجليزية والعبرية والعربية) وفحص يدوي بلوحة المفاتيح.',
        ],
      },
      {
        title: 'قيود معروفة',
        items: [
          'هذه نسخة تجريبية ببيانات وهمية.',
          'لم يُفحص الموقع بعد بقارئ شاشة.',
          'بوابة الموظفين غير مشمولة بهذا البيان. ولتطبيق السكان وتطبيق المفتشين بيانان خاصان داخل التطبيقين.',
        ],
      },
      {
        title: 'الإبلاغ عن مشكلة وطلب المساعدة',
        paragraphs: [
          'إذا تعذّر استخدام جزء من الموقع، يمكنك مراسلتنا أو الاتصال بنا، أو طلب إصلاح الجزء غير المتاح، أو طلب المعلومة بطريقة أخرى. ستُحدَّد وسائل التواصل قبل الإطلاق الفعلي.',
          'نموذج صفحة «اتصل بنا» لا يرسل شيئًا في النسخة التجريبية، ولذلك لا نعد بالرد.',
        ],
        fields: ['البريد الإلكتروني', 'الهاتف'],
      },
      {
        title: 'منسّق إمكانية الوصول',
        fields: ['الاسم', 'الهاتف', 'البريد الإلكتروني'],
      },
      { title: 'تاريخ تحديث البيان', date: '2026-12-14' },
    ],
  },
};

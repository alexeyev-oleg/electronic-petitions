const HOW_IT_WORKS_CONTENT = {
  ru: {
    title: 'Как это работает',
    intro:
      'G.E.S.H.E.R. объединяет три гражданских направления: инициативы, жалобы и сообщения о нарушениях. На сайте можно смотреть опубликованные инициативы, а действовать — в мобильном приложении.',
    flows: [
      {
        title: 'Инициативы',
        steps: [
          'Житель создаёт инициативу в приложении.',
          'Сотрудник мэрии проверяет и публикует её.',
          'Другие жители подписывают её после проверки личности.',
          'Мэрия публикует официальный ответ.',
        ],
      },
      {
        title: 'Жалобы',
        steps: [
          'Житель отправляет жалобу с фото и геолокацией.',
          'Оператор мэрии назначает ответственный отдел.',
          'Служба устраняет проблему.',
          'Статус обновляется в приложении.',
        ],
      },
      {
        title: 'Нарушения',
        steps: [
          'Житель сообщает о возможном нарушении.',
          'Инспектор проверяет сообщение и при необходимости выезжает на место.',
          'Руководитель инспекторов проверяет итог.',
          'Житель видит результат в приложении.',
        ],
      },
    ],
  },
  en: {
    title: 'How it works',
    intro:
      'G.E.S.H.E.R. brings together three civic services: initiatives, complaints and violation reports. You can browse published initiatives on the website and take action in the mobile app.',
    flows: [
      {
        title: 'Initiatives',
        steps: [
          'A resident creates an initiative in the app.',
          'A city staff member reviews and publishes it.',
          'Other residents sign it after an identity check.',
          'The municipality publishes an official response.',
        ],
      },
      {
        title: 'Complaints',
        steps: [
          'A resident submits a complaint with photo and location.',
          'A municipal operator assigns a department.',
          'The service team resolves the issue.',
          'Status updates appear in the app.',
        ],
      },
      {
        title: 'Violations',
        steps: [
          'A resident reports a possible violation.',
          'An inspector reviews the report and visits the site if needed.',
          'A senior inspector checks the result.',
          'The resident sees the result in the app.',
        ],
      },
    ],
  },
  he: {
    title: 'איך זה עובד',
    intro:
      'G.E.S.H.E.R. מאחדת שלושה שירותים אזרחיים: יוזמות, תלונות ודיווחים על הפרות. באתר אפשר לצפות ביוזמות שפורסמו, ולפעול — באפליקציה לנייד.',
    flows: [
      { title: 'יוזמות', steps: ['יצירת יוזמה באפליקציה', 'בדיקה ופרסום על ידי העירייה', 'חתימות תושבים לאחר אימות זהות', 'תגובת העירייה'] },
      { title: 'תלונות', steps: ['שליחת תלונה עם תמונה ומיקום', 'שיוך למחלקה', 'טיפול בשטח', 'עדכון סטטוס'] },
      { title: 'הפרות', steps: ['דיווח על הפרה', 'בדיקת הדיווח וביקור פקח בשטח', 'בדיקת התוצאה על ידי אחראי הפקחים', 'הצגת התוצאה לתושב'] },
    ],
  },
  ar: {
    title: 'كيف يعمل',
    intro:
      'تجمع G.E.S.H.E.R. ثلاث خدمات مدنية: المبادرات والشكاوى وبلاغات المخالفات. يمكنك تصفح المبادرات المنشورة على الموقع، والقيام بالإجراءات في تطبيق الهاتف.',
    flows: [
      { title: 'المبادرات', steps: ['إنشاء المبادرة في التطبيق', 'مراجعة ونشر من البلدية', 'توقيعات السكان بعد التحقق من الهوية', 'رد البلدية'] },
      { title: 'الشكاوى', steps: ['إرسال شكوى مع صورة وموقع', 'تحديد القسم المسؤول', 'المعالجة الميدانية', 'تحديث الحالة'] },
      { title: 'المخالفات', steps: ['الإبلاغ عن مخالفة', 'مراجعة البلاغ وزيارة المفتش للموقع', 'تدقيق النتيجة من مسؤول المفتشين', 'عرض النتيجة على الساكن'] },
    ],
  },
};

function getHowContent() {
  return HOW_IT_WORKS_CONTENT[getLocale()] || HOW_IT_WORKS_CONTENT.ru;
}

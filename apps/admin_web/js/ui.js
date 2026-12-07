function renderLogo(target, inverse = false) {
  const letters = ['G', 'E', 'S', 'H', 'E', 'R'];
  const className = inverse ? 'logo logo--inverse' : 'logo';
  target.innerHTML = letters
    .map((letter) => `<span class="logo__letter">${letter}</span><span class="logo__dot"></span>`)
    .join('');
}

/** Opening tag of a horizontally scrollable table wrapper: keyboard-focusable and named. */
function tableScrollOpen(label) {
  return `<div class="table-scroll" tabindex="0" role="region" aria-label="${label}">`;
}

// Chip colour comes from the status meaning (status-map.js, generated from shared/design/tokens.json).
function statusChipClass(status) {
  return `chip chip--${gesherStatusMeaning(status)}`;
}

// Result line of a form: colour is switched by the is-success / is-error classes.
function setMessageTone(el, tone) {
  el.classList.toggle('is-error', tone === 'error');
  el.classList.toggle('is-success', tone === 'success');
}

// Check mark of the selected filter chip (Rubik has no check glyph, so it is an icon).
const FILTER_CHECK_ICON =
  '<svg class="filter-chip__check" viewBox="0 0 16 16" aria-hidden="true" focusable="false"><path d="M3 8.5l3.2 3.2L13 4.8" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>';

const STATUS_LABELS = {
  en: {
    published: 'Published',
    moderation_review: 'Under review',
    draft: 'Draft',
    triage: 'Received',
    in_progress: 'In progress',
    resolved: 'Resolved',
    review_required: 'Needs review',
    dispatch_task: 'Field visit scheduled',
    rejected: 'Rejected',
    field_in_progress: 'Inspector on site',
    validated: 'Violation confirmed',
    merged: 'Merged with another report',
    implemented: 'Implemented',
    municipal_review: 'Municipal review',
  },
  ru: {
    published: 'Опубликовано',
    moderation_review: 'На проверке',
    draft: 'Черновик',
    triage: 'Принято',
    in_progress: 'В работе',
    resolved: 'Решено',
    review_required: 'Нужна проверка',
    dispatch_task: 'Назначен выезд',
    rejected: 'Отклонено',
    field_in_progress: 'Инспектор на месте',
    validated: 'Нарушение подтверждено',
    merged: 'Объединено с другим сообщением',
    implemented: 'Реализовано',
    municipal_review: 'Рассмотрение',
  },
  he: {
    published: 'פורסם',
    moderation_review: 'בבדיקה',
    draft: 'טיוטה',
    triage: 'התקבל',
    in_progress: 'בטיפול',
    resolved: 'טופל',
    review_required: 'דורש בדיקה',
    dispatch_task: 'נקבע ביקור בשטח',
    rejected: 'נדחה',
    field_in_progress: 'פקח בשטח',
    validated: 'ההפרה אושרה',
    merged: 'אוחד עם דיווח אחר',
    implemented: 'יושם',
    municipal_review: 'בבחינת העירייה',
  },
  ar: {
    published: 'منشور',
    moderation_review: 'قيد المراجعة',
    draft: 'مسودة',
    triage: 'تم الاستلام',
    in_progress: 'قيد المعالجة',
    resolved: 'تمت المعالجة',
    review_required: 'يتطلب مراجعة',
    dispatch_task: 'تم تحديد زيارة ميدانية',
    rejected: 'مرفوض',
    field_in_progress: 'المفتش في الموقع',
    validated: 'تم تأكيد المخالفة',
    merged: 'دُمج مع بلاغ آخر',
    implemented: 'تم التنفيذ',
    municipal_review: 'قيد نظر البلدية',
  },
};

function staffStatusLocale() {
  try {
    if (typeof GesherMockStore !== 'undefined' && GesherMockStore.getSettings) {
      const locale = GesherMockStore.getSettings()?.defaultLocale;
      if (locale && STATUS_LABELS[locale]) {
        return locale;
      }
    }
  } catch (_) {
    // Seed may not be loaded yet.
  }
  return 'ru';
}

function formatStatus(status) {
  const key = (status || '').toLowerCase().trim();
  const locale = staffStatusLocale();
  const labels = STATUS_LABELS[locale] || STATUS_LABELS.ru;
  if (labels[key]) {
    return labels[key];
  }
  return (status || '').replaceAll('_', ' ');
}

/**
 * Seed content is {ru, en, he, ar}; the portal UI is Russian, so resolve
 * ru -> en -> any. Plain strings are returned as is.
 */
function loc(value) {
  if (value == null) {
    return '';
  }
  if (typeof value === 'string') {
    return value;
  }
  return value.ru || value.en || Object.values(value).find(Boolean) || '';
}

/** ISO 8601 -> "12.05.2024". */
function formatDate(iso) {
  if (!iso) {
    return '';
  }
  const date = new Date(iso);
  if (Number.isNaN(date.getTime())) {
    return '';
  }
  return new Intl.DateTimeFormat('ru-RU', {
    day: '2-digit',
    month: '2-digit',
    year: 'numeric',
  }).format(date);
}

// Short prepositions and conjunctions (1-2 letters) are glued to the next word with U+00A0,
// so a caption never wraps with a dangling "о", "в", "на"... at the end of a line.
function glueShortWords(text) {
  return String(text).replace(/(?<=^|\s)([А-Яа-яЁёA-Za-z]{1,2})\s+/g, '$1\u00a0');
}

function renderQueueKpis(container, kpis, role) {
  const cards = [];

  if (['moderator', 'admin', 'supervisor', 'municipality_staff'].includes(role)) {
    cards.push(
      { value: kpis.petitionsModeration, label: 'Инициатив на проверке' },
      { value: kpis.petitionsDraft, label: 'Черновиков' },
    );
  }
  if (['operator', 'admin', 'supervisor'].includes(role)) {
    cards.push(
      { value: kpis.complaintsTriage, label: 'Новых жалоб' },
      { value: kpis.complaintsInProgress, label: 'Жалоб в работе' },
    );
  }
  if (['supervisor', 'admin'].includes(role)) {
    cards.push(
      { value: kpis.enforcementTriage, label: 'Новых сообщений о нарушениях' },
      { value: kpis.enforcementDispatch, label: 'Ждут выезда или проверки' },
    );
  }

  cards.push({ value: kpis.slaAttention, label: 'Требуют внимания' });

  container.innerHTML = `
    <div class="kpi-grid">
      ${cards
        .map(
          (card) => `
        <div class="kpi-card">
          <strong>${card.value}</strong>
          <span>${glueShortWords(card.label)}</span>
        </div>`,
        )
        .join('')}
    </div>
    <p class="kpi-meta">Демонстрационные данные</p>
  `;
}

function attachPrintButton(buttonId) {
  const button = document.getElementById(buttonId);
  if (!button) {
    return;
  }
  button.addEventListener('click', () => window.print());
}


import '../../../core/models/localized_text.dart';
import '../../../core/models/petition_attachment.dart';

/// Limits of the creation wizard (stage 4.4). The server contract
/// (docs/api/openapi.yaml, PetitionCreateRequest) sets none, so the title is
/// capped at 120 characters and the description at 1000 by the mockup.
const petitionTitleMaxLength = 120;
const petitionSummaryMaxLength = 1000;

/// Category keys offered by the wizard; wording in AppLocalizations.
const petitionCategoryKeys = ['blagoustroystvo', 'transport', 'ecology'];

/// Neighbourhoods offered by the wizard: those of the demo seed, per language.
const petitionDistricts = <LocalizedText>[
  LocalizedText({
    'ru': 'Хайфа, Кармель',
    'en': 'Haifa, Carmel',
    'he': 'חיפה, הכרמל',
    'ar': 'حيفا، الكرمل',
  }),
  LocalizedText({
    'ru': 'Хайфа, Нижний город',
    'en': 'Haifa, Lower City',
    'he': 'חיפה, העיר התחתית',
    'ar': 'حيفا، المدينة السفلى',
  }),
  LocalizedText({
    'ru': 'Хайфа, Бат-Галим',
    'en': 'Haifa, Bat Galim',
    'he': 'חיפה, בת גלים',
    'ar': 'حيفا، بات غاليم',
  }),
  LocalizedText({
    'ru': 'Хайфа, центр города',
    'en': 'Haifa, city centre',
    'he': 'חיפה, מרכז העיר',
    'ar': 'حيفا، وسط المدينة',
  }),
  LocalizedText({
    'ru': 'Хайфа, Неве-Шаанан',
    'en': "Haifa, Neve Sha'anan",
    'he': 'חיפה, נווה שאנן',
    'ar': 'حيفا، نوفي شعنان',
  }),
  LocalizedText({
    'ru': 'Хайфа, Адар',
    'en': 'Haifa, Hadar',
    'he': 'חיפה, הדר',
    'ar': 'حيفا، الهدار',
  }),
];

/// What the wizard collects. A draft may be incomplete; a submitted initiative
/// passes [isCompleteForSubmit].
class PetitionFormData {
  const PetitionFormData({
    this.title = '',
    this.summary = '',
    this.category,
    this.district,
    this.address = '',
    this.latitude,
    this.longitude,
    this.attachments = const [],
    this.step = 0,
  });

  final String title;
  final String summary;
  final String? category;
  final LocalizedText? district;
  final String address;
  final double? latitude;
  final double? longitude;
  final List<PetitionAttachment> attachments;

  /// The wizard step (0-3) a draft is reopened on.
  final int step;

  /// The first photo becomes the cover.
  String? get coverImage {
    for (final item in attachments) {
      if (item.isPhoto) {
        return item.path;
      }
    }
    return null;
  }

  bool get isEmpty =>
      title.trim().isEmpty &&
      summary.trim().isEmpty &&
      category == null &&
      district == null &&
      address.trim().isEmpty &&
      latitude == null &&
      attachments.isEmpty;

  static bool titleValid(String value) =>
      value.trim().isNotEmpty && value.trim().length <= petitionTitleMaxLength;

  static bool summaryValid(String value) =>
      value.trim().isNotEmpty &&
      value.trim().length <= petitionSummaryMaxLength;

  bool get basicValid =>
      titleValid(title) && category != null && summaryValid(summary);

  bool get isCompleteForSubmit => basicValid && district != null;
}

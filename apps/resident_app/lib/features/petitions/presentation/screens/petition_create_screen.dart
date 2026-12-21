import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/localization/app_localizations.dart';
import '../../../../core/utils/geo_text.dart';
import '../../../../app/theme/design_tokens.dart';
import '../../../../core/models/device_location.dart';
import '../../../../core/models/localized_text.dart';
import '../../../../core/models/location_confirm_payload.dart';
import '../../../../core/models/petition_attachment.dart';
import '../../../../core/services/location_capture_service.dart';
import '../../../../core/services/petition_attachment_picker_service.dart';
import '../../../../core/utils/bidi.dart';
import '../../../../core/widgets/app_petition_attachment_editor.dart';
import '../../../../core/widgets/user_text.dart';
import '../../application/petition_form_data.dart';
import '../../application/petitions_controller.dart';
import '../widgets/create_picker_sheet.dart';
import '../widgets/create_step_indicator.dart';
import '../widgets/petition_review_card.dart';
import '../../../../core/widgets/screen_title.dart';

enum _DraftChoice { save, delete, keep }

/// Creating an initiative in four steps (stage 4.4): basic information, place,
/// photos and files, review. With [draftId] a saved draft is reopened on the
/// step where it was left.
class PetitionCreateScreen extends ConsumerStatefulWidget {
  const PetitionCreateScreen({super.key, this.draftId});

  final String? draftId;

  @override
  ConsumerState<PetitionCreateScreen> createState() =>
      _PetitionCreateScreenState();
}

class _PetitionCreateScreenState extends ConsumerState<PetitionCreateScreen> {
  static const _stepCount = 4;

  final _titleController = TextEditingController();
  final _summaryController = TextEditingController();
  final _addressController = TextEditingController();
  final _titleFocus = FocusNode();
  final _summaryFocus = FocusNode();

  int _step = 0;
  int _maxReached = 0;

  /// Set when a step is opened from the review with "Edit": the next button
  /// then leads straight back to the review.
  bool _returnToReview = false;
  String? _category;
  LocalizedText? _district;
  DeviceLocation? _deviceLocation;
  bool _isCapturingLocation = false;
  List<PetitionAttachment> _attachments = const [];
  String? _draftId;
  bool _busy = false;

  /// Steps on which the resident already tried to go on: errors show then.
  final _attempted = <int>{};

  @override
  void initState() {
    super.initState();
    _draftId = widget.draftId;
    final draft = _draftId == null
        ? null
        : ref.read(petitionsControllerProvider).findById(_draftId!);
    if (draft != null) {
      _addressController.text = draft.address ?? '';
      _category = draft.category;
      _district = draft.district;
      _attachments = draft.attachments;
      if (draft.latitude != null && draft.longitude != null) {
        _deviceLocation = DeviceLocation(
          latitude: draft.latitude!,
          longitude: draft.longitude!,
          geoMismatch: false,
        );
      }
      _step = (draft.draftStep ?? 0).clamp(0, _stepCount - 1);
      _maxReached = _step;
    }
    for (final node in [_titleFocus, _summaryFocus]) {
      node.addListener(() {
        if (!node.hasFocus && mounted) {
          setState(() => _attempted.add(0));
        }
      });
    }
  }

  bool _draftTextLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The text of an opened draft: in the interface language, the same
    // resolve and fallback as the list and the card show. What the resident
    // typed is stored as one user text and comes back as typed.
    if (_draftTextLoaded || _draftId == null) return;
    _draftTextLoaded = true;
    final draft = ref.read(petitionsControllerProvider).findById(_draftId!);
    if (draft != null) {
      _titleController.text = draft.title.of(context);
      _summaryController.text = draft.summary.of(context);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _summaryController.dispose();
    _addressController.dispose();
    _titleFocus.dispose();
    _summaryFocus.dispose();
    super.dispose();
  }

  PetitionFormData get _data => PetitionFormData(
    title: _titleController.text,
    summary: _summaryController.text,
    category: _category,
    district: _district,
    address: _addressController.text,
    latitude: _deviceLocation?.latitude,
    longitude: _deviceLocation?.longitude,
    attachments: _attachments,
    step: _step,
  );

  bool get _geoMismatch => _deviceLocation?.geoMismatch ?? false;

  bool _stepValid(int step) {
    final data = _data;
    switch (step) {
      case 0:
        return data.basicValid;
      case 1:
        return data.district != null &&
            (!_geoMismatch || data.address.trim().isNotEmpty);
      default:
        return true;
    }
  }

  // ---- navigation -------------------------------------------------------

  void _goTo(int step) {
    FocusScope.of(context).unfocus();
    setState(() {
      if (step == _stepCount - 1) {
        _returnToReview = false;
      }
      _step = step;
      if (step > _maxReached) {
        _maxReached = step;
      }
    });
  }

  void _next() {
    if (!_stepValid(_step)) {
      setState(() => _attempted.add(_step));
      return;
    }
    _goTo(_returnToReview ? _stepCount - 1 : _step + 1);
  }

  /// "Edit" on the review: open the step and remember to come back.
  void _editFromReview(int step) {
    _goTo(step);
    setState(() => _returnToReview = true);
  }

  void _onCircle(int index) {
    if (index == _step) {
      return;
    }
    // Going forward over a step that is not filled is not possible.
    for (var i = _step; i < index; i++) {
      if (!_stepValid(i)) {
        setState(() => _attempted.add(i));
        return;
      }
    }
    _goTo(index);
  }

  Future<void> _back() async {
    if (_step > 0) {
      _goTo(_step - 1);
      return;
    }
    await _leave();
  }

  /// Leaving from step 1: an empty form just closes; a filled one asks.
  Future<void> _leave() async {
    if (_data.isEmpty && _draftId == null) {
      context.pop();
      return;
    }
    final l10n = AppLocalizations.of(context);
    final choice = await showDialog<_DraftChoice>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.wizDraftTitle),
        content: Text(l10n.wizDraftBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(_DraftChoice.save),
            child: Text(l10n.wizDraftSave),
          ),
          TextButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(_DraftChoice.delete),
            style: TextButton.styleFrom(foregroundColor: DsColors.error),
            child: Text(l10n.wizDraftDelete),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(_DraftChoice.keep),
            child: Text(l10n.wizDraftContinue),
          ),
        ],
      ),
    );
    if (!mounted || choice == null || choice == _DraftChoice.keep) {
      return;
    }
    final controller = ref.read(petitionsControllerProvider);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    if (choice == _DraftChoice.save) {
      await controller.saveDraft(_data, draftId: _draftId);
      messenger.showSnackBar(SnackBar(content: Text(l10n.wizDraftSaved)));
    } else {
      if (_draftId != null) {
        await controller.deleteDraft(_draftId!);
      }
      messenger.showSnackBar(SnackBar(content: Text(l10n.wizDraftDeleted)));
    }
    if (mounted) {
      router.pop();
    }
  }

  // ---- location ---------------------------------------------------------

  Future<void> _captureLocation() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _isCapturingLocation = true);
    final result = await ref
        .read(locationCaptureServiceProvider)
        .captureCurrentLocation();
    if (!mounted) {
      return;
    }
    setState(() {
      _isCapturingLocation = false;
      if (result != null) {
        _deviceLocation = result;
      }
    });
    if (result == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.captureLocationFailed)));
    }
  }

  // ---- attachments ------------------------------------------------------

  int get _remainingSlots => petitionMaxAttachments - _attachments.length;
  bool get _canAddMore => _remainingSlots > 0;

  Future<void> _pickPhotoFromGallery() async {
    final l10n = AppLocalizations.of(context);
    final items = await ref
        .read(petitionAttachmentPickerServiceProvider)
        .pickPhotosFromGallery(remainingSlots: _remainingSlots);
    if (!mounted || items.isEmpty) {
      return;
    }
    _appendAttachments(items, l10n);
  }

  Future<void> _pickPhotoFromCamera() async {
    final l10n = AppLocalizations.of(context);
    if (!_canAddMore) {
      _showSnack(l10n.petitionAttachmentLimitReached);
      return;
    }
    final item = await ref
        .read(petitionAttachmentPickerServiceProvider)
        .pickPhotoFromCamera();
    if (!mounted || item == null) {
      return;
    }
    _appendAttachments([item], l10n);
  }

  Future<void> _pickFile() async {
    final l10n = AppLocalizations.of(context);
    final items = await ref
        .read(petitionAttachmentPickerServiceProvider)
        .pickDocuments(remainingSlots: _remainingSlots);
    if (!mounted || items.isEmpty) {
      return;
    }
    _appendAttachments(items, l10n);
  }

  void _appendAttachments(
    List<PetitionAttachment> items,
    AppLocalizations l10n,
  ) {
    final accepted = <PetitionAttachment>[];
    for (final item in items) {
      if (_attachments.length + accepted.length >= petitionMaxAttachments) {
        break;
      }
      if (PetitionAttachment.validateKind(item.kind) != null) {
        _showSnack(l10n.petitionAttachmentTypeNotAllowed);
        continue;
      }
      accepted.add(item);
    }
    if (accepted.isEmpty) {
      return;
    }
    setState(() => _attachments = [..._attachments, ...accepted]);
    if (_attachments.length >= petitionMaxAttachments) {
      _showSnack(l10n.petitionAttachmentLimitReached);
    }
  }

  void _removeAttachment(int index) {
    setState(() {
      _attachments = [
        for (var i = 0; i < _attachments.length; i++)
          if (i != index) _attachments[i],
      ];
    });
  }

  void _showSnack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // ---- submit -----------------------------------------------------------

  Future<void> _submit() async {
    if (_busy || !_data.isCompleteForSubmit) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(petitionsControllerProvider);
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);

    // The same confirmation as in complaints, when a device location is given.
    final device = _deviceLocation;
    if (device != null) {
      final address = _addressController.text.trim();
      final confirmed = await context.push<bool>(
        '/location/confirm',
        extra: LocationConfirmPayload(
          locationLabel: address.isNotEmpty ? address : device.coordinatesLabel,
          latitude: device.latitude,
          longitude: device.longitude,
          geoMismatch: device.geoMismatch,
        ),
      );
      if (!mounted || confirmed != true) {
        return;
      }
    }

    setState(() => _busy = true);
    final created = await controller.createPetition(_data, draftId: _draftId);
    if (!mounted) {
      return;
    }
    messenger.showSnackBar(SnackBar(content: Text(l10n.wizSubmitted)));
    router.go('/requests');
    router.push('/requests/petitions/${created.id}');
  }

  // ---- build ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final labels = [l10n.wizStep1, l10n.wizStep2, l10n.wizStep3, l10n.wizStep4];
    final last = _step == _stepCount - 1;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _back();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          // The arrow leaves the wizard from any step; "Back" below and the
          // system back go one step back.
          leading: BackButton(onPressed: _leave),
          title: ScreenTitle(l10n.createPetition),
        ),
        body: Column(
          children: [
            const SizedBox(height: DsSpacing.sm),
            CreateStepIndicator(
              current: _step,
              maxReached: _maxReached,
              labels: labels,
              onSelect: _onCircle,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                DsSpacing.md,
                DsSpacing.xs,
                DsSpacing.md,
                0,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Semantics(
                  header: true,
                  child: Text(
                    '${l10n.stepOf(_step + 1, _stepCount)}: ${labels[_step]}',
                    style: DsText.cardTitle.copyWith(color: DsColors.text),
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(DsSpacing.md),
                children: [_stepBody(l10n)],
              ),
            ),
            _bottomBar(l10n, last),
          ],
        ),
      ),
    );
  }

  Widget _bottomBar(AppLocalizations l10n, bool last) {
    final valid = last ? _data.isCompleteForSubmit : _stepValid(_step);
    return Material(
      color: DsColors.surface,
      elevation: 4,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(DsSpacing.md),
          child: Row(
            children: [
              if (_step > 0) ...[
                OutlinedButton(onPressed: _back, child: Text(l10n.wizBack)),
                const SizedBox(width: DsSpacing.sm),
              ],
              Expanded(
                // Looks disabled until the step is filled, but a tap still
                // reveals what is missing.
                child: FilledButton(
                  onPressed: last ? (valid ? _submit : null) : _next,
                  style: valid || last
                      ? null
                      : FilledButton.styleFrom(
                          backgroundColor: DsColors.border,
                          foregroundColor: DsColors.textSecondary,
                        ),
                  child: Text(
                    last
                        ? l10n.wizSubmit
                        : (_returnToReview ? l10n.wizToReview : l10n.wizNext),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stepBody(AppLocalizations l10n) {
    switch (_step) {
      case 0:
        return _basicStep(l10n);
      case 1:
        return _placeStep(l10n);
      case 2:
        return _filesStep(l10n);
      default:
        return _reviewStep(l10n);
    }
  }

  Widget _counter(BuildContext context, int length, int? max) {
    return Text(
      ltrIsolate('$length/$max'),
      style: DsText.caption.copyWith(color: DsColors.textSecondary),
    );
  }

  Widget _basicStep(AppLocalizations l10n) {
    final show = _attempted.contains(0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _titleController,
          focusNode: _titleFocus,
          textDirection: userTextDirection(_titleController.text),
          textAlign: userTextAlign(context),
          maxLength: petitionTitleMaxLength,
          textInputAction: TextInputAction.next,
          onChanged: (_) => setState(() {}),
          buildCounter:
              (
                context, {
                required currentLength,
                required isFocused,
                maxLength,
              }) => _counter(context, currentLength, maxLength),
          decoration: InputDecoration(
            labelText: l10n.wizTitleLabel,
            errorText:
                show && !PetitionFormData.titleValid(_titleController.text)
                ? l10n.wizErrTitle
                : null,
          ),
        ),
        const SizedBox(height: DsSpacing.sm),
        _PickerField(
          label: l10n.wizCategoryLabel,
          value: _category == null ? null : l10n.localizedCategory(_category),
          placeholder: l10n.wizCategoryPick,
          error: show && _category == null ? l10n.wizErrCategory : null,
          onTap: () async {
            final picked = await showPickerSheet<String>(
              context,
              title: l10n.wizCategoryLabel,
              selected: _category,
              options: [
                for (final key in petitionCategoryKeys)
                  PickerOption(key, l10n.localizedCategory(key)),
              ],
            );
            if (picked != null && mounted) {
              setState(() => _category = picked);
            }
          },
        ),
        const SizedBox(height: DsSpacing.sm),
        TextField(
          controller: _summaryController,
          focusNode: _summaryFocus,
          textDirection: userTextDirection(_summaryController.text),
          textAlign: userTextAlign(context),
          minLines: 5,
          maxLines: 8,
          maxLength: petitionSummaryMaxLength,
          onChanged: (_) => setState(() {}),
          buildCounter:
              (
                context, {
                required currentLength,
                required isFocused,
                maxLength,
              }) => _counter(context, currentLength, maxLength),
          decoration: InputDecoration(
            labelText: l10n.wizSummaryLabel,
            alignLabelWithHint: true,
            errorText:
                show && !PetitionFormData.summaryValid(_summaryController.text)
                ? l10n.wizErrSummary
                : null,
          ),
        ),
      ],
    );
  }

  Widget _placeStep(AppLocalizations l10n) {
    final show = _attempted.contains(1);
    final device = _deviceLocation;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _PickerField(
          label: l10n.wizDistrictLabel,
          value: _district?.of(context),
          placeholder: l10n.wizDistrictPick,
          error: show && _district == null ? l10n.wizErrDistrict : null,
          onTap: () async {
            final picked = await showPickerSheet<LocalizedText>(
              context,
              title: l10n.wizDistrictLabel,
              selected: _district,
              options: [
                for (final item in petitionDistricts)
                  PickerOption(item, item.of(context)),
              ],
            );
            if (picked != null && mounted) {
              setState(() => _district = picked);
            }
          },
        ),
        const SizedBox(height: DsSpacing.sm),
        TextField(
          controller: _addressController,
          textDirection: userTextDirection(_addressController.text),
          textAlign: userTextAlign(context),
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: _geoMismatch
                ? l10n.wizAddressRequiredLabel
                : l10n.wizAddressLabel,
            errorText:
                show && _geoMismatch && _addressController.text.trim().isEmpty
                ? l10n.wizErrAddress
                : null,
          ),
        ),
        const SizedBox(height: DsSpacing.md),
        OutlinedButton.icon(
          onPressed: _isCapturingLocation ? null : _captureLocation,
          icon: _isCapturingLocation
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.my_location),
          label: Text(l10n.useCurrentLocation),
        ),
        if (device != null) ...[
          const SizedBox(height: DsSpacing.sm),
          Text(geoCapturedLine(l10n, accuracyMeters: device.accuracyMeters)),
          // Red only while the address is still missing.
          if (device.geoMismatch && _addressController.text.trim().isEmpty) ...[
            const SizedBox(height: DsSpacing.sm),
            Text(
              l10n.wizGeoOutside,
              style: DsText.bodySmall.copyWith(color: DsColors.error),
            ),
          ],
        ],
      ],
    );
  }

  Widget _filesStep(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppPetitionAttachmentEditor(
          attachments: _attachments,
          canAddMore: _canAddMore,
          onPickPhotoCamera: _pickPhotoFromCamera,
          onPickPhotoGallery: _pickPhotoFromGallery,
          onPickFile: _pickFile,
          onRemove: _removeAttachment,
        ),
        const SizedBox(height: DsSpacing.sm),
        Text(
          l10n.wizCoverHint,
          style: DsText.bodySmall.copyWith(color: DsColors.textSecondary),
        ),
      ],
    );
  }

  Widget _reviewStep(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PetitionReviewCard(data: _data, onEdit: _editFromReview),
        const SizedBox(height: DsSpacing.md),
        Text(
          l10n.wizWhatNext,
          style: DsText.bodySmall.copyWith(color: DsColors.textSecondary),
        ),
      ],
    );
  }
}

/// A read-only field that opens a sheet; the chevron points along the reading
/// direction.
class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.label,
    required this.value,
    required this.placeholder,
    required this.onTap,
    this.error,
  });

  final String label;
  final String? value;
  final String placeholder;
  final String? error;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$label, ${value ?? placeholder}',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DsRadius.sm),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            errorText: error,
            // chevron_right mirrors itself in he/ar.
            suffixIcon: const Icon(Icons.chevron_right),
          ),
          child: Text(
            value ?? placeholder,
            style: DsText.body.copyWith(
              color: value == null ? DsColors.textSecondary : DsColors.text,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/localization/app_localizations.dart';
import '../../../../app/theme/design_tokens.dart';
import '../../../../core/constants/app_links.dart';
import '../../../../core/widgets/app_section_card.dart';
import '../../../../core/widgets/screen_title.dart';

class ContactFeedbackScreen extends StatefulWidget {
  const ContactFeedbackScreen({super.key});

  @override
  State<ContactFeedbackScreen> createState() => _ContactFeedbackScreenState();
}

class _ContactFeedbackScreenState extends State<ContactFeedbackScreen> {
  static const _storageKey = 'gesher_contact_feedback_mock';

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _messageController = TextEditingController();
  bool _submitted = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getStringList(_storageKey) ?? <String>[];
    existing.add(
      '${DateTime.now().toIso8601String()}|${_nameController.text.trim()}|${_emailController.text.trim()}|${_messageController.text.trim()}',
    );
    await prefs.setStringList(_storageKey, existing);

    if (!mounted) {
      return;
    }

    setState(() => _submitted = true);
    _formKey.currentState!.reset();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.contactFeedbackTitle)),
      body: ListView(
        padding: const EdgeInsets.all(DsSpacing.md),
        children: [
          Text(
            l10n.contactFeedbackIntro,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: DsSpacing.md),
          AppSectionCard(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: l10n.contactNameLabel,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return l10n.contactNameRequired;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: DsSpacing.sm),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: l10n.contactEmailLabel,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return l10n.contactEmailRequired;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: DsSpacing.sm),
                  TextFormField(
                    controller: _messageController,
                    minLines: 4,
                    maxLines: 6,
                    decoration: InputDecoration(
                      labelText: l10n.contactMessageLabel,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return l10n.contactMessageRequired;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: DsSpacing.md),
                  Semantics(
                    button: true,
                    label: l10n.contactSubmit,
                    child: FilledButton(
                      onPressed: _submit,
                      child: Text(l10n.contactSubmit),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: DsSpacing.sm),
          Text(
            l10n.contactMockNotice,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (_submitted) ...[
            const SizedBox(height: DsSpacing.sm),
            Text(
              l10n.contactSuccess,
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(color: Theme.of(context).colorScheme.primary),
            ),
          ],
          const SizedBox(height: DsSpacing.md),
          Text(
            l10n.publicWebLabel,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          // The address is a link that opens outside the app, like "Open the
          // site" in the onboarding.
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => launchUrl(
                Uri.parse(AppLinks.publicWebUrl),
                mode: LaunchMode.externalApplication,
              ),
              icon: const Icon(Icons.open_in_new, size: 18),
              // An address reads left to right in every interface language.
              // One line, never broken at a slash: it shrinks when the
              // screen is narrow.
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  AppLinks.publicWebDisplay,
                  textDirection: TextDirection.ltr,
                  softWrap: false,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

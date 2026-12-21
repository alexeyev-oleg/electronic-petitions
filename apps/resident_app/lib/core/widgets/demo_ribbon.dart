import 'package:material_ui/material_ui.dart';

import '../../app/localization/app_localizations.dart';
import '../../app/theme/design_tokens.dart';

/// Corner ribbon on demo builds (D-10): text in the UI language, graphite,
/// announced by screen readers (Banner itself paints without semantics).
class DemoRibbon extends StatelessWidget {
  const DemoRibbon({super.key, required this.child});

  final Widget child;

  /// Square that covers the painted ribbon in the top end corner.
  static const _semanticsArea = 56.0;

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context).demoRibbon;

    return Stack(
      fit: StackFit.passthrough,
      children: [
        Banner(
          message: label,
          location: BannerLocation.topEnd,
          color: DsColors.inverse,
          child: child,
        ),
        PositionedDirectional(
          top: 0,
          end: 0,
          width: _semanticsArea,
          height: _semanticsArea,
          child: IgnorePointer(
            child: Semantics(
              key: const Key('demo-ribbon'),
              container: true,
              label: label,
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ],
    );
  }
}

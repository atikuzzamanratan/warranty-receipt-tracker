import 'package:flutter/material.dart';

import '../../../core/ui/screen_insets.dart';
import '../../../l10n/app_localizations.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.privacyTitle)),
      body: BottomSafeArea(
        child: SingleChildScrollView(
          padding: ScreenInsets.scroll(context: context),
          child: Text(
            l10n.privacyBody,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      ),
    );
  }
}

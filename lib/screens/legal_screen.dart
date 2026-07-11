import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A simple in-app document page (Privacy Policy / Terms of Service). The body
/// is deliberately kept in English — legal text is typically not localized.
class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key, required this.title, required this.body});

  final String title;
  final String body;

  static const privacyBody = '''
Arrow Trace ("the game") respects your privacy.

What we store
• Your progress, streaks, best scores, and preferences are stored only on your device.
• We do not collect, upload, or sell personal information.

Ads & purchases
• The game may show ads unless you purchase "Remove Ads". Purchase state is stored on your device.
• If ad or analytics SDKs are added in the future, this policy will be updated to describe the data they process.

Children
• The game is suitable for general audiences and does not knowingly collect data from children.

Your choices
• You can reset all local data by clearing the app's storage in your device settings.

Contact
• Questions? Email support@arrowtrace.app.
''';

  static const termsBody = '''
By playing Arrow Trace ("the game") you agree to these terms.

Licence
• You are granted a personal, non-transferable licence to use the game for entertainment.

Acceptable use
• Do not attempt to reverse engineer, disrupt, or exploit the game or its services.

Purchases
• Optional in-app purchases (such as "Remove Ads") are non-refundable except where required by law, and are managed by your app store.

No warranty
• The game is provided "as is" without warranties of any kind. Your progress is stored locally and may be lost if the app or device is reset.

Changes
• These terms may be updated from time to time. Continued play means you accept the current terms.

Contact
• Questions? Email support@arrowtrace.app.
''';

  @override
  Widget build(BuildContext context) {
    final surfaces = AppSurfaces.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          child: Text(
            body.trim(),
            style: TextStyle(fontSize: 15, height: 1.5, color: surfaces.text),
          ),
        ),
      ),
    );
  }
}

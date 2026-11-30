import 'package:material_ui/material_ui.dart';

import 'package:widgetly/generated/app_localizations_extension.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.settings)),
      body: ListView(
        children: [
          ListTile(title: Text(context.l10n.theme)),
          ListTile(title: Text(context.l10n.language)),
          ListTile(title: Text(context.l10n.account)),
        ],
      ),
    );
  }
}

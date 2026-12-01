import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:widgetly/core/config/app_config.dart';
import 'package:widgetly/core/services/auth_service.dart';
import 'package:widgetly/generated/app_localizations_extension.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.settings)),
      body: ListView(
        children: [
          ListTile(title: Text(context.l10n.theme)),
          ListTile(title: Text(context.l10n.language)),
          ListTile(title: Text(context.l10n.account)),
          if (ref.watch(appConfigProvider).useApi)
            ListTile(
              key: const Key('logout'),
              leading: const Icon(Icons.logout),
              title: Text(context.l10n.logout),
              onTap: () => ref.read(authServiceProvider).logout(),
            ),
        ],
      ),
    );
  }
}

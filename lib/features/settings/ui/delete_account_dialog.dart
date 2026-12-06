import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:widgetly/core/models/result.dart';
import 'package:widgetly/features/settings/data/account_service.dart';
import 'package:widgetly/features/dashboard/application/dashboard_notifier.dart';
import 'package:widgetly/generated/app_localizations_extension.dart';

/// Asks for the password, then deletes the account with all its data.
/// After that the user is logged out and the router shows the login page.
Future<void> showDeleteAccountDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (_) => const _DeleteAccountDialog(),
  );
}

class _DeleteAccountDialog extends ConsumerStatefulWidget {
  const _DeleteAccountDialog();

  @override
  ConsumerState<_DeleteAccountDialog> createState() =>
      _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends ConsumerState<_DeleteAccountDialog> {
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await ref
        .read(accountServiceProvider)
        .deleteAccount(_password.text);
    if (!mounted) return;
    switch (result) {
      case Ok():
        // The stored layout is gone; show the defaults at the next login
        ref.invalidate(dashboardWidgetsProvider);
        // The logout may already have sent the router to the login page,
        // which removed this dialog; a pop would then close the login page
        if (ModalRoute.of(context)?.isCurrent ?? false) {
          Navigator.of(context).pop();
        }
      case Err(error: WrongPassword()):
        setState(() {
          _busy = false;
          _error = l10n.wrongPassword;
        });
      case Err(error: DeleteFailed(:final reason)):
        setState(() {
          _busy = false;
          _error = l10n.deleteAccountFailed(reason);
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = Theme.of(context).colorScheme.error;
    return AlertDialog(
      title: Text(l10n.deleteAccount),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.deleteAccountWarning),
          const SizedBox(height: 16),
          TextField(
            key: const Key('delete_account_password'),
            controller: _password,
            obscureText: true,
            enabled: !_busy,
            decoration: InputDecoration(
              labelText: l10n.password,
              errorText: _error,
            ),
            onSubmitted: (_) => _delete(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('delete_account_confirm'),
          style: FilledButton.styleFrom(backgroundColor: error),
          onPressed: _busy ? null : _delete,
          child: Text(l10n.deleteAccountConfirm),
        ),
      ],
    );
  }
}

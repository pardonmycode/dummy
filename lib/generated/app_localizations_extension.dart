import 'package:flutter/widgets.dart';
import 'package:widgetly/generated/app_localizations.dart';

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n {
    return AppLocalizations.of(this);
  }
}
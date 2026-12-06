// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appName => 'Widgetly';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get widgets => 'Widgets';

  @override
  String get settings => 'Einstellungen';

  @override
  String get theme => 'Thema';

  @override
  String get language => 'Sprache';

  @override
  String get account => 'Konto';

  @override
  String get openDetails => 'Details öffnen';

  @override
  String get share => 'Teilen';

  @override
  String get saveFavorite => 'Als Favorit speichern';

  @override
  String get configure => 'Konfigurieren';

  @override
  String get remove => 'Entfernen';

  @override
  String noConfigFor(Object name) {
    return 'Keine Konfiguration für $name';
  }

  @override
  String configFor(Object name) {
    return 'Konfiguration: $name';
  }

  @override
  String get fitnessTemplate => 'Fitness';

  @override
  String get fitnessTemplateDesc => 'Workout & Gesundheit Widgets';

  @override
  String get workTemplate => 'Arbeit';

  @override
  String get workTemplateDesc => 'Produktivitäts-Widgets';

  @override
  String get weatherTemplate => 'Wetter & Umweltaufklärung';

  @override
  String get weatherTemplateDesc => 'Wetter, UV & Luftqualität';

  @override
  String importFailed(Object error) {
    return 'Import fehlgeschlagen: $error';
  }

  @override
  String get login => 'Login';

  @override
  String loginFailed(Object error) {
    return 'Login fehlgeschlagen: $error';
  }

  @override
  String get addWidget => 'Widget hinzufügen';

  @override
  String get editDashboard => 'Dashboard bearbeiten';

  @override
  String get save => 'Speichern';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get loading => 'Lädt...';

  @override
  String get error => 'Fehler';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get refresh => 'Aktualisieren';

  @override
  String get sources => 'Quellen';

  @override
  String get myDashboard => 'Mein Dashboard';

  @override
  String get switchDashboard => 'Dashboard wechseln';

  @override
  String get sync => 'Synchronisieren';

  @override
  String get templates => 'Vorlagen';

  @override
  String get undo => 'Zurücknehmen';

  @override
  String get redo => 'Wiederholen';

  @override
  String get done => 'Fertig';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get small => 'Klein';

  @override
  String get medium => 'Mittel';

  @override
  String get large => 'Groß';

  @override
  String get renameDashboard => 'Dashboard umbenennen';

  @override
  String get dashboardName => 'Dashboard-Name';

  @override
  String get newDashboard => 'Neues Dashboard';

  @override
  String get dashboards => 'Dashboards';

  @override
  String get addWidgets => 'Widgets hinzufügen';

  @override
  String get widgetCatalog => 'Widget-Katalog';

  @override
  String get searchWidgets => 'Widgets suchen...';

  @override
  String get all => 'Alle';

  @override
  String get preview => 'Vorschau';

  @override
  String get close => 'Schließen';

  @override
  String get add => 'Hinzufügen';

  @override
  String get layoutCopied => 'Layout kopiert';

  @override
  String get layoutImported => 'Layout importiert';

  @override
  String get importLayout => 'Importieren';

  @override
  String get layoutSynced => 'Layout synchronisiert';

  @override
  String syncFailed(Object error) {
    return 'Synchronisieren fehlgeschlagen: $error';
  }

  @override
  String get fitnessTemplateApplied => 'Fitness-Vorlage angewendet';

  @override
  String get workTemplateApplied => 'Arbeit-Vorlage angewendet';

  @override
  String get weatherTemplateApplied => 'Wetter-Vorlage angewendet';

  @override
  String get noWeatherData => 'Keine Wetterdaten verfügbar';

  @override
  String get offlineCached => 'Offline - gecachte Daten';

  @override
  String get stepsLabel => 'Schritte';

  @override
  String get goalLabel => 'Ziel';

  @override
  String get distanceLabel => 'Distanz';

  @override
  String get caloriesLabel => 'Kalorien';

  @override
  String get streakDays => 'Tage Streak';

  @override
  String get proteinConsumed => 'von';

  @override
  String get goalReached => 'Ziel erreicht! 🎉';

  @override
  String get remainingLabel => 'Noch';

  @override
  String get moreMeals => 'weitere Mahlzeiten';

  @override
  String get waterConsumed => 'von';

  @override
  String get addWater => '+ 250ml';

  @override
  String get sleepGoal => 'Schlaf von';

  @override
  String get qualityLabel => 'Qualität';

  @override
  String get currentWeight => 'Aktuelles Gewicht';

  @override
  String get weightLoss => 'Gewichtsabnahme';

  @override
  String get weightGain => 'Gewichtszunahme';

  @override
  String get lastChange => 'Letzte Änderung';

  @override
  String get todayBriefing => 'Tagesbriefing';

  @override
  String get weatherToday => 'Wetter heute';

  @override
  String get appointmentsLabel => 'Termine';

  @override
  String get tasksToday => 'Aufgaben heute';

  @override
  String get newsLabel => 'Nachrichten';

  @override
  String get noEventsFound => 'Keine Events gefunden';

  @override
  String get tryAgainLater => 'Versuche später noch einmal';

  @override
  String get loadingDepartures => 'Abfahrten werden geladen...';

  @override
  String get errorLoadingDepartures => 'Fehler beim Laden der Abfahrten';

  @override
  String get errorLoadingCourses => 'Fehler beim Laden der Kurse';

  @override
  String get noDeparturesSoon => 'Keine Abfahrten in Kürze';

  @override
  String get noDeparturesAvailable => 'Keine Abfahrten verfügbar';

  @override
  String get nextDeparture => 'Nächste Abfahrt';

  @override
  String get currentLabel => 'Aktuell';

  @override
  String get upcomingLabel => 'Als Nächstes';

  @override
  String get freeSlots => 'Freie Zeitfenster';

  @override
  String get todayLabel => 'Heute';

  @override
  String get eventsLabel => 'Veranstaltungen';

  @override
  String get eatenToday => 'heute gegessen';

  @override
  String get remainingToGoal => 'bis zum Ziel';

  @override
  String get watchlistLabel => 'Watchlist';

  @override
  String get lastLabel => 'Letzte';

  @override
  String get maxLabel => 'Max';

  @override
  String get restingLabel => 'Ruhepuls';

  @override
  String get bodyFatLabel => 'Körperfett';

  @override
  String get takingOff => 'nimmt ab';

  @override
  String get comingOff => 'verbessert sich';

  @override
  String get stableLabel => 'stabil';

  @override
  String get moodGood => 'Gut';

  @override
  String get moodNeutral => 'Neutral';

  @override
  String get moodBad => 'Schlecht';

  @override
  String get highPriority => 'Wichtig';

  @override
  String get budgetSpent => 'Ausgegeben';

  @override
  String get budgetRemaining => 'Verbleibend';

  @override
  String get categoriesLabel => 'Ausgaben nach Kategorie';

  @override
  String get loadingBudget => 'Budget wird geladen...';

  @override
  String get budgetLoading => 'Budget wird geladen...';

  @override
  String get budgetError => 'Fehler beim Laden des Budgets';

  @override
  String get budgetEmpty => 'Keine Budget-Daten verfügbar';

  @override
  String get budgetRemainingLabel => 'Verbleibend';

  @override
  String get budgetSpentLabel => 'Ausgegeben';

  @override
  String get budgetByCategory => 'Ausgaben nach Kategorie';

  @override
  String get budgetRecent => 'Letzte Transaktionen';

  @override
  String get waterOf => 'von';

  @override
  String get waterAdd => '+ 250ml';

  @override
  String get screenTimeHours => 'h';

  @override
  String get screenTimeMinutes => 'm';

  @override
  String get proteinOf => 'von';

  @override
  String get proteinUnit => 'g';

  @override
  String get partiesNoEvents => 'Keine Events gefunden';

  @override
  String get partiesTryAgain => 'Versuche später noch einmal';

  @override
  String get notesEmpty => 'Keine Notizen';

  @override
  String get caloriesOf => 'von';

  @override
  String get caloriesUnit => 'kcal';

  @override
  String get newsLoading => 'News werden geladen...';

  @override
  String get newsError => 'Fehler beim Laden der News';

  @override
  String get newsEmpty => 'Keine News verfügbar';

  @override
  String get newsSeparator => ' • ';

  @override
  String get distanceKm => 'km';

  @override
  String get distanceKeepGoing => 'Weiter so! 🚶';

  @override
  String get briefingAiSummary => 'KI-Zusammenfassung';

  @override
  String get sleepOf => 'von';

  @override
  String get sleepHours => 'h';

  @override
  String get activeMinutesOf => 'von';

  @override
  String get activeMinutesMin => 'min';

  @override
  String get activeMinutesKeepGoing => 'Weiter so! 🏃';

  @override
  String get metricOf => 'von';

  @override
  String get metricKeepGoing => 'Weiter so! 💪';

  @override
  String get calendarNoEvents => 'Keine Events heute';

  @override
  String get calendarFreeSlots => 'Freie Zeitfenster';

  @override
  String get tasksTodayLabel => 'Heute';

  @override
  String get tasksEmpty => 'Keine Aufgaben für heute';

  @override
  String get moodToday => 'Heute';

  @override
  String get stepsGoalLabel => 'Ziel';

  @override
  String get stepsDistanceLabel => 'Distanz';

  @override
  String get stepsCaloriesLabel => 'Kalorien';

  @override
  String get sugarOf => 'von';

  @override
  String get sugarUnit => 'g';

  @override
  String get stocksLoading => 'Kurse werden geladen...';

  @override
  String get stocksError => 'Fehler beim Laden der Kurse';

  @override
  String get stocksEmpty => 'Watchlist ist leer';

  @override
  String get stocksWatchlist => 'Watchlist';

  @override
  String get stocksNoSymbols => 'Keine Symbole in Watchlist';

  @override
  String get weightCurrent => 'Aktuell';

  @override
  String get weightGoal => 'Ziel';

  @override
  String get heartRateCurrent => 'Aktuell';

  @override
  String get heartRateBpm => 'bpm';

  @override
  String get heartRateResting => 'Ruhepuls';

  @override
  String get heartRateMax => 'Max heute';

  @override
  String get fatOf => 'von';

  @override
  String get fatUnit => 'g';

  @override
  String get stressToday => 'Heute';

  @override
  String get medicationsToday => 'Heute';

  @override
  String get medicationsNext => 'Als Nächstes';

  @override
  String get opnvLoading => 'Abfahrten werden geladen...';

  @override
  String get opnvError => 'Fehler beim Laden der Abfahrten';

  @override
  String get opnvEmpty => 'Keine Abfahrten verfügbar';

  @override
  String get opnvSoon => 'Keine Abfahrten in Kürze';

  @override
  String get customKeepGoing => 'Weiter so! 💪';

  @override
  String get fiberOf => 'von';

  @override
  String get fiberUnit => 'g';

  @override
  String get nutrientOf => 'von';

  @override
  String get caffeineOf => 'von';

  @override
  String get caffeineUnit => 'mg';

  @override
  String get carbsOf => 'von';

  @override
  String get carbsToGoal => 'bis zum Ziel';

  @override
  String get carbsEaten => 'heute gegessen';

  @override
  String get caffeineDrink => 'Getränk';

  @override
  String get caloriesMealName => 'Mahlzeit';

  @override
  String get calendarEvent => 'Event';

  @override
  String get calendarAllday => 'Ganztägig';

  @override
  String get activityName => 'Aktivität';

  @override
  String get appointmentName => 'Termin';

  @override
  String get taskName => 'Aufgabe';

  @override
  String get newsItem => 'Nachricht';

  @override
  String get monthName => 'Monat';

  @override
  String get categoryName => 'Kategorie';

  @override
  String get transactionName => 'Transaktion';

  @override
  String get myTracker => 'Mein Tracker';

  @override
  String get units => 'Einheiten';

  @override
  String get entryName => 'Eintrag';

  @override
  String get fiberTip => 'Mehr Obst und Gemüse hilft!';

  @override
  String get heartRateImproving => 'Ruhepuls verbessert sich';

  @override
  String get heartRateStable => 'Ruhepuls stabil';

  @override
  String get medicationsNoneToday => 'Keine Medikamente für heute';

  @override
  String get medicationName => 'Medikament';

  @override
  String get supplementName => 'Supplement';

  @override
  String get moodVeryBad => 'Sehr schlecht';

  @override
  String get moodVeryGood => 'Sehr gut';

  @override
  String get newsForYou => 'Für dich';

  @override
  String get newsTitle => 'Titel';

  @override
  String get newsBreaking => 'BREAKING';

  @override
  String get opnvStop => 'Haltestelle';

  @override
  String get opnvLine => 'Linie';

  @override
  String get opnvCancelled => 'Ausgefallen';

  @override
  String get screenTimeApp => 'App';

  @override
  String get sleepQualityGood => 'Gute Schlafqualität';

  @override
  String get sleepQualityImprove => 'Verbesserungspotenzial';

  @override
  String get stocksTicker => 'TICKER';

  @override
  String get stressLow => 'Niedriger Stress';

  @override
  String get stressModerate => 'Mäßiger Stress';

  @override
  String get stressHigh => 'Hoher Stress';

  @override
  String get weightStable => 'Gewicht stabil';

  @override
  String screenTimeGoal(Object goal) {
    return 'Ziel: ${goal}h';
  }

  @override
  String proteinRemaining(Object remaining) {
    return 'Noch ${remaining}g';
  }

  @override
  String proteinMeal(Object amount) {
    return '+${amount}g';
  }

  @override
  String get caloriesMeal => 'Mahlzeit';

  @override
  String distanceGoal(Object goal) {
    return '${goal}km';
  }

  @override
  String sleepRemaining(Object remaining) {
    return 'Noch ${remaining}h';
  }

  @override
  String activeMinutesRemaining(Object remaining) {
    return 'Noch ${remaining}min';
  }

  @override
  String activeMinutesValue(Object amount) {
    return '$amount min';
  }

  @override
  String metricRemaining(Object remaining, Object unit) {
    return 'Noch $remaining $unit';
  }

  @override
  String metricAdd(Object amount, Object unit) {
    return '+$amount $unit';
  }

  @override
  String stepsStreak(Object streak) {
    return '$streak Tage Streak';
  }

  @override
  String sugarRemaining(Object remaining) {
    return 'Noch ${remaining}g';
  }

  @override
  String sugarMeal(Object amount) {
    return '+${amount}g';
  }

  @override
  String fatRemaining(Object remaining) {
    return 'Noch ${remaining}g';
  }

  @override
  String fatMeal(Object amount) {
    return '+${amount}g';
  }

  @override
  String customCurrent(Object current, Object unit) {
    return '$current $unit';
  }

  @override
  String customOf(Object goal, Object unit) {
    return 'von $goal $unit';
  }

  @override
  String customRemaining(Object remaining, Object unit) {
    return 'Noch $remaining $unit';
  }

  @override
  String customAdd(Object amount) {
    return '+$amount';
  }

  @override
  String fiberRemaining(Object remaining) {
    return 'Noch ${remaining}g';
  }

  @override
  String fiberMeal(Object amount) {
    return '+${amount}g';
  }

  @override
  String nutrientRemaining(Object remaining, Object unit) {
    return 'Noch $remaining$unit';
  }

  @override
  String nutrientStreak(Object streak) {
    return '$streak Tage Streak';
  }

  @override
  String nutrientMeal(Object amount, Object unit) {
    return '+$amount$unit';
  }

  @override
  String caffeineRemaining(Object remaining) {
    return 'Noch ${remaining}mg';
  }

  @override
  String caffeineAdd(Object amount) {
    return '$amount mg';
  }

  @override
  String carbsRemaining(Object remaining) {
    return 'Noch ${remaining}g';
  }

  @override
  String caffeineCups(Object cups) {
    return 'ca. $cups weitere Tassen';
  }

  @override
  String caloriesBurned(Object burned) {
    return 'Verbrannt heute: $burned kcal';
  }

  @override
  String fatMeals(Object meals) {
    return 'ca. $meals weitere Mahlzeiten';
  }

  @override
  String opnvDelay(Object delay) {
    return '+$delay Min';
  }

  @override
  String opnvPlatform(Object platform) {
    return 'Gleis $platform';
  }

  @override
  String sugarSpoons(Object spoons) {
    return 'ca. $spoons weitere Löffel';
  }

  @override
  String tasksCompleted(Object completed, Object total) {
    return '$completed/$total erledigt';
  }

  @override
  String weightToGoal(Object kg) {
    return 'Noch $kg kg abnehmen';
  }

  @override
  String get steps_label => 'Schritte';

  @override
  String source(Object name) {
    return 'Quelle: $name';
  }

  @override
  String widgetType(String type) {
    return 'Widget: $type';
  }

  @override
  String get unknown => 'Unbekannt';

  @override
  String get errorLoading => 'Fehler beim Laden';

  @override
  String get noData => 'Keine Daten';

  @override
  String get pleaseEnter => 'Bitte eingeben';

  @override
  String get invalidNumber => 'Ungültige Zahl';

  @override
  String get loadMore => 'Mehr laden';

  @override
  String get email => 'Email';

  @override
  String get password => 'Passwort';

  @override
  String get sourceLabel => 'Quelle: ';

  @override
  String get shareLayout => 'Layout teilen';

  @override
  String get importLayoutTooltip => 'Layout importieren';

  @override
  String get name => 'Name';

  @override
  String get register => 'Registrieren';

  @override
  String get logout => 'Abmelden';

  @override
  String get noAccountYet => 'Noch kein Konto? Registrieren';

  @override
  String get alreadyHaveAccount => 'Schon ein Konto? Anmelden';

  @override
  String get invalidCredentials => 'E-Mail oder Passwort ist falsch';

  @override
  String get emailAlreadyRegistered => 'Diese E-Mail ist schon registriert';

  @override
  String get invalidLoginInput =>
      'Bitte prüfe deine Eingaben. Neue Passwörter brauchen mindestens 8 Zeichen.';

  @override
  String get tooManyAttempts => 'Zu viele Versuche. Bitte warte eine Minute.';

  @override
  String get serverUnreachable => 'Der Server ist gerade nicht erreichbar';

  @override
  String addEntryFor(String name) {
    return 'Eintrag hinzufügen: $name';
  }

  @override
  String get entrySaveFailed => 'Der Eintrag konnte nicht gespeichert werden';

  @override
  String get copy => 'Kopieren';

  @override
  String get importLayoutTitle => 'Layout importieren';

  @override
  String get pasteLayoutHint => 'Layout-JSON hier einfügen';

  @override
  String errorLoadingDashboard(String error) {
    return 'Das Dashboard konnte nicht geladen werden: $error';
  }

  @override
  String get openMap => 'Karte öffnen';

  @override
  String get mapAttribution => 'OpenStreetMap-Mitwirkende';

  @override
  String widgetCardSemantics(String name, String state) {
    return 'Widget $name, $state';
  }

  @override
  String get stateLoading => 'wird geladen';

  @override
  String get stateReady => 'aktuell';

  @override
  String get stateStale => 'zeigt gespeicherte Daten';

  @override
  String get stateEmpty => 'keine Daten';

  @override
  String get stateError => 'Fehler';

  @override
  String progressSemantics(int percent) {
    return '$percent Prozent vom Ziel';
  }

  @override
  String get moveWidgetHint => 'Gedrückt halten und ziehen zum Verschieben';

  @override
  String get duplicate => 'Duplizieren';

  @override
  String get deleteAccount => 'Konto löschen';

  @override
  String get deleteAccountWarning =>
      'Alle deine Daten werden gelöscht: Dashboards, Tracker-Einträge und KI-Ergebnisse. Das lässt sich nicht rückgängig machen. Gib zur Bestätigung dein Passwort ein.';

  @override
  String get deleteAccountConfirm => 'Endgültig löschen';

  @override
  String get wrongPassword => 'Falsches Passwort';

  @override
  String deleteAccountFailed(Object error) {
    return 'Das Konto konnte nicht gelöscht werden: $error';
  }

  @override
  String get widgetGone => 'Dieses Widget gibt es nicht mehr.';

  @override
  String widgetUpdated(String time) {
    return 'Stand: $time';
  }

  @override
  String weightToGain(String kg) {
    return 'Noch $kg kg zunehmen';
  }

  @override
  String get bodyFatRising => 'Körperfett steigt';

  @override
  String get heartRateRising => 'Ruhepuls steigt';
}

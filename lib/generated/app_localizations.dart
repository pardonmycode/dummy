import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Widgetly'**
  String get appName;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @widgets.
  ///
  /// In en, this message translates to:
  /// **'Widgets'**
  String get widgets;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @openDetails.
  ///
  /// In en, this message translates to:
  /// **'Open Details'**
  String get openDetails;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @saveFavorite.
  ///
  /// In en, this message translates to:
  /// **'Save as Favorite'**
  String get saveFavorite;

  /// No description provided for @configure.
  ///
  /// In en, this message translates to:
  /// **'Configure'**
  String get configure;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @noConfigFor.
  ///
  /// In en, this message translates to:
  /// **'No configuration for {name}'**
  String noConfigFor(Object name);

  /// No description provided for @configFor.
  ///
  /// In en, this message translates to:
  /// **'Configuration: {name}'**
  String configFor(Object name);

  /// No description provided for @fitnessTemplate.
  ///
  /// In en, this message translates to:
  /// **'Fitness'**
  String get fitnessTemplate;

  /// No description provided for @fitnessTemplateDesc.
  ///
  /// In en, this message translates to:
  /// **'Workout & Health Widgets'**
  String get fitnessTemplateDesc;

  /// No description provided for @workTemplate.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get workTemplate;

  /// No description provided for @workTemplateDesc.
  ///
  /// In en, this message translates to:
  /// **'Productivity Widgets'**
  String get workTemplateDesc;

  /// No description provided for @weatherTemplate.
  ///
  /// In en, this message translates to:
  /// **'Weather & Environment'**
  String get weatherTemplate;

  /// No description provided for @weatherTemplateDesc.
  ///
  /// In en, this message translates to:
  /// **'Weather, UV & Air Quality'**
  String get weatherTemplateDesc;

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed: {error}'**
  String importFailed(Object error);

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @loginFailed.
  ///
  /// In en, this message translates to:
  /// **'Login failed: {error}'**
  String loginFailed(Object error);

  /// No description provided for @addWidget.
  ///
  /// In en, this message translates to:
  /// **'Add Widget'**
  String get addWidget;

  /// No description provided for @editDashboard.
  ///
  /// In en, this message translates to:
  /// **'Edit Dashboard'**
  String get editDashboard;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @sources.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get sources;

  /// No description provided for @myDashboard.
  ///
  /// In en, this message translates to:
  /// **'My Dashboard'**
  String get myDashboard;

  /// No description provided for @switchDashboard.
  ///
  /// In en, this message translates to:
  /// **'Switch Dashboard'**
  String get switchDashboard;

  /// No description provided for @sync.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get sync;

  /// No description provided for @templates.
  ///
  /// In en, this message translates to:
  /// **'Templates'**
  String get templates;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @redo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get redo;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @small.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get small;

  /// No description provided for @medium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get medium;

  /// No description provided for @large.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get large;

  /// No description provided for @renameDashboard.
  ///
  /// In en, this message translates to:
  /// **'Rename Dashboard'**
  String get renameDashboard;

  /// No description provided for @dashboardName.
  ///
  /// In en, this message translates to:
  /// **'Dashboard name'**
  String get dashboardName;

  /// No description provided for @newDashboard.
  ///
  /// In en, this message translates to:
  /// **'New Dashboard'**
  String get newDashboard;

  /// No description provided for @dashboards.
  ///
  /// In en, this message translates to:
  /// **'Dashboards'**
  String get dashboards;

  /// No description provided for @addWidgets.
  ///
  /// In en, this message translates to:
  /// **'Add Widgets'**
  String get addWidgets;

  /// No description provided for @widgetCatalog.
  ///
  /// In en, this message translates to:
  /// **'Widget Catalog'**
  String get widgetCatalog;

  /// No description provided for @searchWidgets.
  ///
  /// In en, this message translates to:
  /// **'Search widgets...'**
  String get searchWidgets;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @layoutCopied.
  ///
  /// In en, this message translates to:
  /// **'Layout copied'**
  String get layoutCopied;

  /// No description provided for @layoutImported.
  ///
  /// In en, this message translates to:
  /// **'Layout imported'**
  String get layoutImported;

  /// No description provided for @importLayout.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importLayout;

  /// No description provided for @layoutSynced.
  ///
  /// In en, this message translates to:
  /// **'Layout synced'**
  String get layoutSynced;

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed: {error}'**
  String syncFailed(Object error);

  /// No description provided for @fitnessTemplateApplied.
  ///
  /// In en, this message translates to:
  /// **'Fitness template applied'**
  String get fitnessTemplateApplied;

  /// No description provided for @workTemplateApplied.
  ///
  /// In en, this message translates to:
  /// **'Work template applied'**
  String get workTemplateApplied;

  /// No description provided for @weatherTemplateApplied.
  ///
  /// In en, this message translates to:
  /// **'Weather template applied'**
  String get weatherTemplateApplied;

  /// No description provided for @noWeatherData.
  ///
  /// In en, this message translates to:
  /// **'No weather data available'**
  String get noWeatherData;

  /// No description provided for @offlineCached.
  ///
  /// In en, this message translates to:
  /// **'Offline - cached data'**
  String get offlineCached;

  /// No description provided for @stepsLabel.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get stepsLabel;

  /// No description provided for @goalLabel.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get goalLabel;

  /// No description provided for @distanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get distanceLabel;

  /// No description provided for @caloriesLabel.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get caloriesLabel;

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'day streak'**
  String get streakDays;

  /// No description provided for @proteinConsumed.
  ///
  /// In en, this message translates to:
  /// **'consumed of'**
  String get proteinConsumed;

  /// No description provided for @goalReached.
  ///
  /// In en, this message translates to:
  /// **'Goal reached! 🎉'**
  String get goalReached;

  /// No description provided for @remainingLabel.
  ///
  /// In en, this message translates to:
  /// **'remaining'**
  String get remainingLabel;

  /// No description provided for @moreMeals.
  ///
  /// In en, this message translates to:
  /// **'more meals'**
  String get moreMeals;

  /// No description provided for @waterConsumed.
  ///
  /// In en, this message translates to:
  /// **'consumed of'**
  String get waterConsumed;

  /// No description provided for @addWater.
  ///
  /// In en, this message translates to:
  /// **'Add 250ml'**
  String get addWater;

  /// No description provided for @sleepGoal.
  ///
  /// In en, this message translates to:
  /// **'sleep of'**
  String get sleepGoal;

  /// No description provided for @qualityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quality'**
  String get qualityLabel;

  /// No description provided for @currentWeight.
  ///
  /// In en, this message translates to:
  /// **'Current weight'**
  String get currentWeight;

  /// No description provided for @weightLoss.
  ///
  /// In en, this message translates to:
  /// **'Weight loss'**
  String get weightLoss;

  /// No description provided for @weightGain.
  ///
  /// In en, this message translates to:
  /// **'Weight gain'**
  String get weightGain;

  /// No description provided for @lastChange.
  ///
  /// In en, this message translates to:
  /// **'Last change'**
  String get lastChange;

  /// No description provided for @todayBriefing.
  ///
  /// In en, this message translates to:
  /// **'Today\'s briefing'**
  String get todayBriefing;

  /// No description provided for @weatherToday.
  ///
  /// In en, this message translates to:
  /// **'Today\'s weather'**
  String get weatherToday;

  /// No description provided for @appointmentsLabel.
  ///
  /// In en, this message translates to:
  /// **'Appointments'**
  String get appointmentsLabel;

  /// No description provided for @tasksToday.
  ///
  /// In en, this message translates to:
  /// **'Tasks today'**
  String get tasksToday;

  /// No description provided for @newsLabel.
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get newsLabel;

  /// No description provided for @noEventsFound.
  ///
  /// In en, this message translates to:
  /// **'No events found'**
  String get noEventsFound;

  /// No description provided for @tryAgainLater.
  ///
  /// In en, this message translates to:
  /// **'Try again later'**
  String get tryAgainLater;

  /// No description provided for @loadingDepartures.
  ///
  /// In en, this message translates to:
  /// **'Loading departures...'**
  String get loadingDepartures;

  /// No description provided for @errorLoadingDepartures.
  ///
  /// In en, this message translates to:
  /// **'Error loading departures'**
  String get errorLoadingDepartures;

  /// No description provided for @errorLoadingCourses.
  ///
  /// In en, this message translates to:
  /// **'Error loading courses'**
  String get errorLoadingCourses;

  /// No description provided for @noDeparturesSoon.
  ///
  /// In en, this message translates to:
  /// **'No departures soon'**
  String get noDeparturesSoon;

  /// No description provided for @noDeparturesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No departures available'**
  String get noDeparturesAvailable;

  /// No description provided for @nextDeparture.
  ///
  /// In en, this message translates to:
  /// **'Next departure'**
  String get nextDeparture;

  /// No description provided for @currentLabel.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get currentLabel;

  /// No description provided for @upcomingLabel.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcomingLabel;

  /// No description provided for @freeSlots.
  ///
  /// In en, this message translates to:
  /// **'Free time slots'**
  String get freeSlots;

  /// No description provided for @todayLabel.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayLabel;

  /// No description provided for @eventsLabel.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get eventsLabel;

  /// No description provided for @eatenToday.
  ///
  /// In en, this message translates to:
  /// **'eaten today'**
  String get eatenToday;

  /// No description provided for @remainingToGoal.
  ///
  /// In en, this message translates to:
  /// **'remaining to goal'**
  String get remainingToGoal;

  /// No description provided for @watchlistLabel.
  ///
  /// In en, this message translates to:
  /// **'Watchlist'**
  String get watchlistLabel;

  /// No description provided for @lastLabel.
  ///
  /// In en, this message translates to:
  /// **'Last'**
  String get lastLabel;

  /// No description provided for @maxLabel.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get maxLabel;

  /// No description provided for @restingLabel.
  ///
  /// In en, this message translates to:
  /// **'Resting'**
  String get restingLabel;

  /// No description provided for @bodyFatLabel.
  ///
  /// In en, this message translates to:
  /// **'Body fat'**
  String get bodyFatLabel;

  /// No description provided for @takingOff.
  ///
  /// In en, this message translates to:
  /// **'decreasing'**
  String get takingOff;

  /// No description provided for @comingOff.
  ///
  /// In en, this message translates to:
  /// **'improving'**
  String get comingOff;

  /// No description provided for @stableLabel.
  ///
  /// In en, this message translates to:
  /// **'stable'**
  String get stableLabel;

  /// No description provided for @moodGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get moodGood;

  /// No description provided for @moodNeutral.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get moodNeutral;

  /// No description provided for @moodBad.
  ///
  /// In en, this message translates to:
  /// **'Bad'**
  String get moodBad;

  /// No description provided for @highPriority.
  ///
  /// In en, this message translates to:
  /// **'Important'**
  String get highPriority;

  /// No description provided for @budgetSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get budgetSpent;

  /// No description provided for @budgetRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get budgetRemaining;

  /// No description provided for @categoriesLabel.
  ///
  /// In en, this message translates to:
  /// **'Expenses by category'**
  String get categoriesLabel;

  /// No description provided for @loadingBudget.
  ///
  /// In en, this message translates to:
  /// **'Loading budget...'**
  String get loadingBudget;

  /// No description provided for @budgetLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading budget...'**
  String get budgetLoading;

  /// No description provided for @budgetError.
  ///
  /// In en, this message translates to:
  /// **'Error loading budget'**
  String get budgetError;

  /// No description provided for @budgetEmpty.
  ///
  /// In en, this message translates to:
  /// **'No budget data available'**
  String get budgetEmpty;

  /// No description provided for @budgetRemainingLabel.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get budgetRemainingLabel;

  /// No description provided for @budgetSpentLabel.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get budgetSpentLabel;

  /// No description provided for @budgetByCategory.
  ///
  /// In en, this message translates to:
  /// **'Expenses by category'**
  String get budgetByCategory;

  /// No description provided for @budgetRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent transactions'**
  String get budgetRecent;

  /// No description provided for @waterOf.
  ///
  /// In en, this message translates to:
  /// **'of'**
  String get waterOf;

  /// No description provided for @waterAdd.
  ///
  /// In en, this message translates to:
  /// **'+ 250ml'**
  String get waterAdd;

  /// No description provided for @screenTimeHours.
  ///
  /// In en, this message translates to:
  /// **'h'**
  String get screenTimeHours;

  /// No description provided for @screenTimeMinutes.
  ///
  /// In en, this message translates to:
  /// **'m'**
  String get screenTimeMinutes;

  /// No description provided for @proteinOf.
  ///
  /// In en, this message translates to:
  /// **'of'**
  String get proteinOf;

  /// No description provided for @proteinUnit.
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get proteinUnit;

  /// No description provided for @partiesNoEvents.
  ///
  /// In en, this message translates to:
  /// **'No events found'**
  String get partiesNoEvents;

  /// No description provided for @partiesTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again later'**
  String get partiesTryAgain;

  /// No description provided for @notesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notes'**
  String get notesEmpty;

  /// No description provided for @caloriesOf.
  ///
  /// In en, this message translates to:
  /// **'of'**
  String get caloriesOf;

  /// No description provided for @caloriesUnit.
  ///
  /// In en, this message translates to:
  /// **'kcal'**
  String get caloriesUnit;

  /// No description provided for @newsLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading news...'**
  String get newsLoading;

  /// No description provided for @newsError.
  ///
  /// In en, this message translates to:
  /// **'Error loading news'**
  String get newsError;

  /// No description provided for @newsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No news available'**
  String get newsEmpty;

  /// No description provided for @newsSeparator.
  ///
  /// In en, this message translates to:
  /// **' • '**
  String get newsSeparator;

  /// No description provided for @distanceKm.
  ///
  /// In en, this message translates to:
  /// **'km'**
  String get distanceKm;

  /// No description provided for @distanceKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Keep going! 🚶'**
  String get distanceKeepGoing;

  /// No description provided for @briefingAiSummary.
  ///
  /// In en, this message translates to:
  /// **'AI Summary'**
  String get briefingAiSummary;

  /// No description provided for @sleepOf.
  ///
  /// In en, this message translates to:
  /// **'of'**
  String get sleepOf;

  /// No description provided for @sleepHours.
  ///
  /// In en, this message translates to:
  /// **'h'**
  String get sleepHours;

  /// No description provided for @activeMinutesOf.
  ///
  /// In en, this message translates to:
  /// **'of'**
  String get activeMinutesOf;

  /// No description provided for @activeMinutesMin.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get activeMinutesMin;

  /// No description provided for @activeMinutesKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Keep going! 🏃'**
  String get activeMinutesKeepGoing;

  /// No description provided for @metricOf.
  ///
  /// In en, this message translates to:
  /// **'of'**
  String get metricOf;

  /// No description provided for @metricKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Keep going! 💪'**
  String get metricKeepGoing;

  /// No description provided for @calendarNoEvents.
  ///
  /// In en, this message translates to:
  /// **'No events today'**
  String get calendarNoEvents;

  /// No description provided for @calendarFreeSlots.
  ///
  /// In en, this message translates to:
  /// **'Free time slots'**
  String get calendarFreeSlots;

  /// No description provided for @tasksTodayLabel.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tasksTodayLabel;

  /// No description provided for @tasksEmpty.
  ///
  /// In en, this message translates to:
  /// **'No tasks for today'**
  String get tasksEmpty;

  /// No description provided for @moodToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get moodToday;

  /// No description provided for @stepsGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get stepsGoalLabel;

  /// No description provided for @stepsDistanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get stepsDistanceLabel;

  /// No description provided for @stepsCaloriesLabel.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get stepsCaloriesLabel;

  /// No description provided for @sugarOf.
  ///
  /// In en, this message translates to:
  /// **'of'**
  String get sugarOf;

  /// No description provided for @sugarUnit.
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get sugarUnit;

  /// No description provided for @stocksLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading prices...'**
  String get stocksLoading;

  /// No description provided for @stocksError.
  ///
  /// In en, this message translates to:
  /// **'Error loading prices'**
  String get stocksError;

  /// No description provided for @stocksEmpty.
  ///
  /// In en, this message translates to:
  /// **'Watchlist is empty'**
  String get stocksEmpty;

  /// No description provided for @stocksWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Watchlist'**
  String get stocksWatchlist;

  /// No description provided for @stocksNoSymbols.
  ///
  /// In en, this message translates to:
  /// **'No symbols in watchlist'**
  String get stocksNoSymbols;

  /// No description provided for @weightCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get weightCurrent;

  /// No description provided for @weightGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get weightGoal;

  /// No description provided for @heartRateCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get heartRateCurrent;

  /// No description provided for @heartRateBpm.
  ///
  /// In en, this message translates to:
  /// **'bpm'**
  String get heartRateBpm;

  /// No description provided for @heartRateResting.
  ///
  /// In en, this message translates to:
  /// **'Resting heart rate'**
  String get heartRateResting;

  /// No description provided for @heartRateMax.
  ///
  /// In en, this message translates to:
  /// **'Max today'**
  String get heartRateMax;

  /// No description provided for @fatOf.
  ///
  /// In en, this message translates to:
  /// **'of'**
  String get fatOf;

  /// No description provided for @fatUnit.
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get fatUnit;

  /// No description provided for @stressToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get stressToday;

  /// No description provided for @medicationsToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get medicationsToday;

  /// No description provided for @medicationsNext.
  ///
  /// In en, this message translates to:
  /// **'Next up'**
  String get medicationsNext;

  /// No description provided for @opnvLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading departures...'**
  String get opnvLoading;

  /// No description provided for @opnvError.
  ///
  /// In en, this message translates to:
  /// **'Error loading departures'**
  String get opnvError;

  /// No description provided for @opnvEmpty.
  ///
  /// In en, this message translates to:
  /// **'No departures available'**
  String get opnvEmpty;

  /// No description provided for @opnvSoon.
  ///
  /// In en, this message translates to:
  /// **'No departures soon'**
  String get opnvSoon;

  /// No description provided for @customKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Keep going! 💪'**
  String get customKeepGoing;

  /// No description provided for @fiberOf.
  ///
  /// In en, this message translates to:
  /// **'of'**
  String get fiberOf;

  /// No description provided for @fiberUnit.
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get fiberUnit;

  /// No description provided for @nutrientOf.
  ///
  /// In en, this message translates to:
  /// **'of'**
  String get nutrientOf;

  /// No description provided for @caffeineOf.
  ///
  /// In en, this message translates to:
  /// **'of'**
  String get caffeineOf;

  /// No description provided for @caffeineUnit.
  ///
  /// In en, this message translates to:
  /// **'mg'**
  String get caffeineUnit;

  /// No description provided for @carbsOf.
  ///
  /// In en, this message translates to:
  /// **'of'**
  String get carbsOf;

  /// No description provided for @carbsToGoal.
  ///
  /// In en, this message translates to:
  /// **'to goal'**
  String get carbsToGoal;

  /// No description provided for @carbsEaten.
  ///
  /// In en, this message translates to:
  /// **'eaten today'**
  String get carbsEaten;

  /// No description provided for @caffeineDrink.
  ///
  /// In en, this message translates to:
  /// **'Getränk'**
  String get caffeineDrink;

  /// No description provided for @caloriesMealName.
  ///
  /// In en, this message translates to:
  /// **'Meal'**
  String get caloriesMealName;

  /// No description provided for @calendarEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get calendarEvent;

  /// No description provided for @calendarAllday.
  ///
  /// In en, this message translates to:
  /// **'All day'**
  String get calendarAllday;

  /// No description provided for @activityName.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activityName;

  /// No description provided for @appointmentName.
  ///
  /// In en, this message translates to:
  /// **'Appointment'**
  String get appointmentName;

  /// No description provided for @taskName.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get taskName;

  /// No description provided for @newsItem.
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get newsItem;

  /// No description provided for @monthName.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get monthName;

  /// No description provided for @categoryName.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryName;

  /// No description provided for @transactionName.
  ///
  /// In en, this message translates to:
  /// **'Transaction'**
  String get transactionName;

  /// No description provided for @myTracker.
  ///
  /// In en, this message translates to:
  /// **'My Tracker'**
  String get myTracker;

  /// No description provided for @units.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get units;

  /// No description provided for @entryName.
  ///
  /// In en, this message translates to:
  /// **'Entry'**
  String get entryName;

  /// No description provided for @fiberTip.
  ///
  /// In en, this message translates to:
  /// **'More fruits and vegetables help!'**
  String get fiberTip;

  /// No description provided for @heartRateImproving.
  ///
  /// In en, this message translates to:
  /// **'Resting heart rate improving'**
  String get heartRateImproving;

  /// No description provided for @heartRateStable.
  ///
  /// In en, this message translates to:
  /// **'Resting heart rate stable'**
  String get heartRateStable;

  /// No description provided for @medicationsNoneToday.
  ///
  /// In en, this message translates to:
  /// **'No medications for today'**
  String get medicationsNoneToday;

  /// No description provided for @medicationName.
  ///
  /// In en, this message translates to:
  /// **'Medication'**
  String get medicationName;

  /// No description provided for @supplementName.
  ///
  /// In en, this message translates to:
  /// **'Supplement'**
  String get supplementName;

  /// No description provided for @moodVeryBad.
  ///
  /// In en, this message translates to:
  /// **'Very bad'**
  String get moodVeryBad;

  /// No description provided for @moodVeryGood.
  ///
  /// In en, this message translates to:
  /// **'Very good'**
  String get moodVeryGood;

  /// No description provided for @newsForYou.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get newsForYou;

  /// No description provided for @newsTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get newsTitle;

  /// No description provided for @newsBreaking.
  ///
  /// In en, this message translates to:
  /// **'BREAKING'**
  String get newsBreaking;

  /// No description provided for @opnvStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get opnvStop;

  /// No description provided for @opnvLine.
  ///
  /// In en, this message translates to:
  /// **'Line'**
  String get opnvLine;

  /// No description provided for @opnvCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get opnvCancelled;

  /// No description provided for @screenTimeApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get screenTimeApp;

  /// No description provided for @sleepQualityGood.
  ///
  /// In en, this message translates to:
  /// **'Good sleep quality'**
  String get sleepQualityGood;

  /// No description provided for @sleepQualityImprove.
  ///
  /// In en, this message translates to:
  /// **'Room for improvement'**
  String get sleepQualityImprove;

  /// No description provided for @stocksTicker.
  ///
  /// In en, this message translates to:
  /// **'TICKER'**
  String get stocksTicker;

  /// No description provided for @stressLow.
  ///
  /// In en, this message translates to:
  /// **'Low stress'**
  String get stressLow;

  /// No description provided for @stressModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate stress'**
  String get stressModerate;

  /// No description provided for @stressHigh.
  ///
  /// In en, this message translates to:
  /// **'High stress'**
  String get stressHigh;

  /// No description provided for @weightStable.
  ///
  /// In en, this message translates to:
  /// **'Weight stable'**
  String get weightStable;

  /// No description provided for @screenTimeGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal: {goal}h'**
  String screenTimeGoal(Object goal);

  /// No description provided for @proteinRemaining.
  ///
  /// In en, this message translates to:
  /// **'Still {remaining}g'**
  String proteinRemaining(Object remaining);

  /// No description provided for @proteinMeal.
  ///
  /// In en, this message translates to:
  /// **'+{amount}g'**
  String proteinMeal(Object amount);

  /// No description provided for @caloriesMeal.
  ///
  /// In en, this message translates to:
  /// **'Meal'**
  String get caloriesMeal;

  /// No description provided for @distanceGoal.
  ///
  /// In en, this message translates to:
  /// **'{goal}km'**
  String distanceGoal(Object goal);

  /// No description provided for @sleepRemaining.
  ///
  /// In en, this message translates to:
  /// **'Still {remaining}h'**
  String sleepRemaining(Object remaining);

  /// No description provided for @activeMinutesRemaining.
  ///
  /// In en, this message translates to:
  /// **'Still {remaining}min'**
  String activeMinutesRemaining(Object remaining);

  /// No description provided for @activeMinutesValue.
  ///
  /// In en, this message translates to:
  /// **'{amount} min'**
  String activeMinutesValue(Object amount);

  /// No description provided for @metricRemaining.
  ///
  /// In en, this message translates to:
  /// **'Still {remaining} {unit}'**
  String metricRemaining(Object remaining, Object unit);

  /// No description provided for @metricAdd.
  ///
  /// In en, this message translates to:
  /// **'+{amount} {unit}'**
  String metricAdd(Object amount, Object unit);

  /// No description provided for @stepsStreak.
  ///
  /// In en, this message translates to:
  /// **'{streak} day streak'**
  String stepsStreak(Object streak);

  /// No description provided for @sugarRemaining.
  ///
  /// In en, this message translates to:
  /// **'Still {remaining}g'**
  String sugarRemaining(Object remaining);

  /// No description provided for @sugarMeal.
  ///
  /// In en, this message translates to:
  /// **'+{amount}g'**
  String sugarMeal(Object amount);

  /// No description provided for @fatRemaining.
  ///
  /// In en, this message translates to:
  /// **'Still {remaining}g'**
  String fatRemaining(Object remaining);

  /// No description provided for @fatMeal.
  ///
  /// In en, this message translates to:
  /// **'+{amount}g'**
  String fatMeal(Object amount);

  /// No description provided for @customCurrent.
  ///
  /// In en, this message translates to:
  /// **'{current} {unit}'**
  String customCurrent(Object current, Object unit);

  /// No description provided for @customOf.
  ///
  /// In en, this message translates to:
  /// **'of {goal} {unit}'**
  String customOf(Object goal, Object unit);

  /// No description provided for @customRemaining.
  ///
  /// In en, this message translates to:
  /// **'Still {remaining} {unit}'**
  String customRemaining(Object remaining, Object unit);

  /// No description provided for @customAdd.
  ///
  /// In en, this message translates to:
  /// **'+{amount}'**
  String customAdd(Object amount);

  /// No description provided for @fiberRemaining.
  ///
  /// In en, this message translates to:
  /// **'Still {remaining}g'**
  String fiberRemaining(Object remaining);

  /// No description provided for @fiberMeal.
  ///
  /// In en, this message translates to:
  /// **'+{amount}g'**
  String fiberMeal(Object amount);

  /// No description provided for @nutrientRemaining.
  ///
  /// In en, this message translates to:
  /// **'Still {remaining}{unit}'**
  String nutrientRemaining(Object remaining, Object unit);

  /// No description provided for @nutrientStreak.
  ///
  /// In en, this message translates to:
  /// **'{streak} day streak'**
  String nutrientStreak(Object streak);

  /// No description provided for @nutrientMeal.
  ///
  /// In en, this message translates to:
  /// **'+{amount}{unit}'**
  String nutrientMeal(Object amount, Object unit);

  /// No description provided for @caffeineRemaining.
  ///
  /// In en, this message translates to:
  /// **'Still {remaining}mg'**
  String caffeineRemaining(Object remaining);

  /// No description provided for @caffeineAdd.
  ///
  /// In en, this message translates to:
  /// **'{amount} mg'**
  String caffeineAdd(Object amount);

  /// No description provided for @carbsRemaining.
  ///
  /// In en, this message translates to:
  /// **'Still {remaining}g'**
  String carbsRemaining(Object remaining);

  /// No description provided for @caffeineCups.
  ///
  /// In en, this message translates to:
  /// **'ca. {cups} weitere Tassen'**
  String caffeineCups(Object cups);

  /// No description provided for @caloriesBurned.
  ///
  /// In en, this message translates to:
  /// **'Burned today: {burned} kcal'**
  String caloriesBurned(Object burned);

  /// No description provided for @fatMeals.
  ///
  /// In en, this message translates to:
  /// **'ca. {meals} more meals'**
  String fatMeals(Object meals);

  /// No description provided for @opnvDelay.
  ///
  /// In en, this message translates to:
  /// **'+{delay} min'**
  String opnvDelay(Object delay);

  /// No description provided for @opnvPlatform.
  ///
  /// In en, this message translates to:
  /// **'Platform {platform}'**
  String opnvPlatform(Object platform);

  /// No description provided for @sugarSpoons.
  ///
  /// In en, this message translates to:
  /// **'ca. {spoons} more spoons'**
  String sugarSpoons(Object spoons);

  /// No description provided for @tasksCompleted.
  ///
  /// In en, this message translates to:
  /// **'{completed}/{total} done'**
  String tasksCompleted(Object completed, Object total);

  /// No description provided for @weightToGoal.
  ///
  /// In en, this message translates to:
  /// **'Still {kg} kg to lose'**
  String weightToGoal(Object kg);

  /// No description provided for @steps_label.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get steps_label;

  /// No description provided for @source.
  ///
  /// In en, this message translates to:
  /// **'Source: {name}'**
  String source(Object name);

  /// No description provided for @widgetType.
  ///
  /// In en, this message translates to:
  /// **'Widget: {type}'**
  String widgetType(String type);

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @errorLoading.
  ///
  /// In en, this message translates to:
  /// **'Error loading'**
  String get errorLoading;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get noData;

  /// No description provided for @pleaseEnter.
  ///
  /// In en, this message translates to:
  /// **'Please enter'**
  String get pleaseEnter;

  /// No description provided for @invalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Invalid number'**
  String get invalidNumber;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMore;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @sourceLabel.
  ///
  /// In en, this message translates to:
  /// **'Source: '**
  String get sourceLabel;

  /// No description provided for @shareLayout.
  ///
  /// In en, this message translates to:
  /// **'Share layout'**
  String get shareLayout;

  /// No description provided for @importLayoutTooltip.
  ///
  /// In en, this message translates to:
  /// **'Import layout'**
  String get importLayoutTooltip;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @noAccountYet.
  ///
  /// In en, this message translates to:
  /// **'No account yet? Register'**
  String get noAccountYet;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Log in'**
  String get alreadyHaveAccount;

  /// No description provided for @invalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password'**
  String get invalidCredentials;

  /// No description provided for @emailAlreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered'**
  String get emailAlreadyRegistered;

  /// No description provided for @invalidLoginInput.
  ///
  /// In en, this message translates to:
  /// **'Please check your input. New passwords need at least 8 characters.'**
  String get invalidLoginInput;

  /// No description provided for @tooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a minute.'**
  String get tooManyAttempts;

  /// No description provided for @serverUnreachable.
  ///
  /// In en, this message translates to:
  /// **'The server cannot be reached right now'**
  String get serverUnreachable;

  /// No description provided for @addEntryFor.
  ///
  /// In en, this message translates to:
  /// **'Add entry: {name}'**
  String addEntryFor(String name);

  /// No description provided for @entrySaveFailed.
  ///
  /// In en, this message translates to:
  /// **'The entry could not be saved'**
  String get entrySaveFailed;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @importLayoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Import layout'**
  String get importLayoutTitle;

  /// No description provided for @pasteLayoutHint.
  ///
  /// In en, this message translates to:
  /// **'Paste the layout JSON here'**
  String get pasteLayoutHint;

  /// No description provided for @errorLoadingDashboard.
  ///
  /// In en, this message translates to:
  /// **'The dashboard could not be loaded: {error}'**
  String errorLoadingDashboard(String error);

  /// No description provided for @openMap.
  ///
  /// In en, this message translates to:
  /// **'Open map'**
  String get openMap;

  /// No description provided for @mapAttribution.
  ///
  /// In en, this message translates to:
  /// **'OpenStreetMap contributors'**
  String get mapAttribution;

  /// No description provided for @widgetCardSemantics.
  ///
  /// In en, this message translates to:
  /// **'{name} widget, {state}'**
  String widgetCardSemantics(String name, String state);

  /// No description provided for @stateLoading.
  ///
  /// In en, this message translates to:
  /// **'loading'**
  String get stateLoading;

  /// No description provided for @stateReady.
  ///
  /// In en, this message translates to:
  /// **'up to date'**
  String get stateReady;

  /// No description provided for @stateStale.
  ///
  /// In en, this message translates to:
  /// **'showing saved data'**
  String get stateStale;

  /// No description provided for @stateEmpty.
  ///
  /// In en, this message translates to:
  /// **'no data'**
  String get stateEmpty;

  /// No description provided for @stateError.
  ///
  /// In en, this message translates to:
  /// **'error'**
  String get stateError;

  /// No description provided for @progressSemantics.
  ///
  /// In en, this message translates to:
  /// **'{percent} percent of goal'**
  String progressSemantics(int percent);

  /// No description provided for @moveWidgetHint.
  ///
  /// In en, this message translates to:
  /// **'Hold and drag to move'**
  String get moveWidgetHint;

  /// No description provided for @duplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicate;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountWarning.
  ///
  /// In en, this message translates to:
  /// **'All your data will be deleted: dashboards, tracker entries and AI results. This cannot be undone. Enter your password to confirm.'**
  String get deleteAccountWarning;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get deleteAccountConfirm;

  /// No description provided for @wrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong password'**
  String get wrongPassword;

  /// No description provided for @deleteAccountFailed.
  ///
  /// In en, this message translates to:
  /// **'The account could not be deleted: {error}'**
  String deleteAccountFailed(Object error);

  /// No description provided for @widgetGone.
  ///
  /// In en, this message translates to:
  /// **'This widget no longer exists.'**
  String get widgetGone;

  /// No description provided for @widgetUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated: {time}'**
  String widgetUpdated(String time);

  /// No description provided for @weightToGain.
  ///
  /// In en, this message translates to:
  /// **'Still {kg} kg to gain'**
  String weightToGain(String kg);

  /// No description provided for @bodyFatRising.
  ///
  /// In en, this message translates to:
  /// **'Body fat rising'**
  String get bodyFatRising;

  /// No description provided for @heartRateRising.
  ///
  /// In en, this message translates to:
  /// **'Resting heart rate rising'**
  String get heartRateRising;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

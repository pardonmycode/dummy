// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Widgetly';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get widgets => 'Widgets';

  @override
  String get settings => 'Settings';

  @override
  String get theme => 'Theme';

  @override
  String get language => 'Language';

  @override
  String get account => 'Account';

  @override
  String get openDetails => 'Open Details';

  @override
  String get share => 'Share';

  @override
  String get saveFavorite => 'Save as Favorite';

  @override
  String get configure => 'Configure';

  @override
  String get remove => 'Remove';

  @override
  String noConfigFor(Object name) {
    return 'No configuration for $name';
  }

  @override
  String configFor(Object name) {
    return 'Configuration: $name';
  }

  @override
  String get fitnessTemplate => 'Fitness';

  @override
  String get fitnessTemplateDesc => 'Workout & Health Widgets';

  @override
  String get workTemplate => 'Work';

  @override
  String get workTemplateDesc => 'Productivity Widgets';

  @override
  String get weatherTemplate => 'Weather & Environment';

  @override
  String get weatherTemplateDesc => 'Weather, UV & Air Quality';

  @override
  String importFailed(Object error) {
    return 'Import failed: $error';
  }

  @override
  String get login => 'Login';

  @override
  String loginFailed(Object error) {
    return 'Login failed: $error';
  }

  @override
  String get addWidget => 'Add Widget';

  @override
  String get editDashboard => 'Edit Dashboard';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get loading => 'Loading...';

  @override
  String get error => 'Error';

  @override
  String get retry => 'Retry';

  @override
  String get refresh => 'Refresh';

  @override
  String get sources => 'Sources';

  @override
  String get myDashboard => 'My Dashboard';

  @override
  String get switchDashboard => 'Switch Dashboard';

  @override
  String get sync => 'Sync';

  @override
  String get templates => 'Templates';

  @override
  String get undo => 'Undo';

  @override
  String get redo => 'Redo';

  @override
  String get done => 'Done';

  @override
  String get edit => 'Edit';

  @override
  String get small => 'Small';

  @override
  String get medium => 'Medium';

  @override
  String get large => 'Large';

  @override
  String get renameDashboard => 'Rename Dashboard';

  @override
  String get dashboardName => 'Dashboard name';

  @override
  String get newDashboard => 'New Dashboard';

  @override
  String get dashboards => 'Dashboards';

  @override
  String get addWidgets => 'Add Widgets';

  @override
  String get widgetCatalog => 'Widget Catalog';

  @override
  String get searchWidgets => 'Search widgets...';

  @override
  String get all => 'All';

  @override
  String get preview => 'Preview';

  @override
  String get close => 'Close';

  @override
  String get add => 'Add';

  @override
  String get layoutCopied => 'Layout copied';

  @override
  String get layoutImported => 'Layout imported';

  @override
  String get importLayout => 'Import';

  @override
  String get layoutSynced => 'Layout synced';

  @override
  String syncFailed(Object error) {
    return 'Sync failed: $error';
  }

  @override
  String get fitnessTemplateApplied => 'Fitness template applied';

  @override
  String get workTemplateApplied => 'Work template applied';

  @override
  String get weatherTemplateApplied => 'Weather template applied';

  @override
  String get noWeatherData => 'No weather data available';

  @override
  String get offlineCached => 'Offline - cached data';

  @override
  String get stepsLabel => 'Steps';

  @override
  String get goalLabel => 'Goal';

  @override
  String get distanceLabel => 'Distance';

  @override
  String get caloriesLabel => 'Calories';

  @override
  String get streakDays => 'day streak';

  @override
  String get proteinConsumed => 'consumed of';

  @override
  String get goalReached => 'Goal reached! 🎉';

  @override
  String get remainingLabel => 'remaining';

  @override
  String get moreMeals => 'more meals';

  @override
  String get waterConsumed => 'consumed of';

  @override
  String get addWater => 'Add 250ml';

  @override
  String get sleepGoal => 'sleep of';

  @override
  String get qualityLabel => 'Quality';

  @override
  String get currentWeight => 'Current weight';

  @override
  String get weightLoss => 'Weight loss';

  @override
  String get weightGain => 'Weight gain';

  @override
  String get lastChange => 'Last change';

  @override
  String get todayBriefing => 'Today\'s briefing';

  @override
  String get weatherToday => 'Today\'s weather';

  @override
  String get appointmentsLabel => 'Appointments';

  @override
  String get tasksToday => 'Tasks today';

  @override
  String get newsLabel => 'News';

  @override
  String get noEventsFound => 'No events found';

  @override
  String get tryAgainLater => 'Try again later';

  @override
  String get loadingDepartures => 'Loading departures...';

  @override
  String get errorLoadingDepartures => 'Error loading departures';

  @override
  String get errorLoadingCourses => 'Error loading courses';

  @override
  String get noDeparturesSoon => 'No departures soon';

  @override
  String get noDeparturesAvailable => 'No departures available';

  @override
  String get nextDeparture => 'Next departure';

  @override
  String get currentLabel => 'Current';

  @override
  String get upcomingLabel => 'Upcoming';

  @override
  String get freeSlots => 'Free time slots';

  @override
  String get todayLabel => 'Today';

  @override
  String get eventsLabel => 'Events';

  @override
  String get eatenToday => 'eaten today';

  @override
  String get remainingToGoal => 'remaining to goal';

  @override
  String get watchlistLabel => 'Watchlist';

  @override
  String get lastLabel => 'Last';

  @override
  String get maxLabel => 'Max';

  @override
  String get restingLabel => 'Resting';

  @override
  String get bodyFatLabel => 'Body fat';

  @override
  String get takingOff => 'decreasing';

  @override
  String get comingOff => 'improving';

  @override
  String get stableLabel => 'stable';

  @override
  String get moodGood => 'Good';

  @override
  String get moodNeutral => 'Neutral';

  @override
  String get moodBad => 'Bad';

  @override
  String get highPriority => 'Important';

  @override
  String get budgetSpent => 'Spent';

  @override
  String get budgetRemaining => 'Remaining';

  @override
  String get categoriesLabel => 'Expenses by category';

  @override
  String get loadingBudget => 'Loading budget...';

  @override
  String get budgetLoading => 'Loading budget...';

  @override
  String get budgetError => 'Error loading budget';

  @override
  String get budgetEmpty => 'No budget data available';

  @override
  String get budgetRemainingLabel => 'Remaining';

  @override
  String get budgetSpentLabel => 'Spent';

  @override
  String get budgetByCategory => 'Expenses by category';

  @override
  String get budgetRecent => 'Recent transactions';

  @override
  String get waterOf => 'of';

  @override
  String get waterAdd => '+ 250ml';

  @override
  String get screenTimeHours => 'h';

  @override
  String get screenTimeMinutes => 'm';

  @override
  String get proteinOf => 'of';

  @override
  String get proteinUnit => 'g';

  @override
  String get partiesNoEvents => 'No events found';

  @override
  String get partiesTryAgain => 'Try again later';

  @override
  String get notesEmpty => 'No notes';

  @override
  String get caloriesOf => 'of';

  @override
  String get caloriesUnit => 'kcal';

  @override
  String get newsLoading => 'Loading news...';

  @override
  String get newsError => 'Error loading news';

  @override
  String get newsEmpty => 'No news available';

  @override
  String get newsSeparator => ' • ';

  @override
  String get distanceKm => 'km';

  @override
  String get distanceKeepGoing => 'Keep going! 🚶';

  @override
  String get briefingAiSummary => 'AI Summary';

  @override
  String get sleepOf => 'of';

  @override
  String get sleepHours => 'h';

  @override
  String get activeMinutesOf => 'of';

  @override
  String get activeMinutesMin => 'min';

  @override
  String get activeMinutesKeepGoing => 'Keep going! 🏃';

  @override
  String get metricOf => 'of';

  @override
  String get metricKeepGoing => 'Keep going! 💪';

  @override
  String get calendarNoEvents => 'No events today';

  @override
  String get calendarFreeSlots => 'Free time slots';

  @override
  String get tasksTodayLabel => 'Today';

  @override
  String get tasksEmpty => 'No tasks for today';

  @override
  String get moodToday => 'Today';

  @override
  String get stepsGoalLabel => 'Goal';

  @override
  String get stepsDistanceLabel => 'Distance';

  @override
  String get stepsCaloriesLabel => 'Calories';

  @override
  String get sugarOf => 'of';

  @override
  String get sugarUnit => 'g';

  @override
  String get stocksLoading => 'Loading prices...';

  @override
  String get stocksError => 'Error loading prices';

  @override
  String get stocksEmpty => 'Watchlist is empty';

  @override
  String get stocksWatchlist => 'Watchlist';

  @override
  String get stocksNoSymbols => 'No symbols in watchlist';

  @override
  String get weightCurrent => 'Current';

  @override
  String get weightGoal => 'Goal';

  @override
  String get heartRateCurrent => 'Current';

  @override
  String get heartRateBpm => 'bpm';

  @override
  String get heartRateResting => 'Resting heart rate';

  @override
  String get heartRateMax => 'Max today';

  @override
  String get fatOf => 'of';

  @override
  String get fatUnit => 'g';

  @override
  String get stressToday => 'Today';

  @override
  String get medicationsToday => 'Today';

  @override
  String get medicationsNext => 'Next up';

  @override
  String get opnvLoading => 'Loading departures...';

  @override
  String get opnvError => 'Error loading departures';

  @override
  String get opnvEmpty => 'No departures available';

  @override
  String get opnvSoon => 'No departures soon';

  @override
  String get customKeepGoing => 'Keep going! 💪';

  @override
  String get fiberOf => 'of';

  @override
  String get fiberUnit => 'g';

  @override
  String get nutrientOf => 'of';

  @override
  String get caffeineOf => 'of';

  @override
  String get caffeineUnit => 'mg';

  @override
  String get carbsOf => 'of';

  @override
  String get carbsToGoal => 'to goal';

  @override
  String get carbsEaten => 'eaten today';

  @override
  String get caffeineDrink => 'Getränk';

  @override
  String get caloriesMealName => 'Meal';

  @override
  String get calendarEvent => 'Event';

  @override
  String get calendarAllday => 'All day';

  @override
  String get activityName => 'Activity';

  @override
  String get appointmentName => 'Appointment';

  @override
  String get taskName => 'Task';

  @override
  String get newsItem => 'News';

  @override
  String get monthName => 'Month';

  @override
  String get categoryName => 'Category';

  @override
  String get transactionName => 'Transaction';

  @override
  String get myTracker => 'My Tracker';

  @override
  String get units => 'Units';

  @override
  String get entryName => 'Entry';

  @override
  String get fiberTip => 'More fruits and vegetables help!';

  @override
  String get heartRateImproving => 'Resting heart rate improving';

  @override
  String get heartRateStable => 'Resting heart rate stable';

  @override
  String get medicationsNoneToday => 'No medications for today';

  @override
  String get medicationName => 'Medication';

  @override
  String get supplementName => 'Supplement';

  @override
  String get moodVeryBad => 'Very bad';

  @override
  String get moodVeryGood => 'Very good';

  @override
  String get newsForYou => 'For you';

  @override
  String get newsTitle => 'Title';

  @override
  String get newsBreaking => 'BREAKING';

  @override
  String get opnvStop => 'Stop';

  @override
  String get opnvLine => 'Line';

  @override
  String get opnvCancelled => 'Cancelled';

  @override
  String get screenTimeApp => 'App';

  @override
  String get sleepQualityGood => 'Good sleep quality';

  @override
  String get sleepQualityImprove => 'Room for improvement';

  @override
  String get stocksTicker => 'TICKER';

  @override
  String get stressLow => 'Low stress';

  @override
  String get stressModerate => 'Moderate stress';

  @override
  String get stressHigh => 'High stress';

  @override
  String get weightStable => 'Weight stable';

  @override
  String screenTimeGoal(Object goal) {
    return 'Goal: ${goal}h';
  }

  @override
  String proteinRemaining(Object remaining) {
    return 'Still ${remaining}g';
  }

  @override
  String proteinMeal(Object amount) {
    return '+${amount}g';
  }

  @override
  String get caloriesMeal => 'Meal';

  @override
  String distanceGoal(Object goal) {
    return '${goal}km';
  }

  @override
  String sleepRemaining(Object remaining) {
    return 'Still ${remaining}h';
  }

  @override
  String activeMinutesRemaining(Object remaining) {
    return 'Still ${remaining}min';
  }

  @override
  String activeMinutesValue(Object amount) {
    return '$amount min';
  }

  @override
  String metricRemaining(Object remaining, Object unit) {
    return 'Still $remaining $unit';
  }

  @override
  String metricAdd(Object amount, Object unit) {
    return '+$amount $unit';
  }

  @override
  String stepsStreak(Object streak) {
    return '$streak day streak';
  }

  @override
  String sugarRemaining(Object remaining) {
    return 'Still ${remaining}g';
  }

  @override
  String sugarMeal(Object amount) {
    return '+${amount}g';
  }

  @override
  String fatRemaining(Object remaining) {
    return 'Still ${remaining}g';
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
    return 'of $goal $unit';
  }

  @override
  String customRemaining(Object remaining, Object unit) {
    return 'Still $remaining $unit';
  }

  @override
  String customAdd(Object amount) {
    return '+$amount';
  }

  @override
  String fiberRemaining(Object remaining) {
    return 'Still ${remaining}g';
  }

  @override
  String fiberMeal(Object amount) {
    return '+${amount}g';
  }

  @override
  String nutrientRemaining(Object remaining, Object unit) {
    return 'Still $remaining$unit';
  }

  @override
  String nutrientStreak(Object streak) {
    return '$streak day streak';
  }

  @override
  String nutrientMeal(Object amount, Object unit) {
    return '+$amount$unit';
  }

  @override
  String caffeineRemaining(Object remaining) {
    return 'Still ${remaining}mg';
  }

  @override
  String caffeineAdd(Object amount) {
    return '$amount mg';
  }

  @override
  String carbsRemaining(Object remaining) {
    return 'Still ${remaining}g';
  }

  @override
  String caffeineCups(Object cups) {
    return 'ca. $cups weitere Tassen';
  }

  @override
  String caloriesBurned(Object burned) {
    return 'Burned today: $burned kcal';
  }

  @override
  String fatMeals(Object meals) {
    return 'ca. $meals more meals';
  }

  @override
  String opnvDelay(Object delay) {
    return '+$delay min';
  }

  @override
  String opnvPlatform(Object platform) {
    return 'Platform $platform';
  }

  @override
  String sugarSpoons(Object spoons) {
    return 'ca. $spoons more spoons';
  }

  @override
  String tasksCompleted(Object completed, Object total) {
    return '$completed/$total done';
  }

  @override
  String weightToGoal(Object kg) {
    return 'Still $kg kg to lose';
  }

  @override
  String get steps_label => 'Steps';

  @override
  String source(Object name) {
    return 'Source: $name';
  }

  @override
  String widgetType(String type) {
    return 'Widget: $type';
  }

  @override
  String get unknown => 'Unknown';

  @override
  String get errorLoading => 'Error loading';

  @override
  String get noData => 'No data';

  @override
  String get pleaseEnter => 'Please enter';

  @override
  String get invalidNumber => 'Invalid number';

  @override
  String get loadMore => 'Load more';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get sourceLabel => 'Source: ';

  @override
  String get shareLayout => 'Share layout';

  @override
  String get importLayoutTooltip => 'Import layout';

  @override
  String get name => 'Name';

  @override
  String get register => 'Register';

  @override
  String get logout => 'Log out';

  @override
  String get noAccountYet => 'No account yet? Register';

  @override
  String get alreadyHaveAccount => 'Already have an account? Log in';

  @override
  String get invalidCredentials => 'Wrong email or password';

  @override
  String get emailAlreadyRegistered => 'This email is already registered';

  @override
  String get invalidLoginInput =>
      'Please check your input. New passwords need at least 8 characters.';

  @override
  String get tooManyAttempts => 'Too many attempts. Please wait a minute.';

  @override
  String get serverUnreachable => 'The server cannot be reached right now';

  @override
  String addEntryFor(String name) {
    return 'Add entry: $name';
  }

  @override
  String get entrySaveFailed => 'The entry could not be saved';

  @override
  String get copy => 'Copy';

  @override
  String get importLayoutTitle => 'Import layout';

  @override
  String get pasteLayoutHint => 'Paste the layout JSON here';

  @override
  String errorLoadingDashboard(String error) {
    return 'The dashboard could not be loaded: $error';
  }

  @override
  String get openMap => 'Open map';

  @override
  String get mapAttribution => 'OpenStreetMap contributors';

  @override
  String widgetCardSemantics(String name, String state) {
    return '$name widget, $state';
  }

  @override
  String get stateLoading => 'loading';

  @override
  String get stateReady => 'up to date';

  @override
  String get stateStale => 'showing saved data';

  @override
  String get stateEmpty => 'no data';

  @override
  String get stateError => 'error';

  @override
  String progressSemantics(int percent) {
    return '$percent percent of goal';
  }

  @override
  String get moveWidgetHint => 'Hold and drag to move';

  @override
  String get duplicate => 'Duplicate';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountWarning =>
      'All your data will be deleted: dashboards, tracker entries and AI results. This cannot be undone. Enter your password to confirm.';

  @override
  String get deleteAccountConfirm => 'Delete permanently';

  @override
  String get wrongPassword => 'Wrong password';

  @override
  String deleteAccountFailed(Object error) {
    return 'The account could not be deleted: $error';
  }

  @override
  String get widgetGone => 'This widget no longer exists.';

  @override
  String widgetUpdated(String time) {
    return 'Updated: $time';
  }

  @override
  String weightToGain(String kg) {
    return 'Still $kg kg to gain';
  }

  @override
  String get bodyFatRising => 'Body fat rising';

  @override
  String get heartRateRising => 'Resting heart rate rising';
}

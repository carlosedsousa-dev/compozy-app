import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Every user-facing string owned by the localized surfaces.
///
/// The enum is the canonical key list: both locale switches are
/// exhaustive, so a key without an English or pt-BR value does not
/// compile.
enum AppStringKey {
  connectionChecking,
  connectionOnline,
  connectionOffline,
  connectionCheckingSemantics,
  connectionOnlineSemantics,
  connectionOfflineSemantics,
  connectionDetailsTooltip,
  setupTitle,
  setupSubtitle,
  setupDaemonAddress,
  setupClearAddress,
  setupValidateEmpty,
  setupValidateInvalidUrl,
  setupValidateScheme,
  setupValidateHost,
  setupAndroidHint,
  setupTesting,
  setupConnected,
  setupConnectionFailed,
  setupContinue,
  setupTestConnection,
  setupContinueOffline,
  setupUnexpectedResponse,
  setupTimeout,
  setupRefused,
  setupNotFound,
  setupNetworkError,
  setupTestFailed,
  connectionModalTitle,
  connectionClose,
  connectionStatusLabel,
  connectionBaseUrlLabel,
  connectionWorkspaceLabel,
  connectionCheckingShort,
  connectionStatusOnline,
  connectionStatusOffline,
  connectionNoWorkspace,
  connectionLastError,
  connectionDefaultError,
  connectionRetry,
  connectionOpenSettings,
  connectionDisconnect,
  connectionDisconnectTitle,
  connectionDisconnectBody,
  connectionCancel,
  connectionWorkspaceMulti,
  connectionWorkspaceNone,
  navSessions,
  navAgents,
  navLoops,
  navAutomations,
  workspaceMenuSemantics,
  openWorkspaceMenu,
  loadingWorkspace,
  noWorkspaceSelected,
  selectWorkspace,
  workspacesLabel,
  appearanceLabel,
  settingsLabel,
  openSettings,
  selectWorkspaceTitle,
  selectWorkspaceSubtitle,
  noWorkspaceTitle,
  noWorkspaceSubtitle,
  useWorkspace,
  settingsLanguageTitle,
  settingsLanguageDescription,
  languageSystem,
  languageSystemDetail,
  languageEnglish,
  languagePortuguese,
  settingsOnboardingTitle,
  settingsOnboardingDescription,
  settingsReplayOnboarding,
  onboardingSkip,
  onboardingNext,
  onboardingConnect,
  onboardingClose,
  onboardingDone,
  onboardingPage1Title,
  onboardingPage1Body,
  onboardingPage1Point1,
  onboardingPage1Point2,
  onboardingPage1Point3,
  onboardingPage2Title,
  onboardingPage2Body,
  onboardingSessionsBody,
  onboardingAgentsBody,
  onboardingLoopsBody,
  onboardingAutomationsBody,
  onboardingPage3Title,
  onboardingPage3Body,
  onboardingPage3Note,
  onboardingPageSemantics,
  onboardingSkipSemantics,
  settingsBack,
  settingsIndexSubtitle,
  settingsOpenCategory,
  settingsCategoryDaemon,
  settingsCategoryDaemonDetail,
  settingsCategoryAppearanceDetail,
  settingsCategoryLanguageDetail,
  settingsCategoryAbout,
  settingsCategoryAboutDetail,
  settingsDaemonSubtitle,
  settingsConnectionSection,
  settingsBaseUrlHint,
  settingsBaseUrlHelp,
  settingsBaseUrlRequired,
  settingsBaseUrlInvalid,
  settingsBaseUrlScheme,
  settingsBaseUrlHost,
  settingsEffectiveUrl,
  settingsTesting,
  settingsTestingConnectivity,
  settingsConnectionReachable,
  settingsConnectionFailed,
  settingsConnectionFailedDetail,
  settingsAuthSection,
  settingsApiTokenLabel,
  settingsApiTokenHint,
  settingsApiTokenHelp,
  settingsShowToken,
  settingsHideToken,
  settingsWorkspaceLabel,
  settingsWorkspaceIdLabel,
  settingsWorkspaceHint,
  settingsWorkspaceHelp,
  settingsWorkspaceAvailable,
  settingsWorkspaceUnavailable,
  settingsWorkspaceNone,
  settingsSave,
  settingsSaved,
  settingsReset,
  settingsResetTitle,
  settingsResetBody,
  settingsResetDone,
  settingsChangeUrlTitle,
  settingsChangeUrlBody,
  settingsChangeUrlConfirm,
  settingsAppearanceSubtitle,
  settingsThemeSection,
  settingsThemeHelp,
  themeDark,
  themeLight,
  themeSystem,
  settingsAboutSubtitle,
  settingsAboutVersion,
  settingsAboutLicense,
  settingsAboutLicenseNote,
  settingsAboutRepository,
  settingsAboutCopyLink,
  settingsAboutLinkCopied,
  settingsAboutDaemonVersion,
}

/// Typed string table. Call sites read getters (`context.strings.navSessions`),
/// so a missing translation is a compile error instead of a runtime fallback.
abstract class AppStrings {
  const AppStrings();

  /// Base delegate used by [MaterialApp.localizationsDelegates].
  static const LocalizationsDelegate<AppStrings> delegate =
      AppStringsDelegate();

  /// Resolves one key for this locale.
  String resolve(AppStringKey key);

  /// connectionChecking
  String get connectionChecking => resolve(AppStringKey.connectionChecking);

  /// connectionOnline
  String get connectionOnline => resolve(AppStringKey.connectionOnline);

  /// connectionOffline
  String get connectionOffline => resolve(AppStringKey.connectionOffline);

  /// connectionCheckingSemantics
  String get connectionCheckingSemantics =>
      resolve(AppStringKey.connectionCheckingSemantics);

  /// connectionOnlineSemantics
  String get connectionOnlineSemantics =>
      resolve(AppStringKey.connectionOnlineSemantics);

  /// connectionOfflineSemantics
  String get connectionOfflineSemantics =>
      resolve(AppStringKey.connectionOfflineSemantics);

  /// connectionDetailsTooltip
  String get connectionDetailsTooltip =>
      resolve(AppStringKey.connectionDetailsTooltip);

  /// setupTitle
  String get setupTitle => resolve(AppStringKey.setupTitle);

  /// setupSubtitle
  String get setupSubtitle => resolve(AppStringKey.setupSubtitle);

  /// setupDaemonAddress
  String get setupDaemonAddress => resolve(AppStringKey.setupDaemonAddress);

  /// setupClearAddress
  String get setupClearAddress => resolve(AppStringKey.setupClearAddress);

  /// setupValidateEmpty
  String get setupValidateEmpty => resolve(AppStringKey.setupValidateEmpty);

  /// setupValidateInvalidUrl
  String get setupValidateInvalidUrl =>
      resolve(AppStringKey.setupValidateInvalidUrl);

  /// setupValidateScheme
  String get setupValidateScheme => resolve(AppStringKey.setupValidateScheme);

  /// setupValidateHost
  String get setupValidateHost => resolve(AppStringKey.setupValidateHost);

  /// setupAndroidHint
  String get setupAndroidHint => resolve(AppStringKey.setupAndroidHint);

  /// setupTesting
  String get setupTesting => resolve(AppStringKey.setupTesting);

  /// setupConnected
  String get setupConnected => resolve(AppStringKey.setupConnected);

  /// setupConnectionFailed
  String get setupConnectionFailed =>
      resolve(AppStringKey.setupConnectionFailed);

  /// setupContinue
  String get setupContinue => resolve(AppStringKey.setupContinue);

  /// setupTestConnection
  String get setupTestConnection => resolve(AppStringKey.setupTestConnection);

  /// setupContinueOffline
  String get setupContinueOffline => resolve(AppStringKey.setupContinueOffline);

  /// setupUnexpectedResponse
  String setupUnexpectedResponse(String status) =>
      _fill(resolve(AppStringKey.setupUnexpectedResponse), {'status': status});

  /// setupTimeout
  String setupTimeout(String url) =>
      _fill(resolve(AppStringKey.setupTimeout), {'url': url});

  /// setupRefused
  String setupRefused(String url) =>
      _fill(resolve(AppStringKey.setupRefused), {'url': url});

  /// setupNotFound
  String get setupNotFound => resolve(AppStringKey.setupNotFound);

  /// setupNetworkError
  String get setupNetworkError => resolve(AppStringKey.setupNetworkError);

  /// setupTestFailed
  String setupTestFailed(String error) =>
      _fill(resolve(AppStringKey.setupTestFailed), {'error': error});

  /// connectionModalTitle
  String get connectionModalTitle => resolve(AppStringKey.connectionModalTitle);

  /// connectionClose
  String get connectionClose => resolve(AppStringKey.connectionClose);

  /// connectionStatusLabel
  String get connectionStatusLabel =>
      resolve(AppStringKey.connectionStatusLabel);

  /// connectionBaseUrlLabel
  String get connectionBaseUrlLabel =>
      resolve(AppStringKey.connectionBaseUrlLabel);

  /// connectionWorkspaceLabel
  String get connectionWorkspaceLabel =>
      resolve(AppStringKey.connectionWorkspaceLabel);

  /// connectionCheckingShort
  String get connectionCheckingShort =>
      resolve(AppStringKey.connectionCheckingShort);

  /// connectionStatusOnline
  String get connectionStatusOnline =>
      resolve(AppStringKey.connectionStatusOnline);

  /// connectionStatusOffline
  String get connectionStatusOffline =>
      resolve(AppStringKey.connectionStatusOffline);

  /// connectionNoWorkspace
  String get connectionNoWorkspace =>
      resolve(AppStringKey.connectionNoWorkspace);

  /// connectionLastError
  String get connectionLastError => resolve(AppStringKey.connectionLastError);

  /// connectionDefaultError
  String get connectionDefaultError =>
      resolve(AppStringKey.connectionDefaultError);

  /// connectionRetry
  String get connectionRetry => resolve(AppStringKey.connectionRetry);

  /// connectionOpenSettings
  String get connectionOpenSettings =>
      resolve(AppStringKey.connectionOpenSettings);

  /// connectionDisconnect
  String get connectionDisconnect => resolve(AppStringKey.connectionDisconnect);

  /// connectionDisconnectTitle
  String get connectionDisconnectTitle =>
      resolve(AppStringKey.connectionDisconnectTitle);

  /// connectionDisconnectBody
  String get connectionDisconnectBody =>
      resolve(AppStringKey.connectionDisconnectBody);

  /// connectionCancel
  String get connectionCancel => resolve(AppStringKey.connectionCancel);

  /// connectionWorkspaceMulti
  String get connectionWorkspaceMulti =>
      resolve(AppStringKey.connectionWorkspaceMulti);

  /// connectionWorkspaceNone
  String get connectionWorkspaceNone =>
      resolve(AppStringKey.connectionWorkspaceNone);

  /// navSessions
  String get navSessions => resolve(AppStringKey.navSessions);

  /// navAgents
  String get navAgents => resolve(AppStringKey.navAgents);

  /// navLoops
  String get navLoops => resolve(AppStringKey.navLoops);

  /// navAutomations
  String get navAutomations => resolve(AppStringKey.navAutomations);

  /// workspaceMenuSemantics
  String get workspaceMenuSemantics =>
      resolve(AppStringKey.workspaceMenuSemantics);

  /// openWorkspaceMenu
  String get openWorkspaceMenu => resolve(AppStringKey.openWorkspaceMenu);

  /// loadingWorkspace
  String get loadingWorkspace => resolve(AppStringKey.loadingWorkspace);

  /// noWorkspaceSelected
  String get noWorkspaceSelected => resolve(AppStringKey.noWorkspaceSelected);

  /// selectWorkspace
  String get selectWorkspace => resolve(AppStringKey.selectWorkspace);

  /// workspacesLabel
  String get workspacesLabel => resolve(AppStringKey.workspacesLabel);

  /// appearanceLabel
  String get appearanceLabel => resolve(AppStringKey.appearanceLabel);

  /// settingsLabel
  String get settingsLabel => resolve(AppStringKey.settingsLabel);

  /// openSettings
  String get openSettings => resolve(AppStringKey.openSettings);

  /// selectWorkspaceTitle
  String get selectWorkspaceTitle => resolve(AppStringKey.selectWorkspaceTitle);

  /// selectWorkspaceSubtitle
  String get selectWorkspaceSubtitle =>
      resolve(AppStringKey.selectWorkspaceSubtitle);

  /// noWorkspaceTitle
  String get noWorkspaceTitle => resolve(AppStringKey.noWorkspaceTitle);

  /// noWorkspaceSubtitle
  String get noWorkspaceSubtitle => resolve(AppStringKey.noWorkspaceSubtitle);

  /// useWorkspace
  String useWorkspace(String name) =>
      _fill(resolve(AppStringKey.useWorkspace), {'name': name});

  /// settingsLanguageTitle
  String get settingsLanguageTitle =>
      resolve(AppStringKey.settingsLanguageTitle);

  /// settingsLanguageDescription
  String get settingsLanguageDescription =>
      resolve(AppStringKey.settingsLanguageDescription);

  /// languageSystem
  String get languageSystem => resolve(AppStringKey.languageSystem);

  /// languageSystemDetail
  String get languageSystemDetail => resolve(AppStringKey.languageSystemDetail);

  /// languageEnglish
  String get languageEnglish => resolve(AppStringKey.languageEnglish);

  /// languagePortuguese
  String get languagePortuguese => resolve(AppStringKey.languagePortuguese);

  /// settingsOnboardingTitle
  String get settingsOnboardingTitle =>
      resolve(AppStringKey.settingsOnboardingTitle);

  /// settingsOnboardingDescription
  String get settingsOnboardingDescription =>
      resolve(AppStringKey.settingsOnboardingDescription);

  /// settingsReplayOnboarding
  String get settingsReplayOnboarding =>
      resolve(AppStringKey.settingsReplayOnboarding);

  /// onboardingSkip
  String get onboardingSkip => resolve(AppStringKey.onboardingSkip);

  /// onboardingNext
  String get onboardingNext => resolve(AppStringKey.onboardingNext);

  /// onboardingConnect
  String get onboardingConnect => resolve(AppStringKey.onboardingConnect);

  /// onboardingClose
  String get onboardingClose => resolve(AppStringKey.onboardingClose);

  /// onboardingDone
  String get onboardingDone => resolve(AppStringKey.onboardingDone);

  /// onboardingPage1Title
  String get onboardingPage1Title => resolve(AppStringKey.onboardingPage1Title);

  /// onboardingPage1Body
  String get onboardingPage1Body => resolve(AppStringKey.onboardingPage1Body);

  /// onboardingPage1Point1
  String get onboardingPage1Point1 =>
      resolve(AppStringKey.onboardingPage1Point1);

  /// onboardingPage1Point2
  String get onboardingPage1Point2 =>
      resolve(AppStringKey.onboardingPage1Point2);

  /// onboardingPage1Point3
  String get onboardingPage1Point3 =>
      resolve(AppStringKey.onboardingPage1Point3);

  /// onboardingPage2Title
  String get onboardingPage2Title => resolve(AppStringKey.onboardingPage2Title);

  /// onboardingPage2Body
  String get onboardingPage2Body => resolve(AppStringKey.onboardingPage2Body);

  /// onboardingSessionsBody
  String get onboardingSessionsBody =>
      resolve(AppStringKey.onboardingSessionsBody);

  /// onboardingAgentsBody
  String get onboardingAgentsBody => resolve(AppStringKey.onboardingAgentsBody);

  /// onboardingLoopsBody
  String get onboardingLoopsBody => resolve(AppStringKey.onboardingLoopsBody);

  /// onboardingAutomationsBody
  String get onboardingAutomationsBody =>
      resolve(AppStringKey.onboardingAutomationsBody);

  /// onboardingPage3Title
  String get onboardingPage3Title => resolve(AppStringKey.onboardingPage3Title);

  /// onboardingPage3Body
  String get onboardingPage3Body => resolve(AppStringKey.onboardingPage3Body);

  /// onboardingPage3Note
  String get onboardingPage3Note => resolve(AppStringKey.onboardingPage3Note);

  /// onboardingPageSemantics
  String onboardingPageSemantics(int page, int total) => _fill(
    resolve(AppStringKey.onboardingPageSemantics),
    {'page': '$page', 'total': '$total'},
  );

  /// onboardingSkipSemantics
  String get onboardingSkipSemantics =>
      resolve(AppStringKey.onboardingSkipSemantics);

  /// settingsBack
  String get settingsBack => resolve(AppStringKey.settingsBack);

  /// settingsIndexSubtitle
  String get settingsIndexSubtitle =>
      resolve(AppStringKey.settingsIndexSubtitle);

  /// settingsOpenCategory
  String settingsOpenCategory(String title) =>
      _fill(resolve(AppStringKey.settingsOpenCategory), {'title': title});

  /// settingsCategoryDaemon
  String get settingsCategoryDaemon =>
      resolve(AppStringKey.settingsCategoryDaemon);

  /// settingsCategoryDaemonDetail
  String get settingsCategoryDaemonDetail =>
      resolve(AppStringKey.settingsCategoryDaemonDetail);

  /// settingsCategoryAppearanceDetail
  String get settingsCategoryAppearanceDetail =>
      resolve(AppStringKey.settingsCategoryAppearanceDetail);

  /// settingsCategoryLanguageDetail
  String get settingsCategoryLanguageDetail =>
      resolve(AppStringKey.settingsCategoryLanguageDetail);

  /// settingsCategoryAbout
  String get settingsCategoryAbout =>
      resolve(AppStringKey.settingsCategoryAbout);

  /// settingsCategoryAboutDetail
  String get settingsCategoryAboutDetail =>
      resolve(AppStringKey.settingsCategoryAboutDetail);

  /// settingsDaemonSubtitle
  String get settingsDaemonSubtitle =>
      resolve(AppStringKey.settingsDaemonSubtitle);

  /// settingsConnectionSection
  String get settingsConnectionSection =>
      resolve(AppStringKey.settingsConnectionSection);

  /// settingsBaseUrlHint
  String get settingsBaseUrlHint => resolve(AppStringKey.settingsBaseUrlHint);

  /// settingsBaseUrlHelp
  String get settingsBaseUrlHelp => resolve(AppStringKey.settingsBaseUrlHelp);

  /// settingsBaseUrlRequired
  String get settingsBaseUrlRequired =>
      resolve(AppStringKey.settingsBaseUrlRequired);

  /// settingsBaseUrlInvalid
  String get settingsBaseUrlInvalid =>
      resolve(AppStringKey.settingsBaseUrlInvalid);

  /// settingsBaseUrlScheme
  String get settingsBaseUrlScheme =>
      resolve(AppStringKey.settingsBaseUrlScheme);

  /// settingsBaseUrlHost
  String get settingsBaseUrlHost => resolve(AppStringKey.settingsBaseUrlHost);

  /// settingsEffectiveUrl
  String get settingsEffectiveUrl => resolve(AppStringKey.settingsEffectiveUrl);

  /// settingsTesting
  String get settingsTesting => resolve(AppStringKey.settingsTesting);

  /// settingsTestingConnectivity
  String get settingsTestingConnectivity =>
      resolve(AppStringKey.settingsTestingConnectivity);

  /// settingsConnectionReachable
  String get settingsConnectionReachable =>
      resolve(AppStringKey.settingsConnectionReachable);

  /// settingsConnectionFailed
  String get settingsConnectionFailed =>
      resolve(AppStringKey.settingsConnectionFailed);

  /// settingsConnectionFailedDetail
  String settingsConnectionFailedDetail(String error) => _fill(
    resolve(AppStringKey.settingsConnectionFailedDetail),
    {'error': error},
  );

  /// settingsAuthSection
  String get settingsAuthSection => resolve(AppStringKey.settingsAuthSection);

  /// settingsApiTokenLabel
  String get settingsApiTokenLabel =>
      resolve(AppStringKey.settingsApiTokenLabel);

  /// settingsApiTokenHint
  String get settingsApiTokenHint => resolve(AppStringKey.settingsApiTokenHint);

  /// settingsApiTokenHelp
  String get settingsApiTokenHelp => resolve(AppStringKey.settingsApiTokenHelp);

  /// settingsShowToken
  String get settingsShowToken => resolve(AppStringKey.settingsShowToken);

  /// settingsHideToken
  String get settingsHideToken => resolve(AppStringKey.settingsHideToken);

  /// settingsWorkspaceLabel
  String get settingsWorkspaceLabel =>
      resolve(AppStringKey.settingsWorkspaceLabel);

  /// settingsWorkspaceIdLabel
  String get settingsWorkspaceIdLabel =>
      resolve(AppStringKey.settingsWorkspaceIdLabel);

  /// settingsWorkspaceHint
  String get settingsWorkspaceHint =>
      resolve(AppStringKey.settingsWorkspaceHint);

  /// settingsWorkspaceHelp
  String get settingsWorkspaceHelp =>
      resolve(AppStringKey.settingsWorkspaceHelp);

  /// settingsWorkspaceAvailable
  String get settingsWorkspaceAvailable =>
      resolve(AppStringKey.settingsWorkspaceAvailable);

  /// settingsWorkspaceUnavailable
  String get settingsWorkspaceUnavailable =>
      resolve(AppStringKey.settingsWorkspaceUnavailable);

  /// settingsWorkspaceNone
  String get settingsWorkspaceNone =>
      resolve(AppStringKey.settingsWorkspaceNone);

  /// settingsSave
  String get settingsSave => resolve(AppStringKey.settingsSave);

  /// settingsSaved
  String get settingsSaved => resolve(AppStringKey.settingsSaved);

  /// settingsReset
  String get settingsReset => resolve(AppStringKey.settingsReset);

  /// settingsResetTitle
  String get settingsResetTitle => resolve(AppStringKey.settingsResetTitle);

  /// settingsResetBody
  String get settingsResetBody => resolve(AppStringKey.settingsResetBody);

  /// settingsResetDone
  String get settingsResetDone => resolve(AppStringKey.settingsResetDone);

  /// settingsChangeUrlTitle
  String get settingsChangeUrlTitle =>
      resolve(AppStringKey.settingsChangeUrlTitle);

  /// settingsChangeUrlBody
  String settingsChangeUrlBody(String oldUrl, String newUrl) => _fill(
    resolve(AppStringKey.settingsChangeUrlBody),
    {'old': oldUrl, 'new': newUrl},
  );

  /// settingsChangeUrlConfirm
  String get settingsChangeUrlConfirm =>
      resolve(AppStringKey.settingsChangeUrlConfirm);

  /// settingsAppearanceSubtitle
  String get settingsAppearanceSubtitle =>
      resolve(AppStringKey.settingsAppearanceSubtitle);

  /// settingsThemeSection
  String get settingsThemeSection => resolve(AppStringKey.settingsThemeSection);

  /// settingsThemeHelp
  String get settingsThemeHelp => resolve(AppStringKey.settingsThemeHelp);

  /// themeDark
  String get themeDark => resolve(AppStringKey.themeDark);

  /// themeLight
  String get themeLight => resolve(AppStringKey.themeLight);

  /// themeSystem
  String get themeSystem => resolve(AppStringKey.themeSystem);

  /// settingsAboutSubtitle
  String get settingsAboutSubtitle =>
      resolve(AppStringKey.settingsAboutSubtitle);

  /// settingsAboutVersion
  String get settingsAboutVersion => resolve(AppStringKey.settingsAboutVersion);

  /// settingsAboutLicense
  String get settingsAboutLicense => resolve(AppStringKey.settingsAboutLicense);

  /// settingsAboutLicenseNote
  String get settingsAboutLicenseNote =>
      resolve(AppStringKey.settingsAboutLicenseNote);

  /// settingsAboutRepository
  String get settingsAboutRepository =>
      resolve(AppStringKey.settingsAboutRepository);

  /// settingsAboutCopyLink
  String get settingsAboutCopyLink =>
      resolve(AppStringKey.settingsAboutCopyLink);

  /// settingsAboutLinkCopied
  String get settingsAboutLinkCopied =>
      resolve(AppStringKey.settingsAboutLinkCopied);

  /// settingsAboutDaemonVersion
  String get settingsAboutDaemonVersion =>
      resolve(AppStringKey.settingsAboutDaemonVersion);

  static String _fill(String template, Map<String, String> values) {
    var result = template;
    values.forEach((key, value) {
      result = result.replaceAll('{$key}', value);
    });
    return result;
  }
}

/// English strings (fallback locale).
class AppStringsEn extends AppStrings {
  const AppStringsEn();

  @override
  String resolve(AppStringKey key) => switch (key) {
    AppStringKey.connectionChecking => 'Checking…',
    AppStringKey.connectionOnline => 'online',
    AppStringKey.connectionOffline => 'offline',
    AppStringKey.connectionCheckingSemantics => 'Checking daemon connection',
    AppStringKey.connectionOnlineSemantics =>
      'Daemon connected (online). Opens connection details.',
    AppStringKey.connectionOfflineSemantics =>
      'Daemon disconnected (offline). Opens connection details.',
    AppStringKey.connectionDetailsTooltip => 'Connection details',
    AppStringKey.setupTitle => 'Connect to the daemon',
    AppStringKey.setupSubtitle => 'The app talks to a local CompozyOS daemon to orchestrate agents and sessions.',
    AppStringKey.setupDaemonAddress => 'Daemon address',
    AppStringKey.setupClearAddress => 'Clear daemon address',
    AppStringKey.setupValidateEmpty => 'Enter the daemon address',
    AppStringKey.setupValidateInvalidUrl =>
      'Invalid URL. Expected format: http://host:port',
    AppStringKey.setupValidateScheme => 'Scheme must be http or https',
    AppStringKey.setupValidateHost => 'Host cannot be empty',
    AppStringKey.setupAndroidHint => 'On Android, localhost refers to the device itself. Use 10.0.2.2 on emulators; on physical devices on the local network, use your machine\'s IP.',
    AppStringKey.setupTesting => 'Testing connection...',
    AppStringKey.setupConnected => 'Connected',
    AppStringKey.setupConnectionFailed => 'Connection failed',
    AppStringKey.setupContinue => 'Continue',
    AppStringKey.setupTestConnection => 'Test connection',
    AppStringKey.setupContinueOffline => 'Continue offline',
    AppStringKey.setupUnexpectedResponse =>
      'Unexpected response from daemon (HTTP {status})',
    AppStringKey.setupTimeout => 'Timed out connecting to daemon ({url})',
    AppStringKey.setupRefused =>
      'Connection refused at {url}. Check that the daemon is running.',
    AppStringKey.setupNotFound => 'Endpoint /api/openapi.json not found (HTTP 404). Check the host and port.',
    AppStringKey.setupNetworkError =>
      'Network error while connecting to the daemon',
    AppStringKey.setupTestFailed => 'Failed to test connection: {error}',
    AppStringKey.connectionModalTitle => 'Daemon connection',
    AppStringKey.connectionClose => 'Close',
    AppStringKey.connectionStatusLabel => 'Status',
    AppStringKey.connectionBaseUrlLabel => 'Base URL',
    AppStringKey.connectionWorkspaceLabel => 'Workspace',
    AppStringKey.connectionCheckingShort => 'Checking…',
    AppStringKey.connectionStatusOnline => 'Online',
    AppStringKey.connectionStatusOffline => 'Offline',
    AppStringKey.connectionNoWorkspace => 'No workspace selected',
    AppStringKey.connectionLastError => 'Last error',
    AppStringKey.connectionDefaultError => 'The daemon did not respond.',
    AppStringKey.connectionRetry => 'Retry',
    AppStringKey.connectionOpenSettings => 'Open Settings',
    AppStringKey.connectionDisconnect => 'Disconnect',
    AppStringKey.connectionDisconnectTitle => 'Disconnect from daemon?',
    AppStringKey.connectionDisconnectBody => 'The confirmed connection is cleared and the setup screen opens. Your saved address is kept, so you can reconnect at any time.',
    AppStringKey.connectionCancel => 'Cancel',
    AppStringKey.connectionWorkspaceMulti =>
      'Multiple workspaces reported. Choose one from the workspace menu.',
    AppStringKey.connectionWorkspaceNone =>
      'The daemon has not reported any workspaces.',
    AppStringKey.navSessions => 'Sessions',
    AppStringKey.navAgents => 'Agents',
    AppStringKey.navLoops => 'Loops',
    AppStringKey.navAutomations => 'Automations',
    AppStringKey.workspaceMenuSemantics => 'Workspace menu',
    AppStringKey.openWorkspaceMenu => 'Open workspace menu',
    AppStringKey.loadingWorkspace => 'Loading workspace…',
    AppStringKey.noWorkspaceSelected => 'No workspace selected',
    AppStringKey.selectWorkspace => 'Select workspace',
    AppStringKey.workspacesLabel => 'Workspaces',
    AppStringKey.appearanceLabel => 'Appearance',
    AppStringKey.settingsLabel => 'Settings',
    AppStringKey.openSettings => 'Open Settings',
    AppStringKey.selectWorkspaceTitle => 'Select workspace',
    AppStringKey.selectWorkspaceSubtitle =>
      'Several workspaces are available. Choose one to continue.',
    AppStringKey.noWorkspaceTitle => 'No workspace selected',
    AppStringKey.noWorkspaceSubtitle =>
      'The daemon has not reported any workspaces.',
    AppStringKey.useWorkspace => 'Use workspace {name}',
    AppStringKey.settingsLanguageTitle => 'Language',
    AppStringKey.settingsLanguageDescription => 'Applies to navigation, connection and onboarding. English is used when the device language is not Portuguese.',
    AppStringKey.languageSystem => 'System',
    AppStringKey.languageSystemDetail => 'Follow the device language',
    AppStringKey.languageEnglish => 'English',
    AppStringKey.languagePortuguese => 'Português (Brasil)',
    AppStringKey.settingsOnboardingTitle => 'Onboarding',
    AppStringKey.settingsOnboardingDescription =>
      'Show the three intro pages again.',
    AppStringKey.settingsReplayOnboarding => 'Replay onboarding',
    AppStringKey.onboardingSkip => 'Skip',
    AppStringKey.onboardingNext => 'Next',
    AppStringKey.onboardingConnect => 'Connect',
    AppStringKey.onboardingClose => 'Close',
    AppStringKey.onboardingDone => 'Done',
    AppStringKey.onboardingPage1Title => 'An agent runtime on your machine',
    AppStringKey.onboardingPage1Body => 'CompozyOS runs a daemon on your computer. Sessions, workspaces and files stay on your machine.',
    AppStringKey.onboardingPage1Point1 => 'The daemon listens locally',
    AppStringKey.onboardingPage1Point2 => 'Your workspace stays on disk',
    AppStringKey.onboardingPage1Point3 => 'No cloud account required',
    AppStringKey.onboardingPage2Title => 'What this app does',
    AppStringKey.onboardingPage2Body =>
      'This client talks to that daemon and gives you:',
    AppStringKey.onboardingSessionsBody => 'Watch and steer agent sessions.',
    AppStringKey.onboardingAgentsBody =>
      'See which agents are registered and what they are doing.',
    AppStringKey.onboardingLoopsBody =>
      'Run repeatable workflows with their own inputs.',
    AppStringKey.onboardingAutomationsBody =>
      'Keep scheduled jobs and read their run history.',
    AppStringKey.onboardingPage3Title => 'Connect to your daemon',
    AppStringKey.onboardingPage3Body => 'The app needs the daemon address. On this computer it is usually http://localhost:2123.',
    AppStringKey.onboardingPage3Note => 'localhost is the machine itself. On an Android emulator, use 10.0.2.2 to reach the host machine.',
    AppStringKey.onboardingPageSemantics => 'Page {page} of {total}',
    AppStringKey.onboardingSkipSemantics => 'Skip onboarding',
    AppStringKey.settingsBack => 'Back',
    AppStringKey.settingsIndexSubtitle =>
      'Daemon, appearance, language, onboarding and app information.',
    AppStringKey.settingsOpenCategory => 'Open {title}',
    AppStringKey.settingsCategoryDaemon => 'Daemon',
    AppStringKey.settingsCategoryDaemonDetail =>
      'Base URL, token, connection and workspace.',
    AppStringKey.settingsCategoryAppearanceDetail =>
      'Theme used across the app.',
    AppStringKey.settingsCategoryLanguageDetail =>
      'Language used by the interface.',
    AppStringKey.settingsCategoryAbout => 'About',
    AppStringKey.settingsCategoryAboutDetail =>
      'Version, license and repository.',
    AppStringKey.settingsDaemonSubtitle =>
      'Connection, authentication and workspace for the local daemon.',
    AppStringKey.settingsConnectionSection => 'Connection',
    AppStringKey.settingsBaseUrlHint => 'e.g. http://localhost:2123',
    AppStringKey.settingsBaseUrlHelp => 'Default is http://localhost:2123 (use 10.0.2.2 on the Android emulator).',
    AppStringKey.settingsBaseUrlRequired => 'Base URL is required',
    AppStringKey.settingsBaseUrlInvalid =>
      'Enter a valid URL with scheme (e.g. http://localhost:2123)',
    AppStringKey.settingsBaseUrlScheme =>
      'The URL scheme must be http:// or https://',
    AppStringKey.settingsBaseUrlHost => 'The URL must include a valid host',
    AppStringKey.settingsEffectiveUrl => 'Effective URL:',
    AppStringKey.settingsTesting => 'Testing…',
    AppStringKey.settingsTestingConnectivity => 'Testing daemon connectivity…',
    AppStringKey.settingsConnectionReachable =>
      'Daemon is reachable (HTTP 200 OK)',
    AppStringKey.settingsConnectionFailed =>
      'Connection failed: unable to reach the daemon',
    AppStringKey.settingsConnectionFailedDetail => 'Connection failed: {error}',
    AppStringKey.settingsAuthSection => 'Authentication',
    AppStringKey.settingsApiTokenLabel => 'API token',
    AppStringKey.settingsApiTokenHint => 'Optional Bearer token',
    AppStringKey.settingsApiTokenHelp =>
      'Required only when the daemon enforces session or gateway token auth.',
    AppStringKey.settingsShowToken => 'Show API token',
    AppStringKey.settingsHideToken => 'Hide API token',
    AppStringKey.settingsWorkspaceLabel => 'Active workspace',
    AppStringKey.settingsWorkspaceIdLabel => 'Workspace id',
    AppStringKey.settingsWorkspaceHint => 'Workspace id reported by the daemon',
    AppStringKey.settingsWorkspaceHelp =>
      'Default workspace context sent with session creation and loop runs.',
    AppStringKey.settingsWorkspaceAvailable => 'Reported by the daemon',
    AppStringKey.settingsWorkspaceUnavailable =>
      'Could not load workspaces from the daemon.',
    AppStringKey.settingsWorkspaceNone => 'No workspace',
    AppStringKey.settingsSave => 'Save changes',
    AppStringKey.settingsSaved => 'Settings saved',
    AppStringKey.settingsReset => 'Reset to defaults',
    AppStringKey.settingsResetTitle => 'Reset settings to defaults?',
    AppStringKey.settingsResetBody => 'This resets the daemon Base URL and clears the API token and the active workspace. This cannot be undone.',
    AppStringKey.settingsResetDone => 'Settings reset to defaults',
    AppStringKey.settingsChangeUrlTitle => 'Change daemon URL?',
    AppStringKey.settingsChangeUrlBody => 'Changing the daemon URL from "{old}" to "{new}" may disrupt active sessions and disconnect from the current daemon.',
    AppStringKey.settingsChangeUrlConfirm => 'Change URL',
    AppStringKey.settingsAppearanceSubtitle => 'Theme used by every screen.',
    AppStringKey.settingsThemeSection => 'Theme',
    AppStringKey.settingsThemeHelp =>
      'Choose dark, light, or follow the system.',
    AppStringKey.themeDark => 'Dark',
    AppStringKey.themeLight => 'Light',
    AppStringKey.themeSystem => 'System',
    AppStringKey.settingsAboutSubtitle =>
      'Version, license and repository of this client.',
    AppStringKey.settingsAboutVersion => 'Version',
    AppStringKey.settingsAboutLicense => 'License',
    AppStringKey.settingsAboutLicenseNote => 'Released under the MIT license.',
    AppStringKey.settingsAboutRepository => 'Repository',
    AppStringKey.settingsAboutCopyLink => 'Copy repository link',
    AppStringKey.settingsAboutLinkCopied => 'Repository link copied',
    AppStringKey.settingsAboutDaemonVersion => 'Daemon version',
  };
}

/// Brazilian Portuguese strings.
class AppStringsPtBr extends AppStrings {
  const AppStringsPtBr();

  @override
  String resolve(AppStringKey key) => switch (key) {
    AppStringKey.connectionChecking => 'Verificando…',
    AppStringKey.connectionOnline => 'online',
    AppStringKey.connectionOffline => 'offline',
    AppStringKey.connectionCheckingSemantics =>
      'Verificando a conexão com o daemon',
    AppStringKey.connectionOnlineSemantics =>
      'Daemon conectado (online). Abre os detalhes da conexão.',
    AppStringKey.connectionOfflineSemantics =>
      'Daemon desconectado (offline). Abre os detalhes da conexão.',
    AppStringKey.connectionDetailsTooltip => 'Detalhes da conexão',
    AppStringKey.setupTitle => 'Conecte ao daemon',
    AppStringKey.setupSubtitle => 'O app conversa com um daemon CompozyOS local para orquestrar agentes e sessões.',
    AppStringKey.setupDaemonAddress => 'Endereço do daemon',
    AppStringKey.setupClearAddress => 'Limpar endereço do daemon',
    AppStringKey.setupValidateEmpty => 'Informe o endereço do daemon',
    AppStringKey.setupValidateInvalidUrl =>
      'URL inválida. Formato esperado: http://host:port',
    AppStringKey.setupValidateScheme => 'O esquema deve ser http ou https',
    AppStringKey.setupValidateHost => 'O host não pode ficar vazio',
    AppStringKey.setupAndroidHint => 'No Android, localhost é o próprio aparelho. Em emuladores, use 10.0.2.2; em aparelhos físicos na mesma rede, use o IP da sua máquina.',
    AppStringKey.setupTesting => 'Testando conexão...',
    AppStringKey.setupConnected => 'Conectado',
    AppStringKey.setupConnectionFailed => 'Falha na conexão',
    AppStringKey.setupContinue => 'Continuar',
    AppStringKey.setupTestConnection => 'Testar conexão',
    AppStringKey.setupContinueOffline => 'Continuar offline',
    AppStringKey.setupUnexpectedResponse =>
      'Resposta inesperada do daemon (HTTP {status})',
    AppStringKey.setupTimeout => 'Tempo esgotado ao conectar ao daemon ({url})',
    AppStringKey.setupRefused =>
      'Conexão recusada em {url}. Verifique se o daemon está em execução.',
    AppStringKey.setupNotFound => 'Endpoint /api/openapi.json não encontrado (HTTP 404). Verifique o host e a porta.',
    AppStringKey.setupNetworkError => 'Erro de rede ao conectar ao daemon',
    AppStringKey.setupTestFailed => 'Falha ao testar a conexão: {error}',
    AppStringKey.connectionModalTitle => 'Conexão com o daemon',
    AppStringKey.connectionClose => 'Fechar',
    AppStringKey.connectionStatusLabel => 'Status',
    AppStringKey.connectionBaseUrlLabel => 'URL base',
    AppStringKey.connectionWorkspaceLabel => 'Workspace',
    AppStringKey.connectionCheckingShort => 'Verificando…',
    AppStringKey.connectionStatusOnline => 'Online',
    AppStringKey.connectionStatusOffline => 'Offline',
    AppStringKey.connectionNoWorkspace => 'Nenhum workspace selecionado',
    AppStringKey.connectionLastError => 'Último erro',
    AppStringKey.connectionDefaultError => 'O daemon não respondeu.',
    AppStringKey.connectionRetry => 'Tentar novamente',
    AppStringKey.connectionOpenSettings => 'Abrir configurações',
    AppStringKey.connectionDisconnect => 'Desconectar',
    AppStringKey.connectionDisconnectTitle => 'Desconectar do daemon?',
    AppStringKey.connectionDisconnectBody => 'A conexão confirmada é removida e a tela de configuração é aberta. O endereço salvo é mantido, então você pode reconectar quando quiser.',
    AppStringKey.connectionCancel => 'Cancelar',
    AppStringKey.connectionWorkspaceMulti =>
      'Vários workspaces reportados. Escolha um no menu de workspaces.',
    AppStringKey.connectionWorkspaceNone =>
      'O daemon não reportou nenhum workspace.',
    AppStringKey.navSessions => 'Sessões',
    AppStringKey.navAgents => 'Agentes',
    AppStringKey.navLoops => 'Loops',
    AppStringKey.navAutomations => 'Automações',
    AppStringKey.workspaceMenuSemantics => 'Menu de workspaces',
    AppStringKey.openWorkspaceMenu => 'Abrir menu de workspaces',
    AppStringKey.loadingWorkspace => 'Carregando workspace…',
    AppStringKey.noWorkspaceSelected => 'Nenhum workspace selecionado',
    AppStringKey.selectWorkspace => 'Selecionar workspace',
    AppStringKey.workspacesLabel => 'Workspaces',
    AppStringKey.appearanceLabel => 'Aparência',
    AppStringKey.settingsLabel => 'Configurações',
    AppStringKey.openSettings => 'Abrir configurações',
    AppStringKey.selectWorkspaceTitle => 'Selecionar workspace',
    AppStringKey.selectWorkspaceSubtitle =>
      'Há vários workspaces disponíveis. Escolha um para continuar.',
    AppStringKey.noWorkspaceTitle => 'Nenhum workspace selecionado',
    AppStringKey.noWorkspaceSubtitle =>
      'O daemon não reportou nenhum workspace.',
    AppStringKey.useWorkspace => 'Usar o workspace {name}',
    AppStringKey.settingsLanguageTitle => 'Idioma',
    AppStringKey.settingsLanguageDescription => 'Vale para navegação, conexão e onboarding. O inglês é usado quando o idioma do aparelho não é português.',
    AppStringKey.languageSystem => 'Sistema',
    AppStringKey.languageSystemDetail => 'Seguir o idioma do aparelho',
    AppStringKey.languageEnglish => 'Inglês',
    AppStringKey.languagePortuguese => 'Português (Brasil)',
    AppStringKey.settingsOnboardingTitle => 'Onboarding',
    AppStringKey.settingsOnboardingDescription =>
      'Mostrar novamente as três páginas de introdução.',
    AppStringKey.settingsReplayOnboarding => 'Rever introdução',
    AppStringKey.onboardingSkip => 'Pular',
    AppStringKey.onboardingNext => 'Próximo',
    AppStringKey.onboardingConnect => 'Conectar',
    AppStringKey.onboardingClose => 'Fechar',
    AppStringKey.onboardingDone => 'Concluir',
    AppStringKey.onboardingPage1Title => 'Um runtime de agentes na sua máquina',
    AppStringKey.onboardingPage1Body => 'O CompozyOS roda um daemon no seu computador. Sessões, workspaces e arquivos ficam na sua máquina.',
    AppStringKey.onboardingPage1Point1 => 'O daemon escuta localmente',
    AppStringKey.onboardingPage1Point2 => 'Seu workspace fica no disco',
    AppStringKey.onboardingPage1Point3 => 'Não precisa de conta na nuvem',
    AppStringKey.onboardingPage2Title => 'O que este app faz',
    AppStringKey.onboardingPage2Body =>
      'Este cliente conversa com esse daemon e oferece:',
    AppStringKey.onboardingSessionsBody =>
      'Acompanhe e conduza sessões de agentes.',
    AppStringKey.onboardingAgentsBody =>
      'Veja quais agentes estão registrados e o que estão fazendo.',
    AppStringKey.onboardingLoopsBody =>
      'Execute fluxos de trabalho repetíveis com suas próprias entradas.',
    AppStringKey.onboardingAutomationsBody =>
      'Mantenha jobs agendados e consulte o histórico de execuções.',
    AppStringKey.onboardingPage3Title => 'Conecte ao seu daemon',
    AppStringKey.onboardingPage3Body => 'O app precisa do endereço do daemon. Neste computador, normalmente é http://localhost:2123.',
    AppStringKey.onboardingPage3Note => 'localhost é a própria máquina. Em emuladores Android, use 10.0.2.2 para alcançar o computador.',
    AppStringKey.onboardingPageSemantics => 'Página {page} de {total}',
    AppStringKey.onboardingSkipSemantics => 'Pular introdução',
    AppStringKey.settingsBack => 'Voltar',
    AppStringKey.settingsIndexSubtitle =>
      'Daemon, aparência, idioma, introdução e informações do app.',
    AppStringKey.settingsOpenCategory => 'Abrir {title}',
    AppStringKey.settingsCategoryDaemon => 'Daemon',
    AppStringKey.settingsCategoryDaemonDetail =>
      'URL base, token, conexão e workspace.',
    AppStringKey.settingsCategoryAppearanceDetail =>
      'Tema usado em todo o app.',
    AppStringKey.settingsCategoryLanguageDetail => 'Idioma usado na interface.',
    AppStringKey.settingsCategoryAbout => 'Sobre',
    AppStringKey.settingsCategoryAboutDetail =>
      'Versão, licença e repositório.',
    AppStringKey.settingsDaemonSubtitle =>
      'Conexão, autenticação e workspace do daemon local.',
    AppStringKey.settingsConnectionSection => 'Conexão',
    AppStringKey.settingsBaseUrlHint => 'ex.: http://localhost:2123',
    AppStringKey.settingsBaseUrlHelp =>
      'O padrão é http://localhost:2123 (use 10.0.2.2 no emulador Android).',
    AppStringKey.settingsBaseUrlRequired => 'A URL base é obrigatória',
    AppStringKey.settingsBaseUrlInvalid =>
      'Informe uma URL válida com esquema (ex.: http://localhost:2123)',
    AppStringKey.settingsBaseUrlScheme =>
      'O esquema da URL deve ser http:// ou https://',
    AppStringKey.settingsBaseUrlHost => 'A URL precisa incluir um host válido',
    AppStringKey.settingsEffectiveUrl => 'URL efetiva:',
    AppStringKey.settingsTesting => 'Testando…',
    AppStringKey.settingsTestingConnectivity =>
      'Testando a conexão com o daemon…',
    AppStringKey.settingsConnectionReachable =>
      'Daemon acessível (HTTP 200 OK)',
    AppStringKey.settingsConnectionFailed =>
      'Falha na conexão: não foi possível alcançar o daemon',
    AppStringKey.settingsConnectionFailedDetail => 'Falha na conexão: {error}',
    AppStringKey.settingsAuthSection => 'Autenticação',
    AppStringKey.settingsApiTokenLabel => 'Token da API',
    AppStringKey.settingsApiTokenHint => 'Token Bearer opcional',
    AppStringKey.settingsApiTokenHelp =>
      'Necessário apenas quando o daemon exige token de sessão ou de gateway.',
    AppStringKey.settingsShowToken => 'Mostrar token da API',
    AppStringKey.settingsHideToken => 'Ocultar token da API',
    AppStringKey.settingsWorkspaceLabel => 'Workspace ativo',
    AppStringKey.settingsWorkspaceIdLabel => 'ID do workspace',
    AppStringKey.settingsWorkspaceHint =>
      'ID do workspace reportado pelo daemon',
    AppStringKey.settingsWorkspaceHelp =>
      'Workspace padrão enviado na criação de sessões e execuções de loops.',
    AppStringKey.settingsWorkspaceAvailable => 'Reportados pelo daemon',
    AppStringKey.settingsWorkspaceUnavailable =>
      'Não foi possível carregar os workspaces do daemon.',
    AppStringKey.settingsWorkspaceNone => 'Nenhum workspace',
    AppStringKey.settingsSave => 'Salvar alterações',
    AppStringKey.settingsSaved => 'Configurações salvas',
    AppStringKey.settingsReset => 'Restaurar padrões',
    AppStringKey.settingsResetTitle => 'Restaurar as configurações padrão?',
    AppStringKey.settingsResetBody => 'Isso restaura a URL base do daemon e limpa o token da API e o workspace ativo. Não pode ser desfeito.',
    AppStringKey.settingsResetDone => 'Configurações restauradas aos padrões',
    AppStringKey.settingsChangeUrlTitle => 'Alterar a URL do daemon?',
    AppStringKey.settingsChangeUrlBody => 'Alterar a URL do daemon de "{old}" para "{new}" pode interromper sessões ativas e desconectar do daemon atual.',
    AppStringKey.settingsChangeUrlConfirm => 'Alterar URL',
    AppStringKey.settingsAppearanceSubtitle => 'Tema usado em todas as telas.',
    AppStringKey.settingsThemeSection => 'Tema',
    AppStringKey.settingsThemeHelp =>
      'Escolha escuro, claro ou siga o sistema.',
    AppStringKey.themeDark => 'Escuro',
    AppStringKey.themeLight => 'Claro',
    AppStringKey.themeSystem => 'Sistema',
    AppStringKey.settingsAboutSubtitle =>
      'Versão, licença e repositório deste cliente.',
    AppStringKey.settingsAboutVersion => 'Versão',
    AppStringKey.settingsAboutLicense => 'Licença',
    AppStringKey.settingsAboutLicenseNote => 'Distribuído sob a licença MIT.',
    AppStringKey.settingsAboutRepository => 'Repositório',
    AppStringKey.settingsAboutCopyLink => 'Copiar link do repositório',
    AppStringKey.settingsAboutLinkCopied => 'Link do repositório copiado',
    AppStringKey.settingsAboutDaemonVersion => 'Versão do daemon',
  };
}

/// Loads [AppStrings] for the resolved locale.
class AppStringsDelegate extends LocalizationsDelegate<AppStrings> {
  const AppStringsDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'en' || locale.languageCode == 'pt';

  @override
  Future<AppStrings> load(Locale locale) => SynchronousFuture<AppStrings>(
    locale.languageCode == 'pt' ? const AppStringsPtBr() : const AppStringsEn(),
  );

  @override
  bool shouldReload(AppStringsDelegate old) => false;
}

/// Locales the app ships. English is the fallback; pt-BR is the only
/// Portuguese variant.
const List<Locale> supportedAppLocales = <Locale>[
  Locale('en'),
  Locale('pt', 'BR'),
];

/// Resolution rule: any Portuguese platform locale resolves to pt-BR;
/// everything else falls back to English.
Locale resolveAppLocale(Locale? platformLocale) {
  final language = platformLocale?.languageCode.toLowerCase();
  return language == 'pt' ? const Locale('pt', 'BR') : const Locale('en');
}

/// Maps a stored override (`en`, `pt`) to a concrete locale. `null` means
/// follow the platform locale.
Locale? appLocaleOverride(String? languageCode) {
  if (languageCode == null || languageCode.trim().isEmpty) return null;
  return resolveAppLocale(Locale(languageCode.trim()));
}

/// Strings for the current [Localizations] scope.
extension AppStringsContext on BuildContext {
  AppStrings get strings =>
      Localizations.of<AppStrings>(this, AppStrings) ?? const AppStringsEn();
}

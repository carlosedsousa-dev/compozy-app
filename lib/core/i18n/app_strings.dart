import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Every user-facing string owned by the localized surfaces.
///
/// The enum is the canonical key list: both locale switches are
/// exhaustive, so a key without an English or pt-BR value does not
/// compile.
enum AppStringKey {
  loopsStatusQueued,
  loopsStatusRunning,
  loopsStatusDone,
  loopsStatusFailed,
  loopsStatusBlocked,
  loopsStatusExhausted,
  loopsStatusStalled,
  loopsStatusCancelled,
  loopsStatusNoOp,
  loopsStatusUnknown,
  loopsInputCountOne,
  loopsInputCountMany,
  loopsContract,
  loopsRunLoop,
  loopsRunLoopSemantics,
  loopsCatalogTitle,
  loopsFilterAll,
  loopsCategoryFilterSemantics,
  loopsEmptyFilteredTitle,
  loopsEmptyFilteredMessage,
  loopsEmptyTitle,
  loopsEmptyMessage,
  loopsResetFilter,
  loopsRefresh,
  loopsErrorTitle,
  loopsErrorMessage,
  loopsRetry,
  loopsClose,
  loopsDescriptionLabel,
  loopsContractLabel,
  loopsNoContract,
  loopsGoal,
  loopsDefinitionOfDone,
  loopsIterationCap,
  loopsOnExhausted,
  loopsInputSchemaLabel,
  loopsNoInputParameters,
  loopsDefaultValue,
  loopsRequiredField,
  loopsInvalidNumber,
  loopsFixInvalidJson,
  loopsDiscardChangesTitle,
  loopsDiscardChangesBody,
  loopsKeepEditing,
  loopsDiscard,
  loopsDispatchedSnack,
  loopsDispatchFailed,
  loopsRunTitle,
  loopsRunSubtitle,
  loopsResultExhaustedTitle,
  loopsResultStalledTitle,
  loopsResultFailedTitle,
  loopsResultBlockedTitle,
  loopsResultCancelledTitle,
  loopsResultDispatchedTitle,
  loopsResultExhaustedBody,
  loopsResultStalledBody,
  loopsResultDaemonStatus,
  loopsResultAcceptedBody,
  loopsRunId,
  loopsStatusLabel,
  loopsLoopName,
  loopsDone,
  loopsParametersLabel,
  loopsNoInputsForLoop,
  loopsFieldRequiredMark,
  loopsEnterField,
  loopsInvalidJsonField,
  loopsMissingClosingBracket,
  automationsTitle,
  automationsScheduledTab,
  automationsScheduledTabCount,
  automationsScheduledTabSemantics,
  automationsTriggersTab,
  automationsTriggersTabCount,
  automationsTriggersTabSemantics,
  automationsJobsErrorTitle,
  automationsJobsErrorMessage,
  automationsEmptyTitle,
  automationsEmptyMessage,
  automationsTriggersErrorTitle,
  automationsTriggersErrorMessage,
  automationsTriggersEmptyTitle,
  automationsTriggersEmptyMessage,
  automationsRefresh,
  automationsRetry,
  automationsRunTriggered,
  automationsTriggerFailed,
  automationsUnableTriggerRun,
  automationsCancelRunTitle,
  automationsCancelRunBody,
  automationsKeepRunning,
  automationsCancelRunButton,
  automationsRunCancelled,
  automationsCancelFailed,
  automationsUnableCancelRun,
  automationsClose,
  automationsRunNow,
  automationsPromptLabel,
  automationsShowLess,
  automationsShowFullPrompt,
  automationsConfigurationLabel,
  automationsScheduleLabel,
  automationsManualTriggerOnly,
  automationsScheduleWithExpr,
  automationsRetryPolicyLabel,
  automationsFireLimitLabel,
  automationsScopeLabel,
  automationsRunHistoryLabel,
  automationsRefreshHistoryTooltip,
  automationsHistoryErrorTitle,
  automationsNoRunHistory,
  automationsDuration,
  automationsSkipped,
  automationsCancelButton,
  automationsCardSemantics,
  automationsLastRun,
  automationsNoRunsYet,
  automationsTriggerSemantics,
  automationsEventLine,
  automationsWebhookTrigger,
  automationsCopyWebhookSlug,
  automationsSlugCopied,
  automationsNoFiresYet,
  automationsStatusRunning,
  automationsStatusCompleted,
  automationsStatusFailed,
  automationsStatusCanceled,
  automationsStatusScheduled,
  automationsStatusDelegated,
  automationsStatusActive,
  automationsStatusPaused,
  automationsSchedulerPausedTitle,
  automationsSchedulerPausedBody,
  automationsSchedulerActive,
  automationsQueuedCount,
  automationsNeedsAttentionCount,
  automationsZeroQueued,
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
  themeSwitchToDark,
  themeSwitchToLight,
  settingsAboutSubtitle,
  settingsAboutVersion,
  settingsAboutLicense,
  settingsAboutLicenseNote,
  settingsAboutRepository,
  settingsAboutCopyLink,
  settingsAboutLinkCopied,
  settingsAboutDaemonVersion,
  sessionsLoadErrorTitle,
  sessionsLoadErrorBody,
  sessionsSearchHint,
  sessionsSearchClearSemantics,
  sessionsClearSearch,
  sessionsFilterAll,
  sessionsFilterNeedsYou,
  sessionsFilterActive,
  sessionsFilterStarting,
  sessionsFilterStopping,
  sessionsFilterStopped,
  sessionsNoMatchTitle,
  sessionsNoMatchBody,
  sessionsNoSessionsTitle,
  sessionsNoSessionsForState,
  sessionsClearFilter,
  sessionsEmptyBody,
  sessionsRefresh,
  sessionsJustNow,
  sessionsMinutesAgo,
  sessionsHoursAgo,
  sessionsDaysAgo,
  sessionsBusySendError,
  sessionsSendPromptFailure,
  sessionsApprovalRequested,
  sessionsToolApproved,
  sessionsToolRejected,
  sessionsStoppedBanner,
  sessionsBusyBanner,
  sessionsBackToSessions,
  sessionsSubagentsHierarchy,
  sessionsScrollToLatestSemantics,
  sessionsThinking,
  sessionsNoMessagesTitle,
  sessionsNoMessagesBody,
  sessionsInspectWorkspace,
  sessionsInspectWorkspacePrompt,
  sessionsTranscriptErrorTitle,
  sessionsTranscriptErrorBody,
  sessionsPromptHintStopped,
  sessionsPromptHintBusy,
  sessionsPromptHintIdle,
  sessionsSendPromptSemantics,
  sessionsNeedsYou,
  sessionsToolLabel,
  sessionsReject,
  sessionsApprove,
  sessionsApproved,
  sessionsRejected,
  sessionsQueued,
  sessionsRunning,
  sessionsCopyMessageSemantics,
  sessionsMessageCopied,
  sessionsCopy,
  sessionsCopyCode,
  sessionsCodeCopied,
  sessionsToolsExecuted,
  sessionsToolPillExpanded,
  sessionsToolPillCollapsed,
  sessionsApprovalFallbackDescription,
  sessionsSubagentsActiveCount,
  sessionsSubagentsLaneCount,
  sessionsToolStatusSemantics,
  sessionsToolStatusExpandedSemantics,
  sessionsToolStatusCollapsedSemantics,
  sessionsCloseDrawer,
  sessionsRootSession,
  sessionsSpawnedChildLanes,
  sessionsNoSubagentsTitle,
  sessionsNoSubagentsBody,
  sessionsLaneDepth,
  sessionsToolInput,
  sessionsToolOutput,
  sessionsApprovalFailure,
  clarificationPanelTitle,
  clarificationPanelCount,
  clarificationQuestionTitle,
  clarificationFromAgent,
  clarificationDeadline,
  clarificationNoDeadline,
  clarificationExpiredLabel,
  clarificationExpiredBody,
  clarificationAnswerHint,
  clarificationOtherAnswer,
  clarificationOtherAnswerHide,
  clarificationSubmit,
  clarificationSubmitting,
  clarificationSubmitSemantics,
  clarificationAnswerFailed,
  clarificationAnswerSent,
  clarificationLoadFailed,
  clarificationRetry,
  agentsTitle,
  agentsWorkingCount,
  agentsNeedsAttentionCount,
  agentsSearchHint,
  agentsSearchClearSemantics,
  agentsClearSearch,
  agentsFilterAll,
  agentsFilterWorking,
  agentsFilterNeedsYou,
  agentsFilterIdle,
  agentsFilterSemantics,
  agentsNoMatchTitle,
  agentsNoMatchBody,
  agentsClearFilters,
  agentsNoAgentsTitle,
  agentsNoAgentsBody,
  agentsRetry,
  agentsLoadErrorTitle,
  agentsLoadErrorBody,
  agentsCardSemantics,
  agentsRunningCount,
  agentsWaitingCount,
  agentsIdleNoSessions,
  agentsStatusWorking,
  agentsStatusNeedsYou,
  agentsStatusIdle,
  agentsClose,
  agentsSectionSessionPresence,
  agentsActiveSessionsLabel,
  agentsActiveSessionsValue,
  agentsTotalSessionsLabel,
  agentsSectionEffectiveRuntime,
  agentsSectionToolsets,
  agentsSectionSkills,
  agentsSectionActivity,
  agentsModelPinLabel,
  agentsNotPinned,
  agentsEffectiveProviderLabel,
  agentsReasoningEffortLabel,
  agentsPermissionsLabel,
  agentsNoToolsets,
  agentsNoSkills,
  agentsTelemetryUnavailable,
  agentsNoActivity,
  agentsTotalTokensLabel,
  agentsUsdEstimateLabel,
  agentsActivityEventsLabel,
  agentsActivityEventsValue,
  agentsWorkspacesBreakdown,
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

  /// loopsStatusQueued
  String get loopsStatusQueued => resolve(AppStringKey.loopsStatusQueued);

  /// loopsStatusRunning
  String get loopsStatusRunning => resolve(AppStringKey.loopsStatusRunning);

  /// loopsStatusDone
  String get loopsStatusDone => resolve(AppStringKey.loopsStatusDone);

  /// loopsStatusFailed
  String get loopsStatusFailed => resolve(AppStringKey.loopsStatusFailed);

  /// loopsStatusBlocked
  String get loopsStatusBlocked => resolve(AppStringKey.loopsStatusBlocked);

  /// loopsStatusExhausted
  String get loopsStatusExhausted => resolve(AppStringKey.loopsStatusExhausted);

  /// loopsStatusStalled
  String get loopsStatusStalled => resolve(AppStringKey.loopsStatusStalled);

  /// loopsStatusCancelled
  String get loopsStatusCancelled => resolve(AppStringKey.loopsStatusCancelled);

  /// loopsStatusNoOp
  String get loopsStatusNoOp => resolve(AppStringKey.loopsStatusNoOp);

  /// loopsStatusUnknown
  String get loopsStatusUnknown => resolve(AppStringKey.loopsStatusUnknown);

  /// loopsInputCount
  ///
  /// English keeps the established copy verbatim for every count; pt-BR
  /// overrides this getter to agree with the number.
  String loopsInputCount(int count) =>
      _fill(resolve(AppStringKey.loopsInputCountMany), {'count': '$count'});

  /// loopsContract
  String get loopsContract => resolve(AppStringKey.loopsContract);

  /// loopsRunLoop
  String get loopsRunLoop => resolve(AppStringKey.loopsRunLoop);

  /// loopsRunLoopSemantics
  String loopsRunLoopSemantics(String name) =>
      _fill(resolve(AppStringKey.loopsRunLoopSemantics), {'name': name});

  /// loopsCatalogTitle
  String get loopsCatalogTitle => resolve(AppStringKey.loopsCatalogTitle);

  /// loopsFilterAll
  String get loopsFilterAll => resolve(AppStringKey.loopsFilterAll);

  /// loopsCategoryFilterSemantics
  String loopsCategoryFilterSemantics(String category) => _fill(
    resolve(AppStringKey.loopsCategoryFilterSemantics),
    {'category': category},
  );

  /// loopsEmptyFilteredTitle
  String loopsEmptyFilteredTitle(String category) => _fill(
    resolve(AppStringKey.loopsEmptyFilteredTitle),
    {'category': category},
  );

  /// loopsEmptyFilteredMessage
  String loopsEmptyFilteredMessage(String category) => _fill(
    resolve(AppStringKey.loopsEmptyFilteredMessage),
    {'category': category},
  );

  /// loopsEmptyTitle
  String get loopsEmptyTitle => resolve(AppStringKey.loopsEmptyTitle);

  /// loopsEmptyMessage
  String get loopsEmptyMessage => resolve(AppStringKey.loopsEmptyMessage);

  /// loopsResetFilter
  String get loopsResetFilter => resolve(AppStringKey.loopsResetFilter);

  /// loopsRefresh
  String get loopsRefresh => resolve(AppStringKey.loopsRefresh);

  /// loopsErrorTitle
  String get loopsErrorTitle => resolve(AppStringKey.loopsErrorTitle);

  /// loopsErrorMessage
  String get loopsErrorMessage => resolve(AppStringKey.loopsErrorMessage);

  /// loopsRetry
  String get loopsRetry => resolve(AppStringKey.loopsRetry);

  /// loopsClose
  String get loopsClose => resolve(AppStringKey.loopsClose);

  /// loopsDescriptionLabel
  String get loopsDescriptionLabel =>
      resolve(AppStringKey.loopsDescriptionLabel);

  /// loopsContractLabel
  String get loopsContractLabel => resolve(AppStringKey.loopsContractLabel);

  /// loopsNoContract
  String get loopsNoContract => resolve(AppStringKey.loopsNoContract);

  /// loopsGoal
  String get loopsGoal => resolve(AppStringKey.loopsGoal);

  /// loopsDefinitionOfDone
  String get loopsDefinitionOfDone =>
      resolve(AppStringKey.loopsDefinitionOfDone);

  /// loopsIterationCap
  String get loopsIterationCap => resolve(AppStringKey.loopsIterationCap);

  /// loopsOnExhausted
  String get loopsOnExhausted => resolve(AppStringKey.loopsOnExhausted);

  /// loopsInputSchemaLabel
  String get loopsInputSchemaLabel =>
      resolve(AppStringKey.loopsInputSchemaLabel);

  /// loopsNoInputParameters
  String get loopsNoInputParameters =>
      resolve(AppStringKey.loopsNoInputParameters);

  /// loopsDefaultValue
  String loopsDefaultValue(String value) =>
      _fill(resolve(AppStringKey.loopsDefaultValue), {'value': value});

  /// loopsRequiredField
  String loopsRequiredField(String field) =>
      _fill(resolve(AppStringKey.loopsRequiredField), {'field': field});

  /// loopsInvalidNumber
  String loopsInvalidNumber(String field) =>
      _fill(resolve(AppStringKey.loopsInvalidNumber), {'field': field});

  /// loopsFixInvalidJson
  String loopsFixInvalidJson(String field) =>
      _fill(resolve(AppStringKey.loopsFixInvalidJson), {'field': field});

  /// loopsDiscardChangesTitle
  String get loopsDiscardChangesTitle =>
      resolve(AppStringKey.loopsDiscardChangesTitle);

  /// loopsDiscardChangesBody
  String get loopsDiscardChangesBody =>
      resolve(AppStringKey.loopsDiscardChangesBody);

  /// loopsKeepEditing
  String get loopsKeepEditing => resolve(AppStringKey.loopsKeepEditing);

  /// loopsDiscard
  String get loopsDiscard => resolve(AppStringKey.loopsDiscard);

  /// loopsDispatchedSnack
  String loopsDispatchedSnack(String runId) =>
      _fill(resolve(AppStringKey.loopsDispatchedSnack), {'runId': runId});

  /// loopsDispatchFailed
  String get loopsDispatchFailed => resolve(AppStringKey.loopsDispatchFailed);

  /// loopsRunTitle
  String loopsRunTitle(String name) =>
      _fill(resolve(AppStringKey.loopsRunTitle), {'name': name});

  /// loopsRunSubtitle
  String get loopsRunSubtitle => resolve(AppStringKey.loopsRunSubtitle);

  /// loopsResultExhaustedTitle
  String get loopsResultExhaustedTitle =>
      resolve(AppStringKey.loopsResultExhaustedTitle);

  /// loopsResultStalledTitle
  String get loopsResultStalledTitle =>
      resolve(AppStringKey.loopsResultStalledTitle);

  /// loopsResultFailedTitle
  String get loopsResultFailedTitle =>
      resolve(AppStringKey.loopsResultFailedTitle);

  /// loopsResultBlockedTitle
  String get loopsResultBlockedTitle =>
      resolve(AppStringKey.loopsResultBlockedTitle);

  /// loopsResultCancelledTitle
  String get loopsResultCancelledTitle =>
      resolve(AppStringKey.loopsResultCancelledTitle);

  /// loopsResultDispatchedTitle
  String get loopsResultDispatchedTitle =>
      resolve(AppStringKey.loopsResultDispatchedTitle);

  /// loopsResultExhaustedBody
  String get loopsResultExhaustedBody =>
      resolve(AppStringKey.loopsResultExhaustedBody);

  /// loopsResultStalledBody
  String get loopsResultStalledBody =>
      resolve(AppStringKey.loopsResultStalledBody);

  /// loopsResultDaemonStatus
  String loopsResultDaemonStatus(String status) =>
      _fill(resolve(AppStringKey.loopsResultDaemonStatus), {'status': status});

  /// loopsResultAcceptedBody
  String get loopsResultAcceptedBody =>
      resolve(AppStringKey.loopsResultAcceptedBody);

  /// loopsRunId
  String get loopsRunId => resolve(AppStringKey.loopsRunId);

  /// loopsStatusLabel
  String get loopsStatusLabel => resolve(AppStringKey.loopsStatusLabel);

  /// loopsLoopName
  String get loopsLoopName => resolve(AppStringKey.loopsLoopName);

  /// loopsDone
  String get loopsDone => resolve(AppStringKey.loopsDone);

  /// loopsParametersLabel
  String get loopsParametersLabel => resolve(AppStringKey.loopsParametersLabel);

  /// loopsNoInputsForLoop
  String get loopsNoInputsForLoop =>
      resolve(AppStringKey.loopsNoInputsForLoop);

  /// loopsFieldRequiredMark
  String get loopsFieldRequiredMark =>
      resolve(AppStringKey.loopsFieldRequiredMark);

  /// loopsEnterField
  String loopsEnterField(String field) =>
      _fill(resolve(AppStringKey.loopsEnterField), {'field': field});

  /// loopsInvalidJsonField
  String loopsInvalidJsonField(String field, String reason) => _fill(
    resolve(AppStringKey.loopsInvalidJsonField),
    {'field': field, 'reason': reason},
  );

  /// loopsMissingClosingBracket
  String get loopsMissingClosingBracket =>
      resolve(AppStringKey.loopsMissingClosingBracket);

  /// automationsTitle
  String get automationsTitle => resolve(AppStringKey.automationsTitle);

  /// automationsScheduledTab
  String automationsScheduledTab(int? count) => count == null
      ? resolve(AppStringKey.automationsScheduledTab)
      : _fill(
          resolve(AppStringKey.automationsScheduledTabCount),
          {'count': '$count'},
        );

  /// automationsScheduledTabSemantics
  String get automationsScheduledTabSemantics =>
      resolve(AppStringKey.automationsScheduledTabSemantics);

  /// automationsTriggersTab
  String automationsTriggersTab(int? count) => count == null
      ? resolve(AppStringKey.automationsTriggersTab)
      : _fill(
          resolve(AppStringKey.automationsTriggersTabCount),
          {'count': '$count'},
        );

  /// automationsTriggersTabSemantics
  String get automationsTriggersTabSemantics =>
      resolve(AppStringKey.automationsTriggersTabSemantics);

  /// automationsJobsErrorTitle
  String get automationsJobsErrorTitle =>
      resolve(AppStringKey.automationsJobsErrorTitle);

  /// automationsJobsErrorMessage
  String get automationsJobsErrorMessage =>
      resolve(AppStringKey.automationsJobsErrorMessage);

  /// automationsEmptyTitle
  String get automationsEmptyTitle =>
      resolve(AppStringKey.automationsEmptyTitle);

  /// automationsEmptyMessage
  String get automationsEmptyMessage =>
      resolve(AppStringKey.automationsEmptyMessage);

  /// automationsTriggersErrorTitle
  String get automationsTriggersErrorTitle =>
      resolve(AppStringKey.automationsTriggersErrorTitle);

  /// automationsTriggersErrorMessage
  String get automationsTriggersErrorMessage =>
      resolve(AppStringKey.automationsTriggersErrorMessage);

  /// automationsTriggersEmptyTitle
  String get automationsTriggersEmptyTitle =>
      resolve(AppStringKey.automationsTriggersEmptyTitle);

  /// automationsTriggersEmptyMessage
  String get automationsTriggersEmptyMessage =>
      resolve(AppStringKey.automationsTriggersEmptyMessage);

  /// automationsRefresh
  String get automationsRefresh => resolve(AppStringKey.automationsRefresh);

  /// automationsRetry
  String get automationsRetry => resolve(AppStringKey.automationsRetry);

  /// automationsRunTriggered
  String get automationsRunTriggered =>
      resolve(AppStringKey.automationsRunTriggered);

  /// automationsTriggerFailed
  String automationsTriggerFailed(String message) => _fill(
    resolve(AppStringKey.automationsTriggerFailed),
    {'message': message},
  );

  /// automationsUnableTriggerRun
  String get automationsUnableTriggerRun =>
      resolve(AppStringKey.automationsUnableTriggerRun);

  /// automationsCancelRunTitle
  String get automationsCancelRunTitle =>
      resolve(AppStringKey.automationsCancelRunTitle);

  /// automationsCancelRunBody
  String get automationsCancelRunBody =>
      resolve(AppStringKey.automationsCancelRunBody);

  /// automationsKeepRunning
  String get automationsKeepRunning =>
      resolve(AppStringKey.automationsKeepRunning);

  /// automationsCancelRunButton
  String get automationsCancelRunButton =>
      resolve(AppStringKey.automationsCancelRunButton);

  /// automationsRunCancelled
  String get automationsRunCancelled =>
      resolve(AppStringKey.automationsRunCancelled);

  /// automationsCancelFailed
  String automationsCancelFailed(String message) => _fill(
    resolve(AppStringKey.automationsCancelFailed),
    {'message': message},
  );

  /// automationsUnableCancelRun
  String get automationsUnableCancelRun =>
      resolve(AppStringKey.automationsUnableCancelRun);

  /// automationsClose
  String get automationsClose => resolve(AppStringKey.automationsClose);

  /// automationsRunNow
  String get automationsRunNow => resolve(AppStringKey.automationsRunNow);

  /// automationsPromptLabel
  String get automationsPromptLabel =>
      resolve(AppStringKey.automationsPromptLabel);

  /// automationsShowLess
  String get automationsShowLess => resolve(AppStringKey.automationsShowLess);

  /// automationsShowFullPrompt
  String get automationsShowFullPrompt =>
      resolve(AppStringKey.automationsShowFullPrompt);

  /// automationsConfigurationLabel
  String get automationsConfigurationLabel =>
      resolve(AppStringKey.automationsConfigurationLabel);

  /// automationsScheduleLabel
  String get automationsScheduleLabel =>
      resolve(AppStringKey.automationsScheduleLabel);

  /// automationsManualTriggerOnly
  String get automationsManualTriggerOnly =>
      resolve(AppStringKey.automationsManualTriggerOnly);

  /// automationsScheduleWithExpr
  String automationsScheduleWithExpr(String schedule, String expr) => _fill(
    resolve(AppStringKey.automationsScheduleWithExpr),
    {'schedule': schedule, 'expr': expr},
  );

  /// automationsRetryPolicyLabel
  String get automationsRetryPolicyLabel =>
      resolve(AppStringKey.automationsRetryPolicyLabel);

  /// automationsFireLimitLabel
  String get automationsFireLimitLabel =>
      resolve(AppStringKey.automationsFireLimitLabel);

  /// automationsScopeLabel
  String get automationsScopeLabel =>
      resolve(AppStringKey.automationsScopeLabel);

  /// automationsRunHistoryLabel
  String get automationsRunHistoryLabel =>
      resolve(AppStringKey.automationsRunHistoryLabel);

  /// automationsRefreshHistoryTooltip
  String get automationsRefreshHistoryTooltip =>
      resolve(AppStringKey.automationsRefreshHistoryTooltip);

  /// automationsHistoryErrorTitle
  String get automationsHistoryErrorTitle =>
      resolve(AppStringKey.automationsHistoryErrorTitle);

  /// automationsNoRunHistory
  String get automationsNoRunHistory =>
      resolve(AppStringKey.automationsNoRunHistory);

  /// automationsDuration
  String automationsDuration(String duration) =>
      _fill(resolve(AppStringKey.automationsDuration), {'duration': duration});

  /// automationsSkipped
  String automationsSkipped(String reason) =>
      _fill(resolve(AppStringKey.automationsSkipped), {'reason': reason});

  /// automationsCancelButton
  String get automationsCancelButton =>
      resolve(AppStringKey.automationsCancelButton);

  /// automationsCardSemantics
  String automationsCardSemantics(
    String name,
    String schedule,
    String target,
  ) => _fill(resolve(AppStringKey.automationsCardSemantics), {
    'name': name,
    'schedule': schedule,
    'target': target,
  });

  /// automationsLastRun
  String automationsLastRun(String status) =>
      _fill(resolve(AppStringKey.automationsLastRun), {'status': status});

  /// automationsNoRunsYet
  String get automationsNoRunsYet => resolve(AppStringKey.automationsNoRunsYet);

  /// automationsTriggerSemantics
  String automationsTriggerSemantics(
    String name,
    String event,
    String target,
  ) => _fill(resolve(AppStringKey.automationsTriggerSemantics), {
    'name': name,
    'event': event,
    'target': target,
  });

  /// automationsEventLine
  String automationsEventLine(String event) =>
      _fill(resolve(AppStringKey.automationsEventLine), {'event': event});

  /// automationsWebhookTrigger
  String get automationsWebhookTrigger =>
      resolve(AppStringKey.automationsWebhookTrigger);

  /// automationsCopyWebhookSlug
  String get automationsCopyWebhookSlug =>
      resolve(AppStringKey.automationsCopyWebhookSlug);

  /// automationsSlugCopied
  String get automationsSlugCopied =>
      resolve(AppStringKey.automationsSlugCopied);

  /// automationsNoFiresYet
  String get automationsNoFiresYet =>
      resolve(AppStringKey.automationsNoFiresYet);

  /// automationsStatusRunning
  String get automationsStatusRunning =>
      resolve(AppStringKey.automationsStatusRunning);

  /// automationsStatusCompleted
  String get automationsStatusCompleted =>
      resolve(AppStringKey.automationsStatusCompleted);

  /// automationsStatusFailed
  String get automationsStatusFailed =>
      resolve(AppStringKey.automationsStatusFailed);

  /// automationsStatusCanceled
  String get automationsStatusCanceled =>
      resolve(AppStringKey.automationsStatusCanceled);

  /// automationsStatusScheduled
  String get automationsStatusScheduled =>
      resolve(AppStringKey.automationsStatusScheduled);

  /// automationsStatusDelegated
  String get automationsStatusDelegated =>
      resolve(AppStringKey.automationsStatusDelegated);

  /// automationsStatusActive
  String get automationsStatusActive =>
      resolve(AppStringKey.automationsStatusActive);

  /// automationsStatusPaused
  String get automationsStatusPaused =>
      resolve(AppStringKey.automationsStatusPaused);

  /// automationsSchedulerPausedTitle
  String get automationsSchedulerPausedTitle =>
      resolve(AppStringKey.automationsSchedulerPausedTitle);

  /// automationsSchedulerPausedBody
  String get automationsSchedulerPausedBody =>
      resolve(AppStringKey.automationsSchedulerPausedBody);

  /// automationsSchedulerActive
  String get automationsSchedulerActive =>
      resolve(AppStringKey.automationsSchedulerActive);

  /// automationsQueuedCount
  String automationsQueuedCount(int count) =>
      _fill(resolve(AppStringKey.automationsQueuedCount), {'count': '$count'});

  /// automationsNeedsAttentionCount
  String automationsNeedsAttentionCount(int count) => _fill(
    resolve(AppStringKey.automationsNeedsAttentionCount),
    {'count': '$count'},
  );

  /// automationsZeroQueued
  String get automationsZeroQueued =>
      resolve(AppStringKey.automationsZeroQueued);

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

  /// themeSwitchToDark
  String get themeSwitchToDark => resolve(AppStringKey.themeSwitchToDark);

  /// themeSwitchToLight
  String get themeSwitchToLight => resolve(AppStringKey.themeSwitchToLight);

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
  /// sessionsLoadErrorTitle
  String get sessionsLoadErrorTitle =>
      resolve(AppStringKey.sessionsLoadErrorTitle);

  /// sessionsLoadErrorBody
  String get sessionsLoadErrorBody =>
      resolve(AppStringKey.sessionsLoadErrorBody);

  /// sessionsSearchHint
  String get sessionsSearchHint => resolve(AppStringKey.sessionsSearchHint);

  /// sessionsSearchClearSemantics
  String get sessionsSearchClearSemantics =>
      resolve(AppStringKey.sessionsSearchClearSemantics);

  /// sessionsClearSearch
  String get sessionsClearSearch => resolve(AppStringKey.sessionsClearSearch);

  /// sessionsFilterAll
  String get sessionsFilterAll => resolve(AppStringKey.sessionsFilterAll);

  /// sessionsFilterNeedsYou
  String get sessionsFilterNeedsYou =>
      resolve(AppStringKey.sessionsFilterNeedsYou);

  /// sessionsFilterActive
  String get sessionsFilterActive => resolve(AppStringKey.sessionsFilterActive);

  /// sessionsFilterStarting
  String get sessionsFilterStarting =>
      resolve(AppStringKey.sessionsFilterStarting);

  /// sessionsFilterStopping
  String get sessionsFilterStopping =>
      resolve(AppStringKey.sessionsFilterStopping);

  /// sessionsFilterStopped
  String get sessionsFilterStopped =>
      resolve(AppStringKey.sessionsFilterStopped);

  /// sessionsNoMatchTitle
  String get sessionsNoMatchTitle => resolve(AppStringKey.sessionsNoMatchTitle);

  /// sessionsNoMatchBody
  String sessionsNoMatchBody(String query) =>
      _fill(resolve(AppStringKey.sessionsNoMatchBody), {'query': query});

  /// sessionsNoSessionsTitle
  String get sessionsNoSessionsTitle =>
      resolve(AppStringKey.sessionsNoSessionsTitle);

  /// sessionsNoSessionsForState
  String sessionsNoSessionsForState(String state) =>
      _fill(resolve(AppStringKey.sessionsNoSessionsForState), {'state': state});

  /// sessionsClearFilter
  String get sessionsClearFilter => resolve(AppStringKey.sessionsClearFilter);

  /// sessionsEmptyBody
  String get sessionsEmptyBody => resolve(AppStringKey.sessionsEmptyBody);

  /// sessionsRefresh
  String get sessionsRefresh => resolve(AppStringKey.sessionsRefresh);

  /// sessionsJustNow
  String get sessionsJustNow => resolve(AppStringKey.sessionsJustNow);

  /// sessionsMinutesAgo
  String sessionsMinutesAgo(int minutes) =>
      _fill(resolve(AppStringKey.sessionsMinutesAgo), {'minutes': '$minutes'});

  /// sessionsHoursAgo
  String sessionsHoursAgo(int hours) =>
      _fill(resolve(AppStringKey.sessionsHoursAgo), {'hours': '$hours'});

  /// sessionsDaysAgo
  String sessionsDaysAgo(int days) =>
      _fill(resolve(AppStringKey.sessionsDaysAgo), {'days': '$days'});

  /// sessionsBusySendError
  String get sessionsBusySendError =>
      resolve(AppStringKey.sessionsBusySendError);

  /// sessionsSendPromptFailure
  String sessionsSendPromptFailure(String error) =>
      _fill(resolve(AppStringKey.sessionsSendPromptFailure), {'error': error});

  /// sessionsApprovalRequested
  String sessionsApprovalRequested(String tool) =>
      _fill(resolve(AppStringKey.sessionsApprovalRequested), {'tool': tool});

  /// sessionsToolApproved
  String get sessionsToolApproved => resolve(AppStringKey.sessionsToolApproved);

  /// sessionsToolRejected
  String get sessionsToolRejected => resolve(AppStringKey.sessionsToolRejected);

  /// sessionsStoppedBanner
  String get sessionsStoppedBanner =>
      resolve(AppStringKey.sessionsStoppedBanner);

  /// sessionsBusyBanner
  String get sessionsBusyBanner => resolve(AppStringKey.sessionsBusyBanner);

  /// sessionsBackToSessions
  String get sessionsBackToSessions =>
      resolve(AppStringKey.sessionsBackToSessions);

  /// sessionsSubagentsHierarchy
  String get sessionsSubagentsHierarchy =>
      resolve(AppStringKey.sessionsSubagentsHierarchy);

  /// sessionsScrollToLatestSemantics
  String get sessionsScrollToLatestSemantics =>
      resolve(AppStringKey.sessionsScrollToLatestSemantics);

  /// sessionsThinking
  String get sessionsThinking => resolve(AppStringKey.sessionsThinking);

  /// sessionsNoMessagesTitle
  String get sessionsNoMessagesTitle =>
      resolve(AppStringKey.sessionsNoMessagesTitle);

  /// sessionsNoMessagesBody
  String get sessionsNoMessagesBody =>
      resolve(AppStringKey.sessionsNoMessagesBody);

  /// sessionsInspectWorkspace
  String get sessionsInspectWorkspace =>
      resolve(AppStringKey.sessionsInspectWorkspace);

  /// sessionsInspectWorkspacePrompt
  String get sessionsInspectWorkspacePrompt =>
      resolve(AppStringKey.sessionsInspectWorkspacePrompt);

  /// sessionsTranscriptErrorTitle
  String get sessionsTranscriptErrorTitle =>
      resolve(AppStringKey.sessionsTranscriptErrorTitle);

  /// sessionsTranscriptErrorBody
  String get sessionsTranscriptErrorBody =>
      resolve(AppStringKey.sessionsTranscriptErrorBody);

  /// sessionsPromptHintStopped
  String get sessionsPromptHintStopped =>
      resolve(AppStringKey.sessionsPromptHintStopped);

  /// sessionsPromptHintBusy
  String get sessionsPromptHintBusy =>
      resolve(AppStringKey.sessionsPromptHintBusy);

  /// sessionsPromptHintIdle
  String get sessionsPromptHintIdle =>
      resolve(AppStringKey.sessionsPromptHintIdle);

  /// sessionsSendPromptSemantics
  String get sessionsSendPromptSemantics =>
      resolve(AppStringKey.sessionsSendPromptSemantics);

  /// sessionsNeedsYou
  String get sessionsNeedsYou => resolve(AppStringKey.sessionsNeedsYou);

  /// sessionsToolLabel
  String sessionsToolLabel(String tool) =>
      _fill(resolve(AppStringKey.sessionsToolLabel), {'tool': tool});

  /// sessionsReject
  String get sessionsReject => resolve(AppStringKey.sessionsReject);

  /// sessionsApprove
  String get sessionsApprove => resolve(AppStringKey.sessionsApprove);

  /// sessionsApproved
  String get sessionsApproved => resolve(AppStringKey.sessionsApproved);

  /// sessionsRejected
  String get sessionsRejected => resolve(AppStringKey.sessionsRejected);

  /// sessionsQueued
  String get sessionsQueued => resolve(AppStringKey.sessionsQueued);

  /// sessionsRunning
  String get sessionsRunning => resolve(AppStringKey.sessionsRunning);

  /// sessionsCopyMessageSemantics
  String get sessionsCopyMessageSemantics =>
      resolve(AppStringKey.sessionsCopyMessageSemantics);

  /// sessionsMessageCopied
  String get sessionsMessageCopied =>
      resolve(AppStringKey.sessionsMessageCopied);

  /// sessionsCopy
  String get sessionsCopy => resolve(AppStringKey.sessionsCopy);

  /// sessionsCopyCode
  String get sessionsCopyCode => resolve(AppStringKey.sessionsCopyCode);

  /// sessionsCodeCopied
  String get sessionsCodeCopied => resolve(AppStringKey.sessionsCodeCopied);

  /// sessionsToolsExecuted
  String sessionsToolsExecuted(int count) =>
      _fill(resolve(AppStringKey.sessionsToolsExecuted), {'count': '$count'});

  /// sessionsToolPillExpanded
  String sessionsToolPillExpanded(String summary) => _fill(
    resolve(AppStringKey.sessionsToolPillExpanded),
    {'summary': summary},
  );

  /// sessionsToolPillCollapsed
  String sessionsToolPillCollapsed(String summary) => _fill(
    resolve(AppStringKey.sessionsToolPillCollapsed),
    {'summary': summary},
  );

  /// sessionsApprovalFallbackDescription
  String get sessionsApprovalFallbackDescription =>
      resolve(AppStringKey.sessionsApprovalFallbackDescription);

  /// sessionsSubagentsActiveCount
  String sessionsSubagentsActiveCount(int count) => _fill(
    resolve(AppStringKey.sessionsSubagentsActiveCount),
    {'count': '$count'},
  );

  /// sessionsSubagentsLaneCount
  String sessionsSubagentsLaneCount(int count) => _fill(
    resolve(AppStringKey.sessionsSubagentsLaneCount),
    {'count': '$count'},
  );

  /// sessionsToolStatusSemantics
  String sessionsToolStatusSemantics(String tool, String status) => _fill(
    resolve(AppStringKey.sessionsToolStatusSemantics),
    {'tool': tool, 'status': status},
  );

  /// sessionsToolStatusExpandedSemantics
  String sessionsToolStatusExpandedSemantics(String tool, String status) =>
      _fill(resolve(AppStringKey.sessionsToolStatusExpandedSemantics), {
        'tool': tool,
        'status': status,
      });

  /// sessionsToolStatusCollapsedSemantics
  String sessionsToolStatusCollapsedSemantics(String tool, String status) =>
      _fill(resolve(AppStringKey.sessionsToolStatusCollapsedSemantics), {
        'tool': tool,
        'status': status,
      });

  /// sessionsCloseDrawer
  String get sessionsCloseDrawer => resolve(AppStringKey.sessionsCloseDrawer);

  /// sessionsRootSession
  String get sessionsRootSession => resolve(AppStringKey.sessionsRootSession);

  /// sessionsSpawnedChildLanes
  String get sessionsSpawnedChildLanes =>
      resolve(AppStringKey.sessionsSpawnedChildLanes);

  /// sessionsNoSubagentsTitle
  String get sessionsNoSubagentsTitle =>
      resolve(AppStringKey.sessionsNoSubagentsTitle);

  /// sessionsNoSubagentsBody
  String get sessionsNoSubagentsBody =>
      resolve(AppStringKey.sessionsNoSubagentsBody);

  /// sessionsLaneDepth
  String sessionsLaneDepth(int depth) =>
      _fill(resolve(AppStringKey.sessionsLaneDepth), {'depth': '$depth'});

  /// sessionsToolInput
  String get sessionsToolInput => resolve(AppStringKey.sessionsToolInput);

  /// sessionsToolOutput
  String get sessionsToolOutput => resolve(AppStringKey.sessionsToolOutput);

  /// sessionsApprovalFailure
  String sessionsApprovalFailure(String error) => _fill(
        resolve(AppStringKey.sessionsApprovalFailure),
        {'error': error},
      );

  /// clarificationPanelTitle
  String get clarificationPanelTitle =>
      resolve(AppStringKey.clarificationPanelTitle);

  /// clarificationPanelCount
  String clarificationPanelCount(int count) => _fill(
        resolve(AppStringKey.clarificationPanelCount),
        {'count': '$count'},
      );

  /// clarificationQuestionTitle
  String get clarificationQuestionTitle =>
      resolve(AppStringKey.clarificationQuestionTitle);

  /// clarificationFromAgent
  String clarificationFromAgent(String agent) => _fill(
        resolve(AppStringKey.clarificationFromAgent),
        {'agent': agent},
      );

  /// clarificationDeadline
  String clarificationDeadline(String when) => _fill(
        resolve(AppStringKey.clarificationDeadline),
        {'when': when},
      );

  /// clarificationNoDeadline
  String get clarificationNoDeadline =>
      resolve(AppStringKey.clarificationNoDeadline);

  /// clarificationExpiredLabel
  String get clarificationExpiredLabel =>
      resolve(AppStringKey.clarificationExpiredLabel);

  /// clarificationExpiredBody
  String get clarificationExpiredBody =>
      resolve(AppStringKey.clarificationExpiredBody);

  /// clarificationAnswerHint
  String get clarificationAnswerHint =>
      resolve(AppStringKey.clarificationAnswerHint);

  /// clarificationOtherAnswer
  String get clarificationOtherAnswer =>
      resolve(AppStringKey.clarificationOtherAnswer);

  /// clarificationOtherAnswerHide
  String get clarificationOtherAnswerHide =>
      resolve(AppStringKey.clarificationOtherAnswerHide);

  /// clarificationSubmit
  String get clarificationSubmit => resolve(AppStringKey.clarificationSubmit);

  /// clarificationSubmitting
  String get clarificationSubmitting =>
      resolve(AppStringKey.clarificationSubmitting);

  /// clarificationSubmitSemantics
  String clarificationSubmitSemantics(String agent) => _fill(
        resolve(AppStringKey.clarificationSubmitSemantics),
        {'agent': agent},
      );

  /// clarificationAnswerFailed
  String clarificationAnswerFailed(String error) => _fill(
        resolve(AppStringKey.clarificationAnswerFailed),
        {'error': error},
      );

  /// clarificationAnswerSent
  String clarificationAnswerSent(String agent) => _fill(
        resolve(AppStringKey.clarificationAnswerSent),
        {'agent': agent},
      );

  /// clarificationLoadFailed
  String get clarificationLoadFailed =>
      resolve(AppStringKey.clarificationLoadFailed);

  /// clarificationRetry
  String get clarificationRetry => resolve(AppStringKey.clarificationRetry);

  /// agentsTitle
  String get agentsTitle => resolve(AppStringKey.agentsTitle);

  /// agentsWorkingCount
  String agentsWorkingCount(int count) =>
      _fill(resolve(AppStringKey.agentsWorkingCount), {'count': '$count'});

  /// agentsNeedsAttentionCount
  String agentsNeedsAttentionCount(int count) => _fill(
    resolve(AppStringKey.agentsNeedsAttentionCount),
    {'count': '$count'},
  );

  /// agentsSearchHint
  String get agentsSearchHint => resolve(AppStringKey.agentsSearchHint);

  /// agentsSearchClearSemantics
  String get agentsSearchClearSemantics =>
      resolve(AppStringKey.agentsSearchClearSemantics);

  /// agentsClearSearch
  String get agentsClearSearch => resolve(AppStringKey.agentsClearSearch);

  /// agentsFilterAll
  String get agentsFilterAll => resolve(AppStringKey.agentsFilterAll);

  /// agentsFilterWorking
  String get agentsFilterWorking => resolve(AppStringKey.agentsFilterWorking);

  /// agentsFilterNeedsYou
  String get agentsFilterNeedsYou => resolve(AppStringKey.agentsFilterNeedsYou);

  /// agentsFilterIdle
  String get agentsFilterIdle => resolve(AppStringKey.agentsFilterIdle);

  /// agentsFilterSemantics
  String agentsFilterSemantics(String label) =>
      _fill(resolve(AppStringKey.agentsFilterSemantics), {'label': label});

  /// agentsNoMatchTitle
  String get agentsNoMatchTitle => resolve(AppStringKey.agentsNoMatchTitle);

  /// agentsNoMatchBody
  String get agentsNoMatchBody => resolve(AppStringKey.agentsNoMatchBody);

  /// agentsClearFilters
  String get agentsClearFilters => resolve(AppStringKey.agentsClearFilters);

  /// agentsNoAgentsTitle
  String get agentsNoAgentsTitle => resolve(AppStringKey.agentsNoAgentsTitle);

  /// agentsNoAgentsBody
  String get agentsNoAgentsBody => resolve(AppStringKey.agentsNoAgentsBody);

  /// agentsRetry
  String get agentsRetry => resolve(AppStringKey.agentsRetry);

  /// agentsLoadErrorTitle
  String get agentsLoadErrorTitle => resolve(AppStringKey.agentsLoadErrorTitle);

  /// agentsLoadErrorBody
  String get agentsLoadErrorBody => resolve(AppStringKey.agentsLoadErrorBody);

  /// agentsCardSemantics
  String agentsCardSemantics(String label, String status) => _fill(
    resolve(AppStringKey.agentsCardSemantics),
    {'label': label, 'status': status},
  );

  /// agentsRunningCount
  String agentsRunningCount(int count) =>
      _fill(resolve(AppStringKey.agentsRunningCount), {'count': '$count'});

  /// agentsWaitingCount
  String agentsWaitingCount(int count) =>
      _fill(resolve(AppStringKey.agentsWaitingCount), {'count': '$count'});

  /// agentsIdleNoSessions
  String get agentsIdleNoSessions => resolve(AppStringKey.agentsIdleNoSessions);

  /// agentsStatusWorking
  String get agentsStatusWorking => resolve(AppStringKey.agentsStatusWorking);

  /// agentsStatusNeedsYou
  String get agentsStatusNeedsYou => resolve(AppStringKey.agentsStatusNeedsYou);

  /// agentsStatusIdle
  String get agentsStatusIdle => resolve(AppStringKey.agentsStatusIdle);

  /// agentsClose
  String get agentsClose => resolve(AppStringKey.agentsClose);

  /// agentsSectionSessionPresence
  String get agentsSectionSessionPresence =>
      resolve(AppStringKey.agentsSectionSessionPresence);

  /// agentsActiveSessionsLabel
  String get agentsActiveSessionsLabel =>
      resolve(AppStringKey.agentsActiveSessionsLabel);

  /// agentsActiveSessionsValue
  String agentsActiveSessionsValue(int working, int waiting) => _fill(
    resolve(AppStringKey.agentsActiveSessionsValue),
    {'working': '$working', 'waiting': '$waiting'},
  );

  /// agentsTotalSessionsLabel
  String get agentsTotalSessionsLabel =>
      resolve(AppStringKey.agentsTotalSessionsLabel);

  /// agentsSectionEffectiveRuntime
  String get agentsSectionEffectiveRuntime =>
      resolve(AppStringKey.agentsSectionEffectiveRuntime);

  /// agentsSectionToolsets
  String get agentsSectionToolsets =>
      resolve(AppStringKey.agentsSectionToolsets);

  /// agentsSectionSkills
  String get agentsSectionSkills => resolve(AppStringKey.agentsSectionSkills);

  /// agentsSectionActivity
  String get agentsSectionActivity =>
      resolve(AppStringKey.agentsSectionActivity);

  /// agentsModelPinLabel
  String get agentsModelPinLabel => resolve(AppStringKey.agentsModelPinLabel);

  /// agentsNotPinned
  String get agentsNotPinned => resolve(AppStringKey.agentsNotPinned);

  /// agentsEffectiveProviderLabel
  String get agentsEffectiveProviderLabel =>
      resolve(AppStringKey.agentsEffectiveProviderLabel);

  /// agentsReasoningEffortLabel
  String get agentsReasoningEffortLabel =>
      resolve(AppStringKey.agentsReasoningEffortLabel);

  /// agentsPermissionsLabel
  String get agentsPermissionsLabel =>
      resolve(AppStringKey.agentsPermissionsLabel);

  /// agentsNoToolsets
  String get agentsNoToolsets => resolve(AppStringKey.agentsNoToolsets);

  /// agentsNoSkills
  String get agentsNoSkills => resolve(AppStringKey.agentsNoSkills);

  /// agentsTelemetryUnavailable
  String get agentsTelemetryUnavailable =>
      resolve(AppStringKey.agentsTelemetryUnavailable);

  /// agentsNoActivity
  String get agentsNoActivity => resolve(AppStringKey.agentsNoActivity);

  /// agentsTotalTokensLabel
  String get agentsTotalTokensLabel =>
      resolve(AppStringKey.agentsTotalTokensLabel);

  /// agentsUsdEstimateLabel
  String get agentsUsdEstimateLabel =>
      resolve(AppStringKey.agentsUsdEstimateLabel);

  /// agentsActivityEventsLabel
  String get agentsActivityEventsLabel =>
      resolve(AppStringKey.agentsActivityEventsLabel);

  /// agentsActivityEventsValue
  String agentsActivityEventsValue(int events, int slots) => _fill(
    resolve(AppStringKey.agentsActivityEventsValue),
    {'events': '$events', 'slots': '$slots'},
  );

  /// agentsWorkspacesBreakdown
  String get agentsWorkspacesBreakdown =>
      resolve(AppStringKey.agentsWorkspacesBreakdown);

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
    AppStringKey.loopsStatusQueued => 'queued',
    AppStringKey.loopsStatusRunning => 'running',
    AppStringKey.loopsStatusDone => 'done',
    AppStringKey.loopsStatusFailed => 'failed',
    AppStringKey.loopsStatusBlocked => 'blocked',
    AppStringKey.loopsStatusExhausted => 'exhausted',
    AppStringKey.loopsStatusStalled => 'stalled',
    AppStringKey.loopsStatusCancelled => 'cancelled',
    AppStringKey.loopsStatusNoOp => 'no-op',
    AppStringKey.loopsStatusUnknown => 'unknown',
    AppStringKey.loopsInputCountOne => '{count} input',
    AppStringKey.loopsInputCountMany => '{count} inputs',
    AppStringKey.loopsContract => 'Contract',
    AppStringKey.loopsRunLoop => 'Run Loop',
    AppStringKey.loopsRunLoopSemantics => 'Run loop {name}',
    AppStringKey.loopsCatalogTitle => 'Loops Catalog',
    AppStringKey.loopsFilterAll => 'All',
    AppStringKey.loopsCategoryFilterSemantics => '{category} category filter',
    AppStringKey.loopsEmptyFilteredTitle => 'No loops in {category}',
    AppStringKey.loopsEmptyFilteredMessage =>
      'No loops match the "{category}" category filter.',
    AppStringKey.loopsEmptyTitle => 'No loops found',
    AppStringKey.loopsEmptyMessage =>
      'No workspace loops are registered in this workspace.',
    AppStringKey.loopsResetFilter => 'Reset Filter',
    AppStringKey.loopsRefresh => 'Refresh',
    AppStringKey.loopsErrorTitle => 'Failed to load loops',
    AppStringKey.loopsErrorMessage =>
      'Unable to retrieve workspace loops. Check daemon connection and try again.',
    AppStringKey.loopsRetry => 'Retry',
    AppStringKey.loopsClose => 'Close',
    AppStringKey.loopsDescriptionLabel => 'DESCRIPTION',
    AppStringKey.loopsContractLabel => 'CONTRACT',
    AppStringKey.loopsNoContract => 'No contract specified.',
    AppStringKey.loopsGoal => 'Goal',
    AppStringKey.loopsDefinitionOfDone => 'Definition of Done',
    AppStringKey.loopsIterationCap => 'Iteration Cap',
    AppStringKey.loopsOnExhausted => 'On Exhausted',
    AppStringKey.loopsInputSchemaLabel => 'INPUT SCHEMA',
    AppStringKey.loopsNoInputParameters => 'No input parameters required.',
    AppStringKey.loopsDefaultValue => 'default: {value}',
    AppStringKey.loopsRequiredField => '{field} is required',
    AppStringKey.loopsInvalidNumber => '{field} must be a valid number',
    AppStringKey.loopsFixInvalidJson =>
      'Fix invalid JSON in {field} before running',
    AppStringKey.loopsDiscardChangesTitle => 'Discard parameter changes?',
    AppStringKey.loopsDiscardChangesBody =>
      'You have unsaved changes in loop inputs. Are you sure you want to dismiss this sheet?',
    AppStringKey.loopsKeepEditing => 'Keep Editing',
    AppStringKey.loopsDiscard => 'Discard',
    AppStringKey.loopsDispatchedSnack => 'Loop execution dispatched: {runId}',
    AppStringKey.loopsDispatchFailed =>
      'Failed to dispatch loop execution. Check parameters and connection.',
    AppStringKey.loopsRunTitle => 'Run {name}',
    AppStringKey.loopsRunSubtitle =>
      'Configure workflow inputs and trigger daemon execution',
    AppStringKey.loopsResultExhaustedTitle => 'Loop Iteration Cap Reached',
    AppStringKey.loopsResultStalledTitle => 'Loop Run Stalled',
    AppStringKey.loopsResultFailedTitle => 'Loop Run Failed',
    AppStringKey.loopsResultBlockedTitle => 'Loop Run Blocked',
    AppStringKey.loopsResultCancelledTitle => 'Loop Run Cancelled',
    AppStringKey.loopsResultDispatchedTitle => 'Loop Execution Dispatched',
    AppStringKey.loopsResultExhaustedBody =>
      'The run reached its iteration cap before completing. Review the loop contract and inputs before running it again.',
    AppStringKey.loopsResultStalledBody =>
      'The daemon stopped the run because it stopped making progress.',
    AppStringKey.loopsResultDaemonStatus =>
      'The daemon reported "{status}" for this run.',
    AppStringKey.loopsResultAcceptedBody =>
      'The daemon has accepted the execution request.',
    AppStringKey.loopsRunId => 'Run ID',
    AppStringKey.loopsStatusLabel => 'Status',
    AppStringKey.loopsLoopName => 'Loop Name',
    AppStringKey.loopsDone => 'Done',
    AppStringKey.loopsParametersLabel => 'PARAMETERS',
    AppStringKey.loopsNoInputsForLoop =>
      'No input parameters required for this loop.',
    AppStringKey.loopsFieldRequiredMark => '* required',
    AppStringKey.loopsEnterField => 'Enter {field}',
    AppStringKey.loopsInvalidJsonField => '{field} must be valid JSON — {reason}',
    AppStringKey.loopsMissingClosingBracket =>
      'missing closing brace or bracket',
    AppStringKey.automationsTitle => 'Automations',
    AppStringKey.automationsScheduledTab => 'Scheduled',
    AppStringKey.automationsScheduledTabCount => 'Scheduled ({count})',
    AppStringKey.automationsScheduledTabSemantics =>
      'Scheduled automations tab',
    AppStringKey.automationsTriggersTab => 'Triggers',
    AppStringKey.automationsTriggersTabCount => 'Triggers ({count})',
    AppStringKey.automationsTriggersTabSemantics => 'Event triggers tab',
    AppStringKey.automationsJobsErrorTitle => 'Failed to load automations',
    AppStringKey.automationsJobsErrorMessage =>
      'Unable to connect to the CompozyOS daemon to fetch scheduled automations.',
    AppStringKey.automationsEmptyTitle => 'No automations configured',
    AppStringKey.automationsEmptyMessage =>
      'Automations run agents or loops on a recurring schedule. You can create them using the Compozy CLI (\'compozy automation jobs create\') or via the desktop app.',
    AppStringKey.automationsTriggersErrorTitle => 'Failed to load triggers',
    AppStringKey.automationsTriggersErrorMessage =>
      'Unable to connect to the CompozyOS daemon to fetch event triggers.',
    AppStringKey.automationsTriggersEmptyTitle => 'No event triggers',
    AppStringKey.automationsTriggersEmptyMessage =>
      'Event triggers execute automations when webhooks or workspace events occur. You can register them via the CLI (\'compozy automation triggers create\') or desktop app.',
    AppStringKey.automationsRefresh => 'Refresh',
    AppStringKey.automationsRetry => 'Retry',
    AppStringKey.automationsRunTriggered =>
      'Automation run triggered successfully',
    AppStringKey.automationsTriggerFailed => 'Failed to trigger run: {message}',
    AppStringKey.automationsUnableTriggerRun => 'Unable to trigger run.',
    AppStringKey.automationsCancelRunTitle => 'Cancel Run',
    AppStringKey.automationsCancelRunBody =>
      'Are you sure you want to cancel this automation run? This will stop execution.',
    AppStringKey.automationsKeepRunning => 'Keep Running',
    AppStringKey.automationsCancelRunButton => 'Cancel Run',
    AppStringKey.automationsRunCancelled => 'Run cancelled',
    AppStringKey.automationsCancelFailed => 'Failed to cancel run: {message}',
    AppStringKey.automationsUnableCancelRun => 'Unable to cancel run.',
    AppStringKey.automationsClose => 'Close',
    AppStringKey.automationsRunNow => 'Run now',
    AppStringKey.automationsPromptLabel => 'PROMPT',
    AppStringKey.automationsShowLess => 'Show less',
    AppStringKey.automationsShowFullPrompt => 'Show full prompt',
    AppStringKey.automationsConfigurationLabel => 'CONFIGURATION',
    AppStringKey.automationsScheduleLabel => 'Schedule',
    AppStringKey.automationsManualTriggerOnly => 'Manual trigger only',
    AppStringKey.automationsScheduleWithExpr => '{schedule} ({expr})',
    AppStringKey.automationsRetryPolicyLabel => 'Retry Policy',
    AppStringKey.automationsFireLimitLabel => 'Fire Limit',
    AppStringKey.automationsScopeLabel => 'Scope',
    AppStringKey.automationsRunHistoryLabel => 'RUN HISTORY',
    AppStringKey.automationsRefreshHistoryTooltip => 'Refresh history',
    AppStringKey.automationsHistoryErrorTitle => 'Failed to load history',
    AppStringKey.automationsNoRunHistory =>
      'No run history recorded for this automation.',
    AppStringKey.automationsDuration => 'Duration: {duration}',
    AppStringKey.automationsSkipped => 'Skipped: {reason}',
    AppStringKey.automationsCancelButton => 'Cancel',
    AppStringKey.automationsCardSemantics =>
      'Automation {name}, scheduled {schedule}, target {target}',
    AppStringKey.automationsLastRun => 'Last: {status}',
    AppStringKey.automationsNoRunsYet => 'No runs yet',
    AppStringKey.automationsTriggerSemantics =>
      'Trigger {name}, event {event}, target {target}',
    AppStringKey.automationsEventLine => 'Event: {event}',
    AppStringKey.automationsWebhookTrigger => 'Webhook Trigger',
    AppStringKey.automationsCopyWebhookSlug => 'Copy webhook slug',
    AppStringKey.automationsSlugCopied => 'Webhook slug copied to clipboard',
    AppStringKey.automationsNoFiresYet => 'No fires yet',
    AppStringKey.automationsStatusRunning => 'Running',
    AppStringKey.automationsStatusCompleted => 'Completed',
    AppStringKey.automationsStatusFailed => 'Failed',
    AppStringKey.automationsStatusCanceled => 'Canceled',
    AppStringKey.automationsStatusScheduled => 'Scheduled',
    AppStringKey.automationsStatusDelegated => 'Delegated',
    AppStringKey.automationsStatusActive => 'Active',
    AppStringKey.automationsStatusPaused => 'Paused',
    AppStringKey.automationsSchedulerPausedTitle => 'Scheduler is paused',
    AppStringKey.automationsSchedulerPausedBody =>
      'Scheduled automations will not trigger until the daemon scheduler is resumed.',
    AppStringKey.automationsSchedulerActive => 'Scheduler Active',
    AppStringKey.automationsQueuedCount => 'Queued: {count}',
    AppStringKey.automationsNeedsAttentionCount => 'Needs attention: {count}',
    AppStringKey.automationsZeroQueued => '0 queued',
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
    AppStringKey.themeSwitchToDark => 'Switch to Dark Mode',
    AppStringKey.themeSwitchToLight => 'Switch to Light Mode',
    AppStringKey.settingsAboutSubtitle =>
      'Version, license and repository of this client.',
    AppStringKey.settingsAboutVersion => 'Version',
    AppStringKey.settingsAboutLicense => 'License',
    AppStringKey.settingsAboutLicenseNote => 'Released under the MIT license.',
    AppStringKey.settingsAboutRepository => 'Repository',
    AppStringKey.settingsAboutCopyLink => 'Copy repository link',
    AppStringKey.settingsAboutLinkCopied => 'Repository link copied',
    AppStringKey.settingsAboutDaemonVersion => 'Daemon version',
    AppStringKey.sessionsLoadErrorTitle => 'Failed to load sessions',
    AppStringKey.sessionsLoadErrorBody =>
      'We couldn\'t reach the daemon. Check the connection and try again.',
    AppStringKey.sessionsSearchHint =>
      'Search sessions by name, agent, or id...',
    AppStringKey.sessionsSearchClearSemantics => 'Clear search query',
    AppStringKey.sessionsClearSearch => 'Clear search',
    AppStringKey.sessionsFilterAll => 'All',
    AppStringKey.sessionsFilterNeedsYou => 'Needs you',
    AppStringKey.sessionsFilterActive => 'Active',
    AppStringKey.sessionsFilterStarting => 'Starting',
    AppStringKey.sessionsFilterStopping => 'Stopping',
    AppStringKey.sessionsFilterStopped => 'Stopped',
    AppStringKey.sessionsNoMatchTitle => 'No matching sessions',
    AppStringKey.sessionsNoMatchBody =>
      'No sessions match "{query}". Try a different search term.',
    AppStringKey.sessionsNoSessionsTitle => 'No sessions found',
    AppStringKey.sessionsNoSessionsForState =>
      'No sessions found with state "{state}".',
    AppStringKey.sessionsClearFilter => 'Clear filter',
    AppStringKey.sessionsEmptyBody =>
      'No active or recorded sessions in this workspace.',
    AppStringKey.sessionsRefresh => 'Refresh',
    AppStringKey.sessionsJustNow => 'just now',
    AppStringKey.sessionsMinutesAgo => '{minutes}m ago',
    AppStringKey.sessionsHoursAgo => '{hours}h ago',
    AppStringKey.sessionsDaysAgo => '{days}d ago',
    AppStringKey.sessionsBusySendError =>
      'Session is busy. Please wait before sending another prompt.',
    AppStringKey.sessionsSendPromptFailure => 'Failed to send prompt: {error}',
    AppStringKey.sessionsApprovalRequested =>
      'Permission approval requested to execute {tool}.',
    AppStringKey.sessionsToolApproved => 'Tool execution approved.',
    AppStringKey.sessionsToolRejected => 'Tool execution rejected.',
    AppStringKey.sessionsStoppedBanner =>
      'Session is stopped. Prompting is disabled.',
    AppStringKey.sessionsBusyBanner =>
      'Session is currently busy running a turn.',
    AppStringKey.sessionsBackToSessions => 'Back to sessions',
    AppStringKey.sessionsSubagentsHierarchy => 'Subagents Hierarchy',
    AppStringKey.sessionsScrollToLatestSemantics => 'Scroll to latest messages',
    AppStringKey.sessionsThinking => 'Thinking…',
    AppStringKey.sessionsNoMessagesTitle => 'No messages yet',
    AppStringKey.sessionsNoMessagesBody =>
      'Start the conversation by sending a prompt below.',
    AppStringKey.sessionsInspectWorkspace => 'Inspect workspace',
    AppStringKey.sessionsInspectWorkspacePrompt =>
      'Inspect workspace status and report',
    AppStringKey.sessionsTranscriptErrorTitle => 'Failed to load transcript',
    AppStringKey.sessionsTranscriptErrorBody =>
      'We couldn\'t reach the daemon to load conversation history.',
    AppStringKey.sessionsPromptHintStopped => 'Session is stopped',
    AppStringKey.sessionsPromptHintBusy => 'Session is busy...',
    AppStringKey.sessionsPromptHintIdle => 'Send a prompt to agent...',
    AppStringKey.sessionsSendPromptSemantics => 'Send prompt',
    AppStringKey.sessionsNeedsYou => 'Needs you',
    AppStringKey.sessionsToolLabel => 'tool: {tool}',
    AppStringKey.sessionsReject => 'Reject',
    AppStringKey.sessionsApprove => 'Approve',
    AppStringKey.sessionsApproved => 'Approved',
    AppStringKey.sessionsRejected => 'Rejected',
    AppStringKey.sessionsQueued => 'Queued',
    AppStringKey.sessionsRunning => 'Running...',
    AppStringKey.sessionsCopyMessageSemantics => 'Copy message',
    AppStringKey.sessionsMessageCopied => 'Message copied to clipboard',
    AppStringKey.sessionsCopy => 'Copy',
    AppStringKey.sessionsCopyCode => 'Copy code',
    AppStringKey.sessionsCodeCopied => 'Code copied to clipboard',
    AppStringKey.sessionsToolsExecuted => '{count} tools executed',
    AppStringKey.sessionsToolPillExpanded => '{summary}, expanded',
    AppStringKey.sessionsToolPillCollapsed => '{summary}, collapsed',
    AppStringKey.sessionsApprovalFallbackDescription =>
      'The agent is requesting permission or a decision before proceeding.',
    AppStringKey.sessionsSubagentsActiveCount => '{count} active',
    AppStringKey.sessionsSubagentsLaneCount => '{count} lanes',
    AppStringKey.sessionsToolStatusSemantics => 'tool: {tool}, status {status}',
    AppStringKey.sessionsToolStatusExpandedSemantics =>
      'tool: {tool}, status {status}, expanded',
    AppStringKey.sessionsToolStatusCollapsedSemantics =>
      'tool: {tool}, status {status}, collapsed',
    AppStringKey.sessionsCloseDrawer => 'Close Drawer',
    AppStringKey.sessionsRootSession => 'Root Session',
    AppStringKey.sessionsSpawnedChildLanes => 'SPAWNED CHILD LANES',
    AppStringKey.sessionsNoSubagentsTitle => 'No Subagents Spawned',
    AppStringKey.sessionsNoSubagentsBody =>
      'This session has not delegated work to child lanes.',
    AppStringKey.sessionsLaneDepth => 'L{depth}',
    AppStringKey.sessionsToolInput => 'Input:',
    AppStringKey.sessionsToolOutput => 'Output:',
    AppStringKey.sessionsApprovalFailure =>
      'Couldn\'t submit the approval: {error}',
    AppStringKey.clarificationPanelTitle => 'Questions for you',
    AppStringKey.clarificationPanelCount => '{count} waiting',
    AppStringKey.clarificationQuestionTitle => 'Question',
    AppStringKey.clarificationFromAgent => '{agent} is asking',
    AppStringKey.clarificationDeadline => 'By {when}',
    AppStringKey.clarificationNoDeadline => 'No deadline',
    AppStringKey.clarificationExpiredLabel => 'Expired',
    AppStringKey.clarificationExpiredBody =>
      'The deadline passed. This question can no longer be answered.',
    AppStringKey.clarificationAnswerHint => 'Type your answer...',
    AppStringKey.clarificationOtherAnswer => 'Other answer',
    AppStringKey.clarificationOtherAnswerHide => 'Hide answer field',
    AppStringKey.clarificationSubmit => 'Send answer',
    AppStringKey.clarificationSubmitting => 'Sending...',
    AppStringKey.clarificationSubmitSemantics => 'Send answer to {agent}',
    AppStringKey.clarificationAnswerFailed =>
      'Couldn\'t send your answer: {error}',
    AppStringKey.clarificationAnswerSent => 'Answer sent to {agent}.',
    AppStringKey.clarificationLoadFailed =>
      'Couldn\'t load agent questions. They may still be waiting.',
    AppStringKey.clarificationRetry => 'Retry',
    AppStringKey.agentsTitle => 'Agents',
    AppStringKey.agentsWorkingCount => '{count} working',
    AppStringKey.agentsNeedsAttentionCount => '{count} needs attention',
    AppStringKey.agentsSearchHint =>
      'Search agents by name, label, or category...',
    AppStringKey.agentsSearchClearSemantics => 'Clear search query',
    AppStringKey.agentsClearSearch => 'Clear search',
    AppStringKey.agentsFilterAll => 'All',
    AppStringKey.agentsFilterWorking => 'Working',
    AppStringKey.agentsFilterNeedsYou => 'Needs you',
    AppStringKey.agentsFilterIdle => 'Idle',
    AppStringKey.agentsFilterSemantics => '{label} filter',
    AppStringKey.agentsNoMatchTitle => 'No matching agents',
    AppStringKey.agentsNoMatchBody =>
      'No agents match your active filter or search criteria.',
    AppStringKey.agentsClearFilters => 'Clear filters',
    AppStringKey.agentsNoAgentsTitle => 'No agents found',
    AppStringKey.agentsNoAgentsBody =>
      'No agent definitions were returned by the CompozyOS daemon.',
    AppStringKey.agentsRetry => 'Retry',
    AppStringKey.agentsLoadErrorTitle => 'Failed to load agents',
    AppStringKey.agentsLoadErrorBody =>
      'Unable to retrieve agents from CompozyOS daemon. Check connection.',
    AppStringKey.agentsCardSemantics => '{label} agent, status {status}',
    AppStringKey.agentsRunningCount => '{count} running',
    AppStringKey.agentsWaitingCount => '{count} waiting',
    AppStringKey.agentsIdleNoSessions => 'Idle · No active sessions',
    AppStringKey.agentsStatusWorking => 'Working',
    AppStringKey.agentsStatusNeedsYou => 'Needs you',
    AppStringKey.agentsStatusIdle => 'Idle',
    AppStringKey.agentsClose => 'Close',
    AppStringKey.agentsSectionSessionPresence => 'SESSION PRESENCE',
    AppStringKey.agentsActiveSessionsLabel => 'Active Sessions:',
    AppStringKey.agentsActiveSessionsValue =>
      '{working} working · {waiting} waiting',
    AppStringKey.agentsTotalSessionsLabel => 'Total Workspace Sessions:',
    AppStringKey.agentsSectionEffectiveRuntime => 'EFFECTIVE RUNTIME',
    AppStringKey.agentsSectionToolsets => 'TOOLSETS',
    AppStringKey.agentsSectionSkills => 'SKILLS',
    AppStringKey.agentsSectionActivity => 'ACTIVITY & TELEMETRY',
    AppStringKey.agentsModelPinLabel => 'Model Pin:',
    AppStringKey.agentsNotPinned => 'Not pinned (runtime default)',
    AppStringKey.agentsEffectiveProviderLabel => 'Effective Provider / Model:',
    AppStringKey.agentsReasoningEffortLabel => 'Reasoning Effort:',
    AppStringKey.agentsPermissionsLabel => 'Permissions:',
    AppStringKey.agentsNoToolsets => 'No toolsets declared for this agent.',
    AppStringKey.agentsNoSkills => 'No skills configured.',
    AppStringKey.agentsTelemetryUnavailable =>
      'Telemetry unavailable from daemon.',
    AppStringKey.agentsNoActivity =>
      'No activity recorded for this agent in current workspaces.',
    AppStringKey.agentsTotalTokensLabel => 'Total Tokens:',
    AppStringKey.agentsUsdEstimateLabel => 'USD Estimate:',
    AppStringKey.agentsActivityEventsLabel => 'Activity Events:',
    AppStringKey.agentsActivityEventsValue => '{events} events ({slots} slots)',
    AppStringKey.agentsWorkspacesBreakdown => 'Workspaces breakdown:',
  };
}

/// Brazilian Portuguese strings.
class AppStringsPtBr extends AppStrings {
  const AppStringsPtBr();

  /// Portuguese agrees with the number; English keeps `{count} inputs`.
  @override
  String loopsInputCount(int count) => count == 1
      ? AppStrings._fill(
          resolve(AppStringKey.loopsInputCountOne),
          {'count': '$count'},
        )
      : AppStrings._fill(
          resolve(AppStringKey.loopsInputCountMany),
          {'count': '$count'},
        );

  @override
  String resolve(AppStringKey key) => switch (key) {
    AppStringKey.loopsStatusQueued => 'na fila',
    AppStringKey.loopsStatusRunning => 'executando',
    AppStringKey.loopsStatusDone => 'concluído',
    AppStringKey.loopsStatusFailed => 'falhou',
    AppStringKey.loopsStatusBlocked => 'bloqueado',
    AppStringKey.loopsStatusExhausted => 'esgotado',
    AppStringKey.loopsStatusStalled => 'parado',
    AppStringKey.loopsStatusCancelled => 'cancelado',
    AppStringKey.loopsStatusNoOp => 'sem ação',
    AppStringKey.loopsStatusUnknown => 'desconhecido',
    AppStringKey.loopsInputCountOne => '{count} entrada',
    AppStringKey.loopsInputCountMany => '{count} entradas',
    AppStringKey.loopsContract => 'Contrato',
    AppStringKey.loopsRunLoop => 'Executar Loop',
    AppStringKey.loopsRunLoopSemantics => 'Executar o Loop {name}',
    AppStringKey.loopsCatalogTitle => 'Catálogo de Loops',
    AppStringKey.loopsFilterAll => 'Todos',
    AppStringKey.loopsCategoryFilterSemantics => 'Filtro de categoria {category}',
    AppStringKey.loopsEmptyFilteredTitle => 'Nenhum Loop em {category}',
    AppStringKey.loopsEmptyFilteredMessage =>
      'Nenhum Loop corresponde ao filtro de categoria "{category}".',
    AppStringKey.loopsEmptyTitle => 'Nenhum Loop encontrado',
    AppStringKey.loopsEmptyMessage =>
      'Nenhum Loop do workspace está registrado neste workspace.',
    AppStringKey.loopsResetFilter => 'Limpar filtro',
    AppStringKey.loopsRefresh => 'Atualizar',
    AppStringKey.loopsErrorTitle => 'Falha ao carregar Loops',
    AppStringKey.loopsErrorMessage =>
      'Não foi possível obter os Loops do workspace. Verifique a conexão com o daemon e tente novamente.',
    AppStringKey.loopsRetry => 'Tentar novamente',
    AppStringKey.loopsClose => 'Fechar',
    AppStringKey.loopsDescriptionLabel => 'DESCRIÇÃO',
    AppStringKey.loopsContractLabel => 'CONTRATO',
    AppStringKey.loopsNoContract => 'Nenhum contrato especificado.',
    AppStringKey.loopsGoal => 'Objetivo',
    AppStringKey.loopsDefinitionOfDone => 'Definição de pronto',
    AppStringKey.loopsIterationCap => 'Limite de iterações',
    AppStringKey.loopsOnExhausted => 'Ao esgotar',
    AppStringKey.loopsInputSchemaLabel => 'ESQUEMA DE ENTRADAS',
    AppStringKey.loopsNoInputParameters =>
      'Nenhum parâmetro de entrada obrigatório.',
    AppStringKey.loopsDefaultValue => 'padrão: {value}',
    AppStringKey.loopsRequiredField => '{field} é obrigatório',
    AppStringKey.loopsInvalidNumber => '{field} deve ser um número válido',
    AppStringKey.loopsFixInvalidJson =>
      'Corrija o JSON inválido em {field} antes de executar',
    AppStringKey.loopsDiscardChangesTitle =>
      'Descartar alterações nos parâmetros?',
    AppStringKey.loopsDiscardChangesBody =>
      'Você tem alterações não salvas nas entradas do Loop. Tem certeza de que deseja fechar esta janela?',
    AppStringKey.loopsKeepEditing => 'Continuar editando',
    AppStringKey.loopsDiscard => 'Descartar',
    AppStringKey.loopsDispatchedSnack => 'Execução do Loop enviada: {runId}',
    AppStringKey.loopsDispatchFailed =>
      'Falha ao enviar a execução do Loop. Verifique os parâmetros e a conexão.',
    AppStringKey.loopsRunTitle => 'Executar {name}',
    AppStringKey.loopsRunSubtitle =>
      'Configure as entradas do fluxo e dispare a execução no daemon',
    AppStringKey.loopsResultExhaustedTitle =>
      'Limite de iterações do Loop atingido',
    AppStringKey.loopsResultStalledTitle => 'Execução do Loop parada',
    AppStringKey.loopsResultFailedTitle => 'Falha na execução do Loop',
    AppStringKey.loopsResultBlockedTitle => 'Execução do Loop bloqueada',
    AppStringKey.loopsResultCancelledTitle => 'Execução do Loop cancelada',
    AppStringKey.loopsResultDispatchedTitle => 'Execução do Loop enviada',
    AppStringKey.loopsResultExhaustedBody =>
      'A execução atingiu o limite de iterações antes de concluir. Revise o contrato e as entradas do Loop antes de executar de novo.',
    AppStringKey.loopsResultStalledBody =>
      'O daemon interrompeu a execução porque ela parou de avançar.',
    AppStringKey.loopsResultDaemonStatus =>
      'O daemon reportou "{status}" para esta execução.',
    AppStringKey.loopsResultAcceptedBody =>
      'O daemon aceitou a solicitação de execução.',
    AppStringKey.loopsRunId => 'ID da execução',
    AppStringKey.loopsStatusLabel => 'Status',
    AppStringKey.loopsLoopName => 'Nome do Loop',
    AppStringKey.loopsDone => 'Concluir',
    AppStringKey.loopsParametersLabel => 'PARÂMETROS',
    AppStringKey.loopsNoInputsForLoop =>
      'Este Loop não exige parâmetros de entrada.',
    AppStringKey.loopsFieldRequiredMark => '* obrigatório',
    AppStringKey.loopsEnterField => 'Informe {field}',
    AppStringKey.loopsInvalidJsonField =>
      '{field} deve ser um JSON válido — {reason}',
    AppStringKey.loopsMissingClosingBracket =>
      'falta fechar a chave ou o colchete',
    AppStringKey.automationsTitle => 'Automações',
    AppStringKey.automationsScheduledTab => 'Agendadas',
    AppStringKey.automationsScheduledTabCount => 'Agendadas ({count})',
    AppStringKey.automationsScheduledTabSemantics =>
      'Aba de automações agendadas',
    AppStringKey.automationsTriggersTab => 'Gatilhos',
    AppStringKey.automationsTriggersTabCount => 'Gatilhos ({count})',
    AppStringKey.automationsTriggersTabSemantics =>
      'Aba de gatilhos de eventos',
    AppStringKey.automationsJobsErrorTitle => 'Falha ao carregar automações',
    AppStringKey.automationsJobsErrorMessage =>
      'Não foi possível conectar ao daemon do CompozyOS para buscar as automações agendadas.',
    AppStringKey.automationsEmptyTitle => 'Nenhuma automação configurada',
    AppStringKey.automationsEmptyMessage =>
      'As automações executam agentes ou Loops em um agendamento recorrente. Você pode criá-las pela CLI do Compozy (\'compozy automation jobs create\') ou pelo app desktop.',
    AppStringKey.automationsTriggersErrorTitle => 'Falha ao carregar gatilhos',
    AppStringKey.automationsTriggersErrorMessage =>
      'Não foi possível conectar ao daemon do CompozyOS para buscar os gatilhos de eventos.',
    AppStringKey.automationsTriggersEmptyTitle => 'Nenhum gatilho de evento',
    AppStringKey.automationsTriggersEmptyMessage =>
      'Os gatilhos de evento executam automações quando webhooks ou eventos do workspace ocorrem. Você pode registrá-los pela CLI (\'compozy automation triggers create\') ou pelo app desktop.',
    AppStringKey.automationsRefresh => 'Atualizar',
    AppStringKey.automationsRetry => 'Tentar novamente',
    AppStringKey.automationsRunTriggered =>
      'Execução da automação disparada com sucesso',
    AppStringKey.automationsTriggerFailed =>
      'Falha ao disparar a execução: {message}',
    AppStringKey.automationsUnableTriggerRun =>
      'Não foi possível disparar a execução.',
    AppStringKey.automationsCancelRunTitle => 'Cancelar execução',
    AppStringKey.automationsCancelRunBody =>
      'Tem certeza de que deseja cancelar esta execução da automação? Isso interrompe a execução.',
    AppStringKey.automationsKeepRunning => 'Continuar executando',
    AppStringKey.automationsCancelRunButton => 'Cancelar execução',
    AppStringKey.automationsRunCancelled => 'Execução cancelada',
    AppStringKey.automationsCancelFailed =>
      'Falha ao cancelar a execução: {message}',
    AppStringKey.automationsUnableCancelRun =>
      'Não foi possível cancelar a execução.',
    AppStringKey.automationsClose => 'Fechar',
    AppStringKey.automationsRunNow => 'Executar agora',
    AppStringKey.automationsPromptLabel => 'PROMPT',
    AppStringKey.automationsShowLess => 'Mostrar menos',
    AppStringKey.automationsShowFullPrompt => 'Mostrar prompt completo',
    AppStringKey.automationsConfigurationLabel => 'CONFIGURAÇÃO',
    AppStringKey.automationsScheduleLabel => 'Agendamento',
    AppStringKey.automationsManualTriggerOnly => 'Somente disparo manual',
    AppStringKey.automationsScheduleWithExpr => '{schedule} ({expr})',
    AppStringKey.automationsRetryPolicyLabel => 'Política de novas tentativas',
    AppStringKey.automationsFireLimitLabel => 'Limite de disparos',
    AppStringKey.automationsScopeLabel => 'Escopo',
    AppStringKey.automationsRunHistoryLabel => 'HISTÓRICO DE EXECUÇÕES',
    AppStringKey.automationsRefreshHistoryTooltip => 'Atualizar histórico',
    AppStringKey.automationsHistoryErrorTitle =>
      'Falha ao carregar o histórico',
    AppStringKey.automationsNoRunHistory =>
      'Nenhum histórico de execuções registrado para esta automação.',
    AppStringKey.automationsDuration => 'Duração: {duration}',
    AppStringKey.automationsSkipped => 'Ignorada: {reason}',
    AppStringKey.automationsCancelButton => 'Cancelar',
    AppStringKey.automationsCardSemantics =>
      'Automação {name}, agendada para {schedule}, alvo {target}',
    AppStringKey.automationsLastRun => 'Última: {status}',
    AppStringKey.automationsNoRunsYet => 'Nenhuma execução ainda',
    AppStringKey.automationsTriggerSemantics =>
      'Gatilho {name}, evento {event}, alvo {target}',
    AppStringKey.automationsEventLine => 'Evento: {event}',
    AppStringKey.automationsWebhookTrigger => 'Gatilho de webhook',
    AppStringKey.automationsCopyWebhookSlug => 'Copiar slug do webhook',
    AppStringKey.automationsSlugCopied =>
      'Slug do webhook copiado para a área de transferência',
    AppStringKey.automationsNoFiresYet => 'Nenhum disparo ainda',
    AppStringKey.automationsStatusRunning => 'Em execução',
    AppStringKey.automationsStatusCompleted => 'Concluída',
    AppStringKey.automationsStatusFailed => 'Falhou',
    AppStringKey.automationsStatusCanceled => 'Cancelada',
    AppStringKey.automationsStatusScheduled => 'Agendada',
    AppStringKey.automationsStatusDelegated => 'Delegada',
    AppStringKey.automationsStatusActive => 'Ativa',
    AppStringKey.automationsStatusPaused => 'Pausada',
    AppStringKey.automationsSchedulerPausedTitle => 'O agendador está pausado',
    AppStringKey.automationsSchedulerPausedBody =>
      'As automações agendadas não serão disparadas até que o agendador do daemon seja retomado.',
    AppStringKey.automationsSchedulerActive => 'Agendador ativo',
    AppStringKey.automationsQueuedCount => 'Na fila: {count}',
    AppStringKey.automationsNeedsAttentionCount => 'Precisa de atenção: {count}',
    AppStringKey.automationsZeroQueued => '0 na fila',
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
    AppStringKey.themeSwitchToDark => 'Mudar para o modo escuro',
    AppStringKey.themeSwitchToLight => 'Mudar para o modo claro',
    AppStringKey.settingsAboutSubtitle =>
      'Versão, licença e repositório deste cliente.',
    AppStringKey.settingsAboutVersion => 'Versão',
    AppStringKey.settingsAboutLicense => 'Licença',
    AppStringKey.settingsAboutLicenseNote => 'Distribuído sob a licença MIT.',
    AppStringKey.settingsAboutRepository => 'Repositório',
    AppStringKey.settingsAboutCopyLink => 'Copiar link do repositório',
    AppStringKey.settingsAboutLinkCopied => 'Link do repositório copiado',
    AppStringKey.settingsAboutDaemonVersion => 'Versão do daemon',
    AppStringKey.sessionsLoadErrorTitle => 'Falha ao carregar sessões',
    AppStringKey.sessionsLoadErrorBody => 'Não foi possível falar com o daemon. Verifique a conexão e tente de novo.',
    AppStringKey.sessionsSearchHint =>
      'Buscar sessões por nome, agente ou id...',
    AppStringKey.sessionsSearchClearSemantics => 'Limpar busca',
    AppStringKey.sessionsClearSearch => 'Limpar busca',
    AppStringKey.sessionsFilterAll => 'Todas',
    AppStringKey.sessionsFilterNeedsYou => 'Precisa de você',
    AppStringKey.sessionsFilterActive => 'Ativas',
    AppStringKey.sessionsFilterStarting => 'Iniciando',
    AppStringKey.sessionsFilterStopping => 'Parando',
    AppStringKey.sessionsFilterStopped => 'Paradas',
    AppStringKey.sessionsNoMatchTitle => 'Nenhuma sessão encontrada',
    AppStringKey.sessionsNoMatchBody =>
      'Nenhuma sessão corresponde a "{query}". Tente outro termo.',
    AppStringKey.sessionsNoSessionsTitle => 'Nenhuma sessão encontrada',
    AppStringKey.sessionsNoSessionsForState =>
      'Nenhuma sessão com o estado "{state}".',
    AppStringKey.sessionsClearFilter => 'Limpar filtro',
    AppStringKey.sessionsEmptyBody =>
      'Nenhuma sessão ativa ou registrada neste workspace.',
    AppStringKey.sessionsRefresh => 'Atualizar',
    AppStringKey.sessionsJustNow => 'agora mesmo',
    AppStringKey.sessionsMinutesAgo => 'há {minutes} min',
    AppStringKey.sessionsHoursAgo => 'há {hours} h',
    AppStringKey.sessionsDaysAgo => 'há {days} d',
    AppStringKey.sessionsBusySendError =>
      'A sessão está ocupada. Aguarde antes de enviar outro prompt.',
    AppStringKey.sessionsSendPromptFailure =>
      'Falha ao enviar o prompt: {error}',
    AppStringKey.sessionsApprovalRequested =>
      'Aprovação de permissão solicitada para executar {tool}.',
    AppStringKey.sessionsToolApproved => 'Execução da ferramenta aprovada.',
    AppStringKey.sessionsToolRejected => 'Execução da ferramenta rejeitada.',
    AppStringKey.sessionsStoppedBanner =>
      'A sessão está parada. O envio de prompts está desativado.',
    AppStringKey.sessionsBusyBanner =>
      'A sessão está ocupada executando um turno.',
    AppStringKey.sessionsBackToSessions => 'Voltar para sessões',
    AppStringKey.sessionsSubagentsHierarchy => 'Hierarquia de subagentes',
    AppStringKey.sessionsScrollToLatestSemantics =>
      'Ir para as mensagens mais recentes',
    AppStringKey.sessionsThinking => 'Pensando…',
    AppStringKey.sessionsNoMessagesTitle => 'Nenhuma mensagem ainda',
    AppStringKey.sessionsNoMessagesBody =>
      'Comece a conversa enviando um prompt abaixo.',
    AppStringKey.sessionsInspectWorkspace => 'Inspecionar workspace',
    AppStringKey.sessionsInspectWorkspacePrompt =>
      'Inspecione o status do workspace e relate',
    AppStringKey.sessionsTranscriptErrorTitle => 'Falha ao carregar a conversa',
    AppStringKey.sessionsTranscriptErrorBody => 'Não foi possível falar com o daemon para carregar o histórico da conversa.',
    AppStringKey.sessionsPromptHintStopped => 'A sessão está parada',
    AppStringKey.sessionsPromptHintBusy => 'A sessão está ocupada...',
    AppStringKey.sessionsPromptHintIdle => 'Envie um prompt ao agente...',
    AppStringKey.sessionsSendPromptSemantics => 'Enviar prompt',
    AppStringKey.sessionsNeedsYou => 'Precisa de você',
    AppStringKey.sessionsToolLabel => 'ferramenta: {tool}',
    AppStringKey.sessionsReject => 'Rejeitar',
    AppStringKey.sessionsApprove => 'Aprovar',
    AppStringKey.sessionsApproved => 'Aprovado',
    AppStringKey.sessionsRejected => 'Rejeitado',
    AppStringKey.sessionsQueued => 'Na fila',
    AppStringKey.sessionsRunning => 'Executando...',
    AppStringKey.sessionsCopyMessageSemantics => 'Copiar mensagem',
    AppStringKey.sessionsMessageCopied =>
      'Mensagem copiada para a área de transferência',
    AppStringKey.sessionsCopy => 'Copiar',
    AppStringKey.sessionsCopyCode => 'Copiar código',
    AppStringKey.sessionsCodeCopied =>
      'Código copiado para a área de transferência',
    AppStringKey.sessionsToolsExecuted => '{count} ferramentas executadas',
    AppStringKey.sessionsToolPillExpanded => '{summary}, expandido',
    AppStringKey.sessionsToolPillCollapsed => '{summary}, recolhido',
    AppStringKey.sessionsApprovalFallbackDescription =>
      'O agente está pedindo permissão ou uma decisão antes de continuar.',
    AppStringKey.sessionsSubagentsActiveCount => '{count} ativos',
    AppStringKey.sessionsSubagentsLaneCount => '{count} lanes',
    AppStringKey.sessionsToolStatusSemantics =>
      'ferramenta: {tool}, status {status}',
    AppStringKey.sessionsToolStatusExpandedSemantics =>
      'ferramenta: {tool}, status {status}, expandido',
    AppStringKey.sessionsToolStatusCollapsedSemantics =>
      'ferramenta: {tool}, status {status}, recolhido',
    AppStringKey.sessionsCloseDrawer => 'Fechar painel',
    AppStringKey.sessionsRootSession => 'Sessão raiz',
    AppStringKey.sessionsSpawnedChildLanes => 'LANES FILHAS CRIADAS',
    AppStringKey.sessionsNoSubagentsTitle => 'Nenhum subagente criado',
    AppStringKey.sessionsNoSubagentsBody =>
      'Esta sessão não delegou trabalho a lanes filhas.',
    AppStringKey.sessionsLaneDepth => 'N{depth}',
    AppStringKey.sessionsToolInput => 'Entrada:',
    AppStringKey.sessionsToolOutput => 'Saída:',
    AppStringKey.sessionsApprovalFailure =>
      'Não foi possível enviar a aprovação: {error}',
    AppStringKey.clarificationPanelTitle => 'Perguntas para você',
    AppStringKey.clarificationPanelCount => '{count} aguardando',
    AppStringKey.clarificationQuestionTitle => 'Pergunta',
    AppStringKey.clarificationFromAgent => '{agent} perguntou',
    AppStringKey.clarificationDeadline => 'Até {when}',
    AppStringKey.clarificationNoDeadline => 'Sem prazo',
    AppStringKey.clarificationExpiredLabel => 'Expirada',
    AppStringKey.clarificationExpiredBody =>
      'O prazo passou. Esta pergunta não pode mais ser respondida.',
    AppStringKey.clarificationAnswerHint => 'Digite sua resposta...',
    AppStringKey.clarificationOtherAnswer => 'Outra resposta',
    AppStringKey.clarificationOtherAnswerHide => 'Ocultar campo de resposta',
    AppStringKey.clarificationSubmit => 'Enviar resposta',
    AppStringKey.clarificationSubmitting => 'Enviando...',
    AppStringKey.clarificationSubmitSemantics =>
      'Enviar resposta para {agent}',
    AppStringKey.clarificationAnswerFailed =>
      'Não foi possível enviar sua resposta: {error}',
    AppStringKey.clarificationAnswerSent => 'Resposta enviada para {agent}.',
    AppStringKey.clarificationLoadFailed =>
      'Não foi possível carregar as perguntas do agente. Elas ainda podem estar aguardando.',
    AppStringKey.clarificationRetry => 'Tentar de novo',
    AppStringKey.agentsTitle => 'Agentes',
    AppStringKey.agentsWorkingCount => '{count} trabalhando',
    AppStringKey.agentsNeedsAttentionCount => '{count} precisam de atenção',
    AppStringKey.agentsSearchHint =>
      'Buscar agentes por nome, rótulo ou categoria...',
    AppStringKey.agentsSearchClearSemantics => 'Limpar busca',
    AppStringKey.agentsClearSearch => 'Limpar busca',
    AppStringKey.agentsFilterAll => 'Todos',
    AppStringKey.agentsFilterWorking => 'Trabalhando',
    AppStringKey.agentsFilterNeedsYou => 'Precisa de você',
    AppStringKey.agentsFilterIdle => 'Ocioso',
    AppStringKey.agentsFilterSemantics => 'Filtro {label}',
    AppStringKey.agentsNoMatchTitle => 'Nenhum agente encontrado',
    AppStringKey.agentsNoMatchBody =>
      'Nenhum agente corresponde ao filtro ou à busca atual.',
    AppStringKey.agentsClearFilters => 'Limpar filtros',
    AppStringKey.agentsNoAgentsTitle => 'Nenhum agente encontrado',
    AppStringKey.agentsNoAgentsBody =>
      'O daemon do CompozyOS não retornou definições de agentes.',
    AppStringKey.agentsRetry => 'Tentar de novo',
    AppStringKey.agentsLoadErrorTitle => 'Falha ao carregar agentes',
    AppStringKey.agentsLoadErrorBody => 'Não foi possível obter os agentes do daemon do CompozyOS. Verifique a conexão.',
    AppStringKey.agentsCardSemantics => 'Agente {label}, status {status}',
    AppStringKey.agentsRunningCount => '{count} em execução',
    AppStringKey.agentsWaitingCount => '{count} aguardando',
    AppStringKey.agentsIdleNoSessions => 'Ocioso · Nenhuma sessão ativa',
    AppStringKey.agentsStatusWorking => 'Trabalhando',
    AppStringKey.agentsStatusNeedsYou => 'Precisa de você',
    AppStringKey.agentsStatusIdle => 'Ocioso',
    AppStringKey.agentsClose => 'Fechar',
    AppStringKey.agentsSectionSessionPresence => 'PRESENÇA EM SESSÕES',
    AppStringKey.agentsActiveSessionsLabel => 'Sessões ativas:',
    AppStringKey.agentsActiveSessionsValue =>
      '{working} trabalhando · {waiting} aguardando',
    AppStringKey.agentsTotalSessionsLabel => 'Total de sessões no workspace:',
    AppStringKey.agentsSectionEffectiveRuntime => 'RUNTIME EFETIVO',
    AppStringKey.agentsSectionToolsets => 'CONJUNTOS DE FERRAMENTAS',
    AppStringKey.agentsSectionSkills => 'SKILLS',
    AppStringKey.agentsSectionActivity => 'ATIVIDADE E TELEMETRIA',
    AppStringKey.agentsModelPinLabel => 'Modelo fixado:',
    AppStringKey.agentsNotPinned => 'Não fixado (padrão do runtime)',
    AppStringKey.agentsEffectiveProviderLabel => 'Provedor / modelo efetivo:',
    AppStringKey.agentsReasoningEffortLabel => 'Esforço de raciocínio:',
    AppStringKey.agentsPermissionsLabel => 'Permissões:',
    AppStringKey.agentsNoToolsets =>
      'Nenhum conjunto de ferramentas declarado para este agente.',
    AppStringKey.agentsNoSkills => 'Nenhuma skill configurada.',
    AppStringKey.agentsTelemetryUnavailable =>
      'Telemetria indisponível no daemon.',
    AppStringKey.agentsNoActivity =>
      'Nenhuma atividade registrada para este agente nos workspaces atuais.',
    AppStringKey.agentsTotalTokensLabel => 'Total de tokens:',
    AppStringKey.agentsUsdEstimateLabel => 'Estimativa em USD:',
    AppStringKey.agentsActivityEventsLabel => 'Eventos de atividade:',
    AppStringKey.agentsActivityEventsValue =>
      '{events} eventos ({slots} posições)',
    AppStringKey.agentsWorkspacesBreakdown => 'Detalhamento por workspace:',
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

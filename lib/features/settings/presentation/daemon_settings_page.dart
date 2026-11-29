import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings.dart';
import '../../../../core/network/compozy_api_client.dart';
import '../../../../core/network/health_checker.dart';
import '../../../../core/presentation/compozy_feedback.dart';
import '../../../../core/presentation/workspace_catalog.dart';
import '../../../../core/settings/settings.dart';
import '../../../../core/settings/settings_repository.dart';
import '../../../../core/theme/compozy_theme.dart';
import '../../connection/presentation/connection_banner.dart';
import 'widgets/settings_choice_row.dart';
import 'widgets/settings_page_scaffold.dart';
import 'widgets/settings_section.dart';

/// Daemon category: base URL, bearer token, live connection test, workspace
/// selection through the real daemon catalog, and reset to defaults.
class DaemonSettingsPage extends ConsumerStatefulWidget {
  final bool? isAndroid;

  const DaemonSettingsPage({super.key, this.isAndroid});

  @override
  ConsumerState<DaemonSettingsPage> createState() => _DaemonSettingsPageState();
}

class _DaemonSettingsPageState extends ConsumerState<DaemonSettingsPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _baseUrlController;
  late TextEditingController _apiTokenController;
  late TextEditingController _workspaceController;

  bool _obscureToken = true;
  bool _isTestingConnection = false;
  bool? _testConnectionSuccess;
  String? _testFeedbackMessage;
  bool _initialized = false;

  bool get _isAndroid => widget.isAndroid ?? (!kIsWeb && Platform.isAndroid);

  static const _loopbackHosts = {
    'localhost',
    '127.0.0.1',
    '10.0.2.2',
    '::1',
    '[::1]',
  };

  bool _isLoopbackHost(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return false;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasAuthority) return false;
    final host = uri.host.toLowerCase();
    final cleanHost = (host.startsWith('[') && host.endsWith(']'))
        ? host.substring(1, host.length - 1)
        : host;
    return cleanHost == 'localhost' ||
        cleanHost == '127.0.0.1' ||
        cleanHost == '::1';
  }

  @override
  void initState() {
    super.initState();
    final settings = ref.read(settingsProvider);
    _baseUrlController = TextEditingController(text: settings.baseUrl);
    _baseUrlController.addListener(_onBaseUrlChanged);
    _apiTokenController = TextEditingController(text: settings.apiToken ?? '');
    _workspaceController = TextEditingController(
      text: settings.activeWorkspaceId ?? '',
    );
    _workspaceController.addListener(_onWorkspaceChanged);
    _initialized = true;
  }

  void _onBaseUrlChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _onWorkspaceChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _baseUrlController.removeListener(_onBaseUrlChanged);
    _workspaceController.removeListener(_onWorkspaceChanged);
    _baseUrlController.dispose();
    _apiTokenController.dispose();
    _workspaceController.dispose();
    super.dispose();
  }

  void _syncFromSettings(Settings settings) {
    if (!_initialized) return;
    if (_baseUrlController.text != settings.baseUrl) {
      _baseUrlController.text = settings.baseUrl;
    }
    if (_apiTokenController.text != (settings.apiToken ?? '')) {
      _apiTokenController.text = settings.apiToken ?? '';
    }
    if (_workspaceController.text != (settings.activeWorkspaceId ?? '')) {
      _workspaceController.text = settings.activeWorkspaceId ?? '';
    }
  }

  Future<void> _testConnection() async {
    setState(() {
      _isTestingConnection = true;
      _testConnectionSuccess = null;
      _testFeedbackMessage = null;
    });

    final strings = context.strings;

    try {
      final healthChecker = ref.read(healthCheckerProvider);
      final enteredUrl = _baseUrlController.text.trim();
      final normalizedEntered = normalizeCompozyBaseUrl(
        enteredUrl,
        isAndroid: _isAndroid,
      );

      final bool isHealthy;
      if (enteredUrl.isNotEmpty &&
          enteredUrl != healthChecker.baseUrl &&
          normalizedEntered != healthChecker.baseUrl) {
        final customChecker = HealthChecker(
          baseUrl: enteredUrl,
          isAndroid: _isAndroid,
        );
        isHealthy = await customChecker.checkHealth();
      } else {
        isHealthy = await healthChecker.checkHealth();
      }

      if (mounted) {
        setState(() {
          _isTestingConnection = false;
          _testConnectionSuccess = isHealthy;
          _testFeedbackMessage = isHealthy
              ? strings.settingsConnectionReachable
              : strings.settingsConnectionFailed;
        });

        // Invalidate global connection status so app bar reflects the check
        ref.invalidate(connectionStatusProvider);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isTestingConnection = false;
          _testConnectionSuccess = false;
          _testFeedbackMessage = strings.settingsConnectionFailedDetail(
            e.toString(),
          );
        });
      }
    }
  }

  bool _isBreakingConnectivityChange(String oldUrl, String newUrl) {
    final oldUri = Uri.tryParse(oldUrl.trim());
    final newUri = Uri.tryParse(newUrl.trim());

    if (oldUri == null || newUri == null) return false;
    final oldHost = oldUri.host.toLowerCase();
    final newHost = newUri.host.toLowerCase();

    if (oldHost == newHost) return false;

    // Both are local loopback aliases (e.g. host localhost <-> Android 10.0.2.2)
    if (_loopbackHosts.contains(oldHost) && _loopbackHosts.contains(newHost)) {
      return false;
    }

    // Host changed to a different remote endpoint
    return true;
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final strings = context.strings;
    final rawBaseUrl = _baseUrlController.text.trim();
    final rawToken = _apiTokenController.text.trim();
    final rawWorkspace = _workspaceController.text.trim();
    final currentSettings = ref.read(settingsProvider);

    // If changing base URL host to an external domain, require confirmation
    if (_isBreakingConnectivityChange(currentSettings.baseUrl, rawBaseUrl)) {
      final palette = context.palette;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          key: const Key('confirm_url_change_dialog'),
          backgroundColor: palette.card,
          shape: const RoundedRectangleBorder(borderRadius: CompozyRadius.card),
          title: Text(
            strings.settingsChangeUrlTitle,
            style: TextStyle(
              color: palette.fgStrong,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Text(
            strings.settingsChangeUrlBody(currentSettings.baseUrl, rawBaseUrl),
            style: TextStyle(color: palette.muted, fontSize: 13, height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(
                strings.connectionCancel,
                style: TextStyle(
                  color: palette.fgStrong,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              key: const Key('confirm_url_change_button'),
              onPressed: () => Navigator.of(ctx).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: palette.primary,
                foregroundColor: palette.primaryInk,
                shape: const RoundedRectangleBorder(
                  borderRadius: CompozyRadius.pill,
                ),
              ),
              child: Text(strings.settingsChangeUrlConfirm),
            ),
          ],
        ),
      );

      if (confirmed != true) return;
    }

    final defaultUrl = defaultCompozyBaseUrl(isAndroid: _isAndroid);
    final updated = currentSettings.copyWith(
      baseUrl: rawBaseUrl.isNotEmpty ? rawBaseUrl : defaultUrl,
      apiToken: rawToken,
      clearApiToken: rawToken.isEmpty,
      activeWorkspaceId: rawWorkspace,
      clearActiveWorkspaceId: rawWorkspace.isEmpty,
    );

    final notifier = ref.read(settingsProvider.notifier);
    await notifier.updateSettings(updated);

    // Invalidate health checker and connection status
    ref.invalidate(healthCheckerProvider);
    ref.invalidate(connectionStatusProvider);

    if (mounted) {
      showCompozySnack(context, strings.settingsSaved);
    }
  }

  Future<void> _resetDefaults() async {
    final palette = context.palette;
    final strings = context.strings;

    // Destructive action confirmation dialog with safe cancel default
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        key: const Key('confirm_reset_defaults_dialog'),
        backgroundColor: palette.card,
        shape: const RoundedRectangleBorder(borderRadius: CompozyRadius.card),
        title: Text(
          strings.settingsResetTitle,
          style: TextStyle(
            color: palette.fgStrong,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          strings.settingsResetBody,
          style: TextStyle(color: palette.muted, fontSize: 13, height: 1.4),
        ),
        actions: [
          TextButton(
            key: const Key('cancel_reset_defaults_button'),
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              strings.connectionCancel,
              style: TextStyle(
                color: palette.fgStrong,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            key: const Key('confirm_reset_defaults_button'),
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: palette.danger,
              foregroundColor: Colors.white,
              shape: const RoundedRectangleBorder(
                borderRadius: CompozyRadius.pill,
              ),
            ),
            child: Text(strings.settingsReset),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final defaultUrl = defaultCompozyBaseUrl(isAndroid: _isAndroid);
    _baseUrlController.text = defaultUrl;
    _apiTokenController.text = '';
    _workspaceController.text = '';

    // Reset only the daemon fields: appearance and language are separate
    // categories now, so this action must not change them.
    final restored = ref
        .read(settingsProvider)
        .copyWith(
          baseUrl: defaultUrl,
          clearApiToken: true,
          clearActiveWorkspaceId: true,
        );

    final notifier = ref.read(settingsProvider.notifier);
    await notifier.updateSettings(restored);

    ref.invalidate(healthCheckerProvider);
    ref.invalidate(connectionStatusProvider);

    if (mounted) {
      setState(() {
        _testConnectionSuccess = null;
        _testFeedbackMessage = null;
      });

      showCompozySnack(context, strings.settingsResetDone);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    ref.listen<Settings>(settingsProvider, (prev, next) {
      _syncFromSettings(next);
    });

    return SettingsPageScaffold(
      title: strings.settingsCategoryDaemon,
      subtitle: strings.settingsDaemonSubtitle,
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildConnectionCard(context),
              const SizedBox(height: 16),
              _buildAuthCard(context),
              const SizedBox(height: 16),
              _buildWorkspaceCard(context),
              const SizedBox(height: 20),
              _buildActions(context),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildConnectionCard(BuildContext context) {
    final palette = context.palette;
    final strings = context.strings;

    return SettingsSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SettingsSectionHeader(
            icon: Icons.dns_outlined,
            title: strings.settingsConnectionSection,
          ),
          const SizedBox(height: 12),
          SettingsFieldLabel(label: strings.connectionBaseUrlLabel),
          const SizedBox(height: 6),
          TextFormField(
            key: const Key('settings_base_url_field'),
            controller: _baseUrlController,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            style: TextStyle(
              color: palette.fgStrong,
              fontSize: 13,
              fontFamily: 'monospace',
            ),
            decoration: settingsInputDecoration(
              context,
              hint: strings.settingsBaseUrlHint,
            ),
            validator: (value) {
              final trimmed = value?.trim() ?? '';
              if (trimmed.isEmpty) {
                return strings.settingsBaseUrlRequired;
              }
              final uri = Uri.tryParse(trimmed);
              if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
                return strings.settingsBaseUrlInvalid;
              }
              if (uri.scheme != 'http' && uri.scheme != 'https') {
                return strings.settingsBaseUrlScheme;
              }
              if (uri.host.isEmpty) {
                return strings.settingsBaseUrlHost;
              }
              return null;
            },
          ),
          if (_isAndroid && _isLoopbackHost(_baseUrlController.text))
            _buildLoopbackHelper(context),
          const SizedBox(height: 6),
          SettingsHelpText(text: strings.settingsBaseUrlHelp),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            key: const Key('settings_test_connection_button'),
            onPressed: _isTestingConnection ? null : _testConnection,
            icon: _isTestingConnection
                ? SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: palette.fg,
                    ),
                  )
                : const Icon(Icons.wifi_tethering, size: 15),
            label: Text(
              _isTestingConnection
                  ? strings.settingsTesting
                  : strings.setupTestConnection,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: palette.fg,
              backgroundColor: palette.elevated,
              minimumSize: const Size(88, 48),
              side: BorderSide(color: palette.lineStrong),
              shape: const RoundedRectangleBorder(
                borderRadius: CompozyRadius.pill,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
          ),
          if (_isTestingConnection || _testFeedbackMessage != null) ...[
            const SizedBox(height: 12),
            _buildTestConnectionFeedback(context),
          ],
        ],
      ),
    );
  }

  Widget _buildLoopbackHelper(BuildContext context) {
    final palette = context.palette;
    final strings = context.strings;
    final typedUrl = _baseUrlController.text.trim();
    final effectiveUrl = normalizeCompozyBaseUrl(typedUrl, isAndroid: true);

    return Container(
      key: const Key('settings_loopback_helper'),
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: palette.surface2,
        borderRadius: CompozyRadius.input,
        border: Border.all(color: palette.lineStrong, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, size: 15, color: palette.warning),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  strings.setupAndroidHint,
                  style: TextStyle(
                    color: palette.muted,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          if (effectiveUrl != typedUrl) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: palette.elevated,
                borderRadius: CompozyRadius.input,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    strings.settingsEffectiveUrl,
                    style: TextStyle(fontSize: 12, color: palette.muted),
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      effectiveUrl,
                      key: const Key('settings_effective_url_text'),
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.fgStrong,
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTestConnectionFeedback(BuildContext context) {
    final palette = context.palette;
    final strings = context.strings;

    if (_isTestingConnection) {
      return Container(
        key: const Key('connection_test_loading_banner'),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: palette.canvas,
          borderRadius: CompozyRadius.input,
          border: Border.all(color: palette.line, width: 1),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: palette.fg,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                strings.settingsTestingConnectivity,
                style: TextStyle(color: palette.muted, fontSize: 12),
              ),
            ),
          ],
        ),
      );
    }

    if (_testFeedbackMessage != null) {
      final isSuccess = _testConnectionSuccess == true;
      final statusColor = isSuccess ? palette.success : palette.danger;
      final statusIcon = isSuccess
          ? Icons.check_circle_outline
          : Icons.error_outline;

      return Container(
        key: Key(
          isSuccess
              ? 'connection_test_success_banner'
              : 'connection_test_error_banner',
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: palette.canvas,
          borderRadius: CompozyRadius.input,
          border: Border.all(
            color: statusColor.withValues(alpha: 0.4),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Icon(statusIcon, size: 15, color: statusColor),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _testFeedbackMessage!,
                style: TextStyle(
                  color: statusColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildAuthCard(BuildContext context) {
    final palette = context.palette;
    final strings = context.strings;

    return SettingsSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SettingsSectionHeader(
            icon: Icons.key_outlined,
            title: strings.settingsAuthSection,
          ),
          const SizedBox(height: 12),
          SettingsFieldLabel(label: strings.settingsApiTokenLabel),
          const SizedBox(height: 6),
          TextFormField(
            key: const Key('settings_api_token_field'),
            controller: _apiTokenController,
            obscureText: _obscureToken,
            style: TextStyle(
              color: palette.fgStrong,
              fontSize: 13,
              fontFamily: 'monospace',
            ),
            decoration: settingsInputDecoration(
              context,
              hint: strings.settingsApiTokenHint,
              suffixIcon: IconButton(
                key: const Key('settings_toggle_token_visibility'),
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                tooltip: _obscureToken
                    ? strings.settingsShowToken
                    : strings.settingsHideToken,
                icon: Icon(
                  _obscureToken ? Icons.visibility_off : Icons.visibility,
                  size: 18,
                  color: palette.muted,
                ),
                onPressed: () {
                  setState(() {
                    _obscureToken = !_obscureToken;
                  });
                },
              ),
            ),
          ),
          const SizedBox(height: 6),
          SettingsHelpText(text: strings.settingsApiTokenHelp),
        ],
      ),
    );
  }

  Widget _buildWorkspaceCard(BuildContext context) {
    final palette = context.palette;
    final strings = context.strings;

    final activeAsync = ref.watch(activeWorkspaceProvider);
    final active = activeAsync.value;
    final catalogAsync = ref.watch(workspaceCatalogProvider);
    final catalog = catalogAsync.value ?? const <WorkspaceSummary>[];
    final pendingId = _workspaceController.text.trim();
    final effectiveId = active?.workspace?.id;
    final selectedId = pendingId.isNotEmpty ? pendingId : effectiveId;

    return SettingsSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SettingsSectionHeader(
            icon: Icons.workspaces_outlined,
            title: strings.connectionWorkspaceLabel,
          ),
          const SizedBox(height: 12),
          SettingsFieldLabel(label: strings.settingsWorkspaceLabel),
          const SizedBox(height: 6),
          _buildActiveWorkspace(context, active),
          const SizedBox(height: 12),
          SettingsFieldLabel(label: strings.settingsWorkspaceAvailable),
          const SizedBox(height: 6),
          if (catalogAsync.isLoading)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                strings.loadingWorkspace,
                style: TextStyle(color: palette.muted, fontSize: 12),
              ),
            )
          else if (catalogAsync.hasError)
            SettingsHelpText(text: strings.settingsWorkspaceUnavailable)
          else if (catalog.isEmpty)
            SettingsHelpText(text: strings.connectionWorkspaceNone)
          else
            Column(
              key: const Key('settings_workspace_options'),
              children: [
                for (final workspace in catalog) ...[
                  SettingsChoiceRow(
                    key: Key('settings_workspace_option_${workspace.id}'),
                    label: workspace.displayName,
                    detail: workspace.displayName == workspace.id
                        ? null
                        : workspace.id,
                    isSelected: workspace.id == selectedId,
                    onTap: () => _selectWorkspace(workspace.id),
                  ),
                  const SizedBox(height: 6),
                ],
                SettingsChoiceRow(
                  key: const Key('settings_workspace_option_none'),
                  label: strings.settingsWorkspaceNone,
                  isSelected: selectedId == null || selectedId.isEmpty,
                  onTap: () => _selectWorkspace(''),
                ),
              ],
            ),
          const SizedBox(height: 12),
          SettingsFieldLabel(label: strings.settingsWorkspaceIdLabel),
          const SizedBox(height: 6),
          TextFormField(
            key: const Key('settings_workspace_field'),
            controller: _workspaceController,
            style: TextStyle(color: palette.fgStrong, fontSize: 13),
            decoration: settingsInputDecoration(
              context,
              hint: strings.settingsWorkspaceHint,
            ),
          ),
          const SizedBox(height: 6),
          SettingsHelpText(text: strings.settingsWorkspaceHelp),
        ],
      ),
    );
  }

  Widget _buildActiveWorkspace(BuildContext context, ActiveWorkspace? active) {
    final palette = context.palette;
    final strings = context.strings;
    final workspace = active?.workspace;

    final String title;
    final String? detail;
    if (active == null) {
      title = strings.loadingWorkspace;
      detail = null;
    } else if (workspace != null) {
      title = workspace.displayName;
      detail = workspace.displayName == workspace.id ? null : workspace.id;
    } else {
      title = strings.settingsWorkspaceNone;
      detail = null;
    }

    return Container(
      key: const Key('settings_active_workspace'),
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: palette.surface2,
        borderRadius: CompozyRadius.input,
        border: Border.all(color: palette.line, width: 1),
      ),
      child: Row(
        children: [
          Icon(Icons.workspaces_outlined, size: 16, color: palette.muted),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: palette.fgStrong,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (detail != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    detail,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: palette.muted,
                      fontFamily: 'monospace',
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _selectWorkspace(String workspaceId) {
    compozyHaptic();
    _workspaceController.text = workspaceId;
  }

  Widget _buildActions(BuildContext context) {
    final palette = context.palette;
    final strings = context.strings;

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        // Primary monochrome pill action
        ElevatedButton(
          key: const Key('settings_save_button'),
          onPressed: _saveSettings,
          style: ElevatedButton.styleFrom(
            backgroundColor: palette.primary,
            foregroundColor: palette.primaryInk,
            minimumSize: const Size(88, 48),
            elevation: 0,
            shape: const RoundedRectangleBorder(
              borderRadius: CompozyRadius.pill,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
          child: Text(
            strings.settingsSave,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              letterSpacing: -0.1,
            ),
          ),
        ),
        // Secondary action
        TextButton(
          key: const Key('settings_reset_button'),
          onPressed: _resetDefaults,
          style: TextButton.styleFrom(
            foregroundColor: palette.muted,
            minimumSize: const Size(88, 48),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          child: Text(
            strings.settingsReset,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:raff/core/caching/app_cache_store.dart';
import 'package:raff/core/extensions/context_extensions.dart';
import 'package:raff/core/localization/locale_cubit.dart';
import 'package:raff/core/services/app_config.dart';
import 'package:raff/core/services/reminder_service.dart';
import 'package:raff/core/utils/constants.dart';
import 'package:raff/features/Library/presentation/view_model/favorites_cubit/favorites_cubit.dart';
import 'package:raff/core/services/service_locator.dart';
import 'package:raff/core/theme/app_colors.dart';
import 'package:raff/core/theme/app_text_styles.dart';
import 'package:raff/core/widgets/custom_snack_bar.dart';
import 'package:raff/features/Settings/presentation/view_model/settings_cubit/settings_cubit.dart';
import 'package:raff/features/Settings/presentation/view_model/settings_cubit/settings_state.dart';
import 'package:raff/features/Sync/presentation/views/widgets/account_sync_section.dart';

/// Settings: appearance, reader font, results language, daily reminder,
/// cache. Every control writes through [SettingsCubit] immediately.
class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<SettingsCubit, SettingsState>(
          builder: (context, state) {
            final cubit = context.read<SettingsCubit>();
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: <Widget>[
                Row(
                  children: <Widget>[
                    IconButton(
                      onPressed: () => GoRouter.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    Text(
                      strings.settings,
                      style: AppTextStyles.textStyle30(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _SectionTitle(strings.themeMode),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  children: <Widget>[
                    _chip(
                      strings.themeDark,
                      state.themeMode == ThemeMode.dark,
                      () => cubit.setThemeMode(ThemeMode.dark),
                    ),
                    _chip(
                      strings.themeLight,
                      state.themeMode == ThemeMode.light,
                      () => cubit.setThemeMode(ThemeMode.light),
                    ),
                    _chip(
                      strings.themeSystem,
                      state.themeMode == ThemeMode.system,
                      () => cubit.setThemeMode(ThemeMode.system),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                _SectionTitle(
                  '${strings.readerFontSize} (${state.readerFontSize.round()})',
                ),
                Slider(
                  value: state.readerFontSize,
                  min: 14,
                  max: 28,
                  divisions: 14,
                  activeColor: AppColors.coral,
                  onChanged: cubit.setReaderFontSize,
                ),
                Text(
                  strings.tagline,
                  style: TextStyle(fontSize: state.readerFontSize),
                ),
                const SizedBox(height: 28),
                _SectionTitle(strings.resultsLanguage),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  children: <Widget>[
                    _chip(
                      strings.filterLanguageAny,
                      state.resultsLanguage == null,
                      () => cubit.setResultsLanguage(null),
                    ),
                    _chip(
                      strings.filterLanguageArabic,
                      state.resultsLanguage == 'ar',
                      () => cubit.setResultsLanguage('ar'),
                    ),
                    _chip(
                      strings.filterLanguageEnglish,
                      state.resultsLanguage == 'en',
                      () => cubit.setResultsLanguage('en'),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    strings.dailyReminder,
                    style: AppTextStyles.textStyle16(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  value: state.reminderEnabled,
                  activeThumbColor: AppColors.coral,
                  onChanged: (enabled) =>
                      _toggleReminder(context, enabled, state),
                ),
                if (state.reminderEnabled)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.schedule_rounded,
                      color: AppColors.amber,
                    ),
                    title: Text(
                      strings.reminderTime,
                      style: AppTextStyles.textStyle16(),
                    ),
                    trailing: Text(
                      TimeOfDay(
                        hour: state.reminderHour,
                        minute: state.reminderMinute,
                      ).format(context),
                      style: AppTextStyles.textStyle16(
                        color: AppColors.coral,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    onTap: () => _pickReminderTime(context, state),
                  ),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: () async {
                    await getIt.get<AppCacheStore>().clearAll();
                    if (context.mounted) {
                      customSnackBar(context, strings.cacheCleared);
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.coral,
                    side: const BorderSide(color: AppColors.wood),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.cleaning_services_rounded),
                  label: Text(strings.clearCache),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () => context.read<LocaleCubit>().toggle(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.amber,
                    side: const BorderSide(color: AppColors.wood),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.language_rounded),
                  label: Text(strings.languageToggleLabel),
                ),
                const SizedBox(height: 32),
                const AccountSyncSection(),
                const SizedBox(height: 32),
                _SectionTitle(strings.aboutRaff),
                const SizedBox(height: 8),
                Text(
                  '${strings.appTitle} — ${strings.tagline}',
                  style: AppTextStyles.textStyle16(color: AppColors.muted),
                ),
                Text(
                  strings.versionLabel(AppConfig.appVersion),
                  style: AppTextStyles.textStyle14(color: AppColors.muted),
                ),
                const SizedBox(height: 20),
                _SectionTitle(strings.privacyTitle),
                const SizedBox(height: 8),
                Text(
                  strings.privacyBody,
                  style: AppTextStyles.textStyle14(color: AppColors.muted),
                ),
                const SizedBox(height: 20),
                _SectionTitle(strings.supportTitle),
                const SizedBox(height: 8),
                Text(
                  strings.supportBody,
                  style: AppTextStyles.textStyle14(color: AppColors.muted),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => urlLauncher(
                    context,
                    'https://github.com/HusseinMohamed99/Raff/issues',
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.amber,
                    side: const BorderSide(color: AppColors.wood),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.support_agent_rounded),
                  label: Text(strings.supportTitle),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () => _confirmReset(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.coral,
                    side: const BorderSide(color: AppColors.coral),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.delete_forever_rounded),
                  label: Text(strings.resetData),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) => ChoiceChip(
    label: Text(label),
    selected: selected,
    onSelected: (_) => onTap(),
    selectedColor: AppColors.coral,
    backgroundColor: AppColors.navyCard,
    labelStyle: TextStyle(
      color: selected ? AppColors.navy : AppColors.cream,
      fontWeight: FontWeight.w700,
    ),
    side: BorderSide(color: selected ? AppColors.coral : AppColors.wood),
    showCheckmark: false,
  );

  Future<void> _confirmReset(BuildContext context) async {
    final strings = context.strings;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.resetDataConfirmTitle),
        content: Text(strings.resetDataConfirmBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.coral,
              foregroundColor: AppColors.navy,
            ),
            child: Text(strings.resetData),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    await context.read<FavoritesCubit>().resetAll();
    await getIt.get<AppCacheStore>().clearAll();
    if (context.mounted) {
      customSnackBar(context, strings.dataErased);
    }
  }

  String _reminderBody(BuildContext context) {
    final strings = context.strings;
    final continueBook = context.read<FavoritesCubit>().state.continueBook;
    if (continueBook != null && continueBook.title.isNotEmpty) {
      return strings.reminderContinueBody(continueBook.title);
    }
    return strings.reminderBody;
  }

  Future<void> _toggleReminder(
    BuildContext context,
    bool enabled,
    SettingsState state,
  ) async {
    final strings = context.strings;
    final cubit = context.read<SettingsCubit>();
    final service = getIt.get<ReminderService>();
    final reminderBody = _reminderBody(context);
    if (!enabled) {
      await service.cancel();
      await cubit.setReminder(enabled: false);
      return;
    }
    final granted = await service.requestPermission();
    if (!granted) {
      if (context.mounted) {
        customSnackBar(context, strings.reminderPermissionDenied);
      }
      return;
    }
    await service.scheduleDaily(
      hour: state.reminderHour,
      minute: state.reminderMinute,
      title: strings.appTitle,
      body: reminderBody,
    );
    await cubit.setReminder(enabled: true);
  }

  Future<void> _pickReminderTime(
    BuildContext context,
    SettingsState state,
  ) async {
    final strings = context.strings;
    final reminderBody = _reminderBody(context);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: state.reminderHour,
        minute: state.reminderMinute,
      ),
    );
    if (picked == null || !context.mounted) {
      return;
    }
    await getIt.get<ReminderService>().scheduleDaily(
      hour: picked.hour,
      minute: picked.minute,
      title: strings.appTitle,
      body: reminderBody,
    );
    if (context.mounted) {
      await context.read<SettingsCubit>().setReminder(
        enabled: true,
        hour: picked.hour,
        minute: picked.minute,
      );
    }
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Text(
    title,
    style: AppTextStyles.textStyle18(fontWeight: FontWeight.w800),
  );
}

import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:raff/core/localization/app_strings.dart';
import 'package:raff/core/theme/app_colors.dart';
import 'package:raff/core/theme/app_text_styles.dart';
import 'package:raff/core/widgets/custom_snack_bar.dart';
import 'package:raff/core/widgets/raff_icons.dart';
import 'package:raff/features/Import/data/goodreads_import.dart';
import 'package:raff/features/Insights/data/reading_insights.dart';
import 'package:raff/features/Library/presentation/view_model/favorites_cubit/favorites_cubit.dart';
import 'package:raff/features/Library/presentation/view_model/favorites_cubit/favorites_state.dart';
import 'package:share_plus/share_plus.dart';

/// Challenges, badges, deep stats, year-in-books and Goodreads import —
/// all computed from the owner's real library.
class InsightsView extends StatelessWidget {
  const InsightsView({super.key});

  Future<void> _import(BuildContext context) async {
    final strings = AppStrings.of(context);
    final picked = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const <String>['csv'],
    );
    final bytes = picked.isEmpty ? null : await picked.single.readAsBytes();
    if (bytes == null || !context.mounted) return;
    final result = parseGoodreadsCsv(utf8.decode(bytes, allowMalformed: true));
    final added = await context.read<FavoritesCubit>().importBooks(
      result.books,
    );
    if (!context.mounted) return;
    customSnackBar(
      context,
      strings.importReport(
        added,
        result.skipped + (result.books.length - added),
        result.unmatched,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(strings.insightsTitle)),
      body: BlocBuilder<FavoritesCubit, FavoritesState>(
        builder: (context, state) {
          final insights = ReadingInsights.fromBooks(
            state.books,
            yearlyGoal: state.yearlyGoal,
            streakDays: state.streakDays,
          );
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            children: <Widget>[
              _ChallengeCard(
                icon: Icons.calendar_month_rounded,
                title: strings.monthlyChallenge,
                done: insights.finishedThisMonth,
                target: insights.monthlyTarget,
                fraction: insights.monthlyFraction,
              ),
              const SizedBox(height: 12),
              _ChallengeCard(
                icon: Icons.emoji_events_rounded,
                title: strings.yearlyChallenge,
                done: insights.finishedThisYear,
                target: insights.yearlyTarget,
                fraction: insights.yearlyFraction,
              ),
              const SizedBox(height: 22),
              Text(strings.badgesTitle, style: AppTextStyles.textStyle20()),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: insights.badges
                    .map(
                      (badge) => Chip(
                        avatar: Icon(
                          badge.earned
                              ? Icons.military_tech_rounded
                              : Icons.lock_rounded,
                          size: 18,
                          color: badge.earned
                              ? AppColors.amber
                              : AppColors.muted,
                        ),
                        label: Text(strings.badgeName(badge.id)),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 22),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _StatCard(
                      icon: Icons.menu_book_rounded,
                      value: '${insights.pagesRead}',
                      label: strings.pagesReadLabel,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      icon: Icons.timer_rounded,
                      value: '${insights.estimatedMinutes}',
                      label: strings.minutesEstimate,
                    ),
                  ),
                ],
              ),
              if (insights.topAuthors.isNotEmpty) ...<Widget>[
                const SizedBox(height: 22),
                Text(strings.topAuthors, style: AppTextStyles.textStyle20()),
                ...insights.topAuthors.map(
                  (e) => ListTile(
                    leading: const RaffIconBadge(
                      icon: Icons.person_rounded,
                      size: 36,
                      iconSize: 20,
                    ),
                    title: Text(e.key),
                    trailing: Text('${e.value}'),
                  ),
                ),
              ],
              if (insights.topCategories.isNotEmpty) ...<Widget>[
                const SizedBox(height: 12),
                Text(strings.topCategories, style: AppTextStyles.textStyle20()),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: insights.topCategories
                      .map((e) => Chip(label: Text('${e.key} · ${e.value}')))
                      .toList(),
                ),
              ],
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => SharePlus.instance.share(
                  ShareParams(
                    text: insights.yearSummaryText(
                      arabic: strings.isArabic,
                      year: DateTime.now().year,
                    ),
                  ),
                ),
                icon: const Icon(Icons.ios_share_rounded),
                label: Text(strings.shareYear),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => _import(context),
                icon: const Icon(Icons.upload_file_rounded),
                label: Text(strings.goodreadsImport),
              ),
              const SizedBox(height: 6),
              Text(
                strings.goodreadsHint,
                style: AppTextStyles.textStyle14(color: AppColors.muted),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  const _ChallengeCard({
    required this.icon,
    required this.title,
    required this.done,
    required this.target,
    required this.fraction,
  });
  final IconData icon;
  final String title;
  final int done;
  final int target;
  final double fraction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.navyCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.wood),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              RaffIconBadge(icon: icon, filled: true),
              const SizedBox(width: 12),
              Expanded(child: Text(title, style: AppTextStyles.textStyle18())),
              Text('$done / $target', style: AppTextStyles.textStyle18()),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: fraction,
            minHeight: 10,
            borderRadius: BorderRadius.circular(8),
            color: AppColors.coral,
            backgroundColor: AppColors.navy,
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
  });
  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.navyCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.wood),
      ),
      child: Column(
        children: <Widget>[
          RaffIconBadge(icon: icon, filled: true),
          const SizedBox(height: 8),
          Text(value, style: AppTextStyles.textStyle30()),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTextStyles.textStyle14(color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

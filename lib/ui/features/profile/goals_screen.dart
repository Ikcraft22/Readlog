import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/catalogs.dart';
import '../../../data/repositories/readlog_repository.dart';
import '../../../domain/models/goal_and_profile.dart';
import '../../../l10n/context_localizations.dart';
import '../../../domain/use_cases/stats_calculator.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key, required this.repository});

  final ReadlogRepository repository;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: repository,
      builder: (context, _) {
        final goals = repository.goals;
        return Scaffold(
          appBar: AppBar(title: Text(context.l10n.readingGoals)),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openGoalEditor(context, repository, null),
            icon: const Icon(Icons.add_rounded),
            label: Text(context.l10n.newGoal),
          ),
          body: goals.isEmpty
              ? Center(
                  child: FilledButton.icon(
                    onPressed: () => _openGoalEditor(context, repository, null),
                    icon: const Icon(Icons.flag_rounded),
                    label: Text(context.l10n.createFirstGoal),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                  itemCount: goals.length,
                  itemBuilder: (context, i) {
                    final g = goals[i];
                    final current = StatsCalculator.computeGoalProgress(
                      goal: g,
                      books: repository.books,
                      shelves: repository.shelves,
                      sessions: repository.sessions,
                    );
                    final frac = g.targetAmount <= 0
                        ? 0.0
                        : (current / g.targetAmount).clamp(0.0, 1.0);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    g.title?.isNotEmpty == true
                                        ? g.title!
                                        : context.l10n.goalTitleFallback(
                                            g.metric.label,
                                            g.periodType.label,
                                          ),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined),
                                  onPressed: () =>
                                      _openGoalEditor(context, repository, g),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () => repository.deleteGoal(g.id),
                                ),
                              ],
                            ),
                            Text(
                              context.l10n.goalDateRange(
                                DateFormat('dd/MM/yyyy').format(g.startDate),
                                DateFormat('dd/MM/yyyy').format(g.endDate),
                                g.activityFilter.label,
                              ),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 10),
                            LinearProgressIndicator(
                              value: frac,
                              minHeight: 10,
                              color: Color(g.ringColorHex),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              context.l10n.goalProgress(
                                current,
                                g.targetAmount,
                                g.metric.label.toLowerCase(),
                                (frac * 100).round(),
                              ),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (g.personalNote != null &&
                                g.personalNote!.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                g.personalNote!,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }

  Future<void> _openGoalEditor(
    BuildContext context,
    ReadlogRepository repo,
    ReadingGoal? existing,
  ) async {
    final now = DateTime.now();
    var metric = existing?.metric ?? GoalMetric.books;
    var activity = existing?.activityFilter ?? GoalActivityFilter.both;
    var period = existing?.periodType ?? GoalPeriodType.yearly;
    var startDate = existing?.startDate ?? DateTime(now.year, 1, 1);
    var endDate = existing?.endDate ?? DateTime(now.year, 12, 31, 23, 59);
    var target = existing?.targetAmount ?? 12;
    var ringColor = existing?.ringColorHex ?? 0xFF6C8EF5;
    var pinned = existing?.isPinnedToProfile ?? true;
    final selectedBookIds = {
      ...(existing?.selectedBookIds ?? const <String>[]),
    };

    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final amountCtrl = TextEditingController(text: '$target');
    final noteCtrl = TextEditingController(text: existing?.personalNote ?? '');

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final daysLeft = (endDate.difference(DateTime.now()).inDays).clamp(
            1,
            3650,
          );
          final parsedTarget = int.tryParse(amountCtrl.text.trim()) ?? target;
          final pacePerMonth = (parsedTarget / (daysLeft / 30.0))
              .toStringAsFixed(1);

          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.88,
            builder: (ctx, scrollCtrl) => ListView(
              controller: scrollCtrl,
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  existing == null ? ctx.l10n.newGoal : ctx.l10n.editGoal,
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Text(
                  ctx.l10n.whatToCount,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                SegmentedButton<GoalMetric>(
                  segments: [
                    for (final m in GoalMetric.values)
                      ButtonSegment(value: m, label: Text(m.label)),
                  ],
                  selected: {metric},
                  onSelectionChanged: (s) =>
                      setModalState(() => metric = s.first),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final f in GoalActivityFilter.values)
                      ChoiceChip(
                        label: Text(f.label),
                        selected: activity == f,
                        onSelected: (_) => setModalState(() => activity = f),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  ctx.l10n.period,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final p in GoalPeriodType.values)
                      ChoiceChip(
                        label: Text(p.label),
                        selected: period == p,
                        onSelected: (_) => setModalState(() => period = p),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    ActionChip(
                      label: Text(ctx.l10n.thisMonth),
                      onPressed: () => setModalState(() {
                        period = GoalPeriodType.monthly;
                        startDate = DateTime(now.year, now.month, 1);
                        endDate = DateTime(now.year, now.month + 1, 0, 23, 59);
                      }),
                    ),
                    ActionChip(
                      label: Text(ctx.l10n.next30Days),
                      onPressed: () => setModalState(() {
                        period = GoalPeriodType.custom;
                        startDate = now;
                        endDate = now.add(const Duration(days: 30));
                      }),
                    ),
                    ActionChip(
                      label: Text(ctx.l10n.restOfYear),
                      onPressed: () => setModalState(() {
                        period = GoalPeriodType.yearly;
                        startDate = now;
                        endDate = DateTime(now.year, 12, 31, 23, 59);
                      }),
                    ),
                    ActionChip(
                      label: Text('${now.year + 1}'),
                      onPressed: () => setModalState(() {
                        period = GoalPeriodType.yearly;
                        startDate = DateTime(2027, 1, 1);
                        endDate = DateTime(2027, 12, 31, 23, 59);
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  ctx.l10n.targetAndName,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: amountCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: ctx.l10n.targetAmount,
                        ),
                        onChanged: (_) => setModalState(() {}),
                      ),
                    ),
                    const SizedBox(width: 8),
                    for (final shortcut in [3, 5, 10])
                      Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: ActionChip(
                          label: Text('$shortcut'),
                          onPressed: () => setModalState(() {
                            amountCtrl.text = '$shortcut';
                            target = shortcut;
                          }),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  ctx.l10n.estimatedPace(
                    pacePerMonth,
                    metric.label.toLowerCase(),
                  ),
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(labelText: ctx.l10n.optionalName),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(ctx.l10n.pinToProfile),
                  value: pinned,
                  onChanged: (v) => setModalState(() => pinned = v),
                ),
                const SizedBox(height: 8),
                Text(
                  ctx.l10n.ringColor,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final hex in ReadlogCatalogs.accentPalette)
                      GestureDetector(
                        onTap: () => setModalState(() => ringColor = hex),
                        child: CircleAvatar(
                          radius: 15,
                          backgroundColor: Color(hex),
                          child: ringColor == hex
                              ? const Icon(
                                  Icons.check,
                                  size: 14,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      ),
                  ],
                ),
                if (repo.books.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    ctx.l10n.chooseSpecificBooks,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Wrap(
                    spacing: 6,
                    children: [
                      for (final b in repo.books.take(15))
                        FilterChip(
                          label: Text(b.title),
                          selected: selectedBookIds.contains(b.id),
                          onSelected: (sel) => setModalState(() {
                            sel
                                ? selectedBookIds.add(b.id)
                                : selectedBookIds.remove(b.id);
                          }),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 10),
                TextField(
                  controller: noteCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(labelText: ctx.l10n.personalNote),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: () async {
                    final amount = int.tryParse(amountCtrl.text.trim()) ?? 1;
                    final nowUtc = DateTime.now().toUtc();
                    await repo.upsertGoal(
                      ReadingGoal(
                        id: existing?.id ?? const Uuid().v4(),
                        title: titleCtrl.text.trim().isEmpty
                            ? null
                            : titleCtrl.text.trim(),
                        metric: metric,
                        activityFilter: activity,
                        periodType: period,
                        startDate: startDate,
                        endDate: endDate,
                        targetAmount: amount.clamp(1, 1000000),
                        ringColorHex: ringColor,
                        isPinnedToProfile: pinned,
                        selectedBookIds: selectedBookIds.toList(),
                        personalNote: noteCtrl.text.trim().isEmpty
                            ? null
                            : noteCtrl.text.trim(),
                        createdAt: existing?.createdAt ?? nowUtc,
                        updatedAt: nowUtc,
                      ),
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: Text(ctx.l10n.saveGoal),
                ),
              ],
            ),
          );
        },
      ),
    );
    titleCtrl.dispose();
    amountCtrl.dispose();
    noteCtrl.dispose();
  }
}

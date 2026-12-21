import 'package:flutter/material.dart';

import '../../../data/repositories/readlog_repository.dart';
import '../../../domain/models/goal_and_profile.dart';
import '../../../domain/use_cases/profile_layout.dart';
import '../../../l10n/context_localizations.dart';
import '../profile/profile_screen.dart';
import 'settings_common.dart';

/// Diseño del perfil: qué tarjetas se ven, cómo se pintan los estantes y el
/// orden de los widgets. Sustituye al editor de tarjetas del diálogo de Perfil.
class ProfileDesignScreen extends StatelessWidget {
  const ProfileDesignScreen({super.key, required this.repository});

  final ReadlogRepository repository;

  /// Aplica el cambio sobre el perfil actual, no sobre el de la última
  /// pintura, para que dos cambios seguidos no se pisen.
  Future<void> _apply(UserProfile Function(UserProfile current) change) =>
      repository.updateProfile(change(repository.profile));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: repository,
      builder: (context, _) {
        final profile = repository.profile;
        final inputs = profileCardInputs(repository);
        final cardLabels = _cardLabels(context);
        final widgetLabels = _widgetLabels(context);
        final widgetOrder = ProfileLayout.widgetOrder(profile.profileCardsOrder);

        return SettingsPage(
          title: l10n.settingsProfileDesign,
          children: [
            _SectionHeader(
              title: l10n.profileDesignChooseCards,
              description: l10n.profileDesignChooseCardsDescription,
            ),
            for (final cardId in ProfileLayout.orderedGroupCards(
              profile.profileCardsOrder,
            ))
              Card(
                key: ValueKey('profile-design-card-$cardId'),
                margin: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SwitchListTile.adaptive(
                      key: ValueKey('profile-design-card-switch-$cardId'),
                      title: Text(cardLabels[cardId]!),
                      value: ProfileLayout.isCardVisible(profile, cardId),
                      onChanged: (visible) => _apply(
                        (current) => ProfileLayout.setCardVisible(
                          current,
                          cardId,
                          visible,
                        ),
                      ),
                    ),
                    Opacity(
                      opacity: ProfileLayout.isCardVisible(profile, cardId)
                          ? 1
                          : 0.4,
                      child: IgnorePointer(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
                          child: ProfileCardView(
                            cardId: cardId,
                            repository: repository,
                            stats: inputs.stats,
                            primaryGoal: inputs.primaryGoal,
                            showEmptyPlaceholder: true,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            _SectionHeader(
              title: l10n.profileDesignShelfStyleTitle,
              description: l10n.profileDesignShelfStyleDescription,
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final style in ProfileShelfStyle.values)
                  ChoiceChip(
                    key: ValueKey('profile-design-shelf-style-${style.name}'),
                    label: Text(_shelfStyleLabel(context, style)),
                    selected: profile.profileShelfStyle == style,
                    onSelected: (_) => _apply(
                      (current) => current.copyWith(profileShelfStyle: style),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            IgnorePointer(
              child: ProfileCardView(
                key: ValueKey(
                  'profile-design-shelf-preview-${profile.profileShelfStyle.name}',
                ),
                cardId: 'shelves',
                repository: repository,
                stats: inputs.stats,
                primaryGoal: inputs.primaryGoal,
                shelfStyle: profile.profileShelfStyle,
                showEmptyPlaceholder: true,
              ),
            ),
            const SizedBox(height: 12),
            _SectionHeader(
              title: l10n.profileDesignWidgetsTitle,
              description: l10n.profileDesignWidgetsDescription,
            ),
            Card(
              child: ReorderableListView(
                key: const ValueKey('profile-design-widget-list'),
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: false,
                onReorder: (oldIndex, newIndex) => _apply(
                  (current) =>
                      ProfileLayout.reorderWidgets(current, oldIndex, newIndex),
                ),
                children: [
                  for (var index = 0; index < widgetOrder.length; index++)
                    SwitchListTile.adaptive(
                      key: ValueKey('profile-design-widget-${widgetOrder[index]}'),
                      title: Text(widgetLabels[widgetOrder[index]]!),
                      secondary: ReorderableDragStartListener(
                        index: index,
                        child: Tooltip(
                          message: l10n.profileDesignDragHandle,
                          child: const Icon(Icons.drag_handle),
                        ),
                      ),
                      value: ProfileLayout.isWidgetVisible(
                        profile,
                        widgetOrder[index],
                      ),
                      onChanged: (visible) => _apply(
                        (current) => ProfileLayout.setWidgetVisible(
                          current,
                          widgetOrder[index],
                          visible,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              key: const ValueKey('profile-design-reset'),
              icon: const Icon(Icons.restore_rounded),
              label: Text(l10n.profileDesignReset),
              onPressed: () async {
                await _apply(ProfileLayout.resetToDefaults);
                if (!context.mounted) return;
                showSettingsMessage(context, l10n.profileDesignResetDone);
              },
            ),
          ],
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 2),
          Text(description, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

Map<String, String> _cardLabels(BuildContext context) {
  final l10n = context.l10n;
  return {
    'quick_stats': l10n.profileCardStats,
    'reading_now': l10n.profileCardReadingNow,
    'library_summary': l10n.profileCardLibrarySummary,
    'reading_identity': l10n.profileCardReadingIdentity,
    'custom_shelf': l10n.profileCardCustomShelf,
  };
}

Map<String, String> _widgetLabels(BuildContext context) {
  final l10n = context.l10n;
  return {
    kProfileCardsWidgetId: l10n.profileDesignWidgetProfileCards,
    'goal': l10n.profileDesignWidgetGoal,
    'calendar': l10n.profileCardCalendar,
    'quote_of_day': l10n.profileCardQuoteOfDay,
    'shelves': l10n.profileDesignWidgetShelves,
    'favorite_books': l10n.profileCardFavoriteBooks,
  };
}

String _shelfStyleLabel(BuildContext context, ProfileShelfStyle style) {
  final l10n = context.l10n;
  return switch (style) {
    ProfileShelfStyle.standard => l10n.profileShelfStyleStandard,
    ProfileShelfStyle.mini => l10n.profileShelfStyleMini,
    ProfileShelfStyle.spine => l10n.profileShelfStyleSpine,
  };
}

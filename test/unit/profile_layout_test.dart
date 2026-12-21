import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/domain/models/goal_and_profile.dart';
import 'package:readlog/domain/use_cases/profile_layout.dart';

void main() {
  group('ProfileLayout', () {
    test('factory order has the ten known card keys without repeats', () {
      final order = ProfileLayout.defaultOrder;

      expect(order, hasLength(10));
      expect(order.toSet(), ProfileLayout.allCardIds.toSet());
    });

    test('default widget order groups the cards at the first card', () {
      expect(ProfileLayout.widgetOrder(ProfileLayout.defaultOrder), [
        'profile_cards',
        'goal',
        'calendar',
        'shelves',
        'quote_of_day',
        'favorite_books',
      ]);
    });

    test('every card key is painted by default and none twice', () {
      final ids = ProfileLayout.visibleCardIds(const UserProfile());

      expect(ids, hasLength(10));
      expect(ids.toSet(), ProfileLayout.allCardIds.toSet());
      expect(ids.take(5), ProfileLayout.cardGroupIds);
    });

    test('hiding the group widget hides all its cards but keeps the rest', () {
      final profile = ProfileLayout.setWidgetVisible(
        const UserProfile(),
        kProfileCardsWidgetId,
        false,
      );
      final ids = ProfileLayout.visibleCardIds(profile);

      expect(ids, ['goal', 'calendar', 'shelves', 'quote_of_day', 'favorite_books']);
      // Las tarjetas del grupo conservan su elección individual.
      expect(profile.hiddenProfileCards, [kProfileCardsWidgetId]);
    });

    test('hiding one card of the group leaves the others', () {
      final hidden = ProfileLayout.setCardVisible(
        const UserProfile(),
        'quick_stats',
        false,
      );
      final ids = ProfileLayout.visibleCardIds(hidden);

      expect(ids, isNot(contains('quick_stats')));
      expect(ids, hasLength(9));

      final shown = ProfileLayout.setCardVisible(hidden, 'quick_stats', true);
      expect(shown.hiddenProfileCards, isEmpty);
      expect(ProfileLayout.visibleCardIds(shown), hasLength(10));
    });

    test('showing a widget twice does not duplicate hidden keys', () {
      var profile = const UserProfile();
      profile = ProfileLayout.setWidgetVisible(profile, 'goal', false);
      profile = ProfileLayout.setWidgetVisible(profile, 'goal', false);

      expect(profile.hiddenProfileCards, ['goal']);
    });

    test('moving the group widget moves all its cards together', () {
      final moved = ProfileLayout.reorderWidgets(const UserProfile(), 0, 3);

      expect(ProfileLayout.widgetOrder(moved.profileCardsOrder), [
        'goal',
        'calendar',
        'profile_cards',
        'shelves',
        'quote_of_day',
        'favorite_books',
      ]);
      expect(moved.profileCardsOrder, hasLength(10));
      expect(moved.profileCardsOrder.toSet(), ProfileLayout.allCardIds.toSet());
      expect(ProfileLayout.visibleCardIds(moved).take(2), ['goal', 'calendar']);
    });

    test('moving the last widget to the top follows ReorderableListView', () {
      final moved = ProfileLayout.reorderWidgets(const UserProfile(), 5, 0);

      expect(ProfileLayout.widgetOrder(moved.profileCardsOrder).first, 'favorite_books');
      expect(ProfileLayout.visibleCardIds(moved).first, 'favorite_books');
    });

    test('an out-of-range reorder changes nothing', () {
      const profile = UserProfile();

      expect(ProfileLayout.reorderWidgets(profile, 9, 0), same(profile));
    });

    test('card order inside the group is kept and missing cards are added', () {
      final profile = UserProfile.fromJson({
        'profileCardsOrder': ['reading_now', 'quick_stats', 'goal'],
      });

      expect(ProfileLayout.orderedGroupCards(profile.profileCardsOrder), [
        'reading_now',
        'quick_stats',
        'library_summary',
        'reading_identity',
        'custom_shelf',
      ]);
    });

    test('unknown keys are ignored and every widget is still present', () {
      final order = ProfileLayout.widgetOrder(['bogus', 'goal']);

      expect(order.first, 'goal');
      expect(order.toSet(), ProfileLayout.widgetIds.toSet());
      expect(order, hasLength(6));
    });

    test('reset restores order, visibility and shelf style only', () {
      var profile = const UserProfile(
        displayName: 'Ana',
        quoteOfTheDay: 'Una cita',
        customShelfBookIds: ['b1'],
      );
      profile = ProfileLayout.reorderWidgets(profile, 0, 4);
      profile = ProfileLayout.setWidgetVisible(profile, 'goal', false);
      profile = profile.copyWith(profileShelfStyle: ProfileShelfStyle.spine);

      final reset = ProfileLayout.resetToDefaults(profile);

      expect(reset.profileCardsOrder, ProfileLayout.defaultOrder);
      expect(reset.hiddenProfileCards, isEmpty);
      expect(reset.profileShelfStyle, ProfileShelfStyle.standard);
      expect(reset.displayName, 'Ana');
      expect(reset.quoteOfTheDay, 'Una cita');
      expect(reset.customShelfBookIds, ['b1']);
    });

    test('layout survives a JSON round trip', () {
      var profile = ProfileLayout.reorderWidgets(const UserProfile(), 1, 5);
      profile = ProfileLayout.setWidgetVisible(
        profile,
        kProfileCardsWidgetId,
        false,
      );
      profile = ProfileLayout.setCardVisible(profile, 'custom_shelf', false);

      final restored = UserProfile.fromJson(profile.toJson());

      expect(restored.profileCardsOrder, profile.profileCardsOrder);
      expect(restored.hiddenProfileCards, profile.hiddenProfileCards);
      expect(
        ProfileLayout.visibleCardIds(restored),
        ProfileLayout.visibleCardIds(profile),
      );
    });
  });
}

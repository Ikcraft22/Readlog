import 'package:flutter_test/flutter_test.dart';
import 'package:readlog/domain/models/goal_and_profile.dart';

void main() {
  group('Profile cards calculations', () {
    test('custom_shelf displays selected books', () {
      final profile = UserProfile(
        customShelfBookIds: ['book1', 'book2'],
      );

      expect(profile.customShelfBookIds, ['book1', 'book2']);
    });

    test('quote_of_day displays when set', () {
      final profile = UserProfile(
        quoteOfTheDay: 'La lectura es para el alma lo que el ejercicio es para el cuerpo.',
      );

      expect(profile.quoteOfTheDay, isNotEmpty);
    });

    test('customShelfBookIds persists through copyWith', () {
      final profile = UserProfile(
        customShelfBookIds: ['book1', 'book2'],
      );

      final updated = profile.copyWith(
        displayName: 'New Name',
      );

      expect(updated.customShelfBookIds, ['book1', 'book2']);
    });

    test('customShelfBookIds defaults to empty list', () {
      final profile = UserProfile();

      expect(profile.customShelfBookIds, isEmpty);
    });

    test('saved card order gains the new cards at the end', () {
      final profile = UserProfile.fromJson({
        'profileCardsOrder': ['quick_stats', 'goal'],
      });

      expect(profile.profileCardsOrder.take(2), ['quick_stats', 'goal']);
      expect(profile.profileCardsOrder, contains('favorite_books'));
      expect(profile.profileCardsOrder, contains('library_summary'));
    });

    test('profileCardsOrder includes new cards by default', () {
      final profile = UserProfile();

      expect(profile.profileCardsOrder, contains('custom_shelf'));
      expect(profile.profileCardsOrder, contains('quote_of_day'));
      expect(profile.profileCardsOrder, contains('favorite_books'));
    });
  });
}

import '../models/goal_and_profile.dart';

/// Clave del widget que agrupa las tarjetas elegibles de Perfil. Se guarda
/// en `hiddenProfileCards` cuando el grupo entero está oculto, así que los
/// clientes antiguos la ignoran sin problema.
const String kProfileCardsWidgetId = 'profile_cards';

/// Traduce los datos del perfil (`profileCardsOrder`, `hiddenProfileCards`) a
/// los seis widgets de "Diseño del perfil" y de vuelta. No toca la interfaz,
/// para poder probarla sin widgets.
///
/// Se mantienen las dos listas de siempre para que la sincronización y las
/// copias de seguridad sigan siendo compatibles. Los widgets son:
/// Tarjetas de perfil (grupo), Meta anual, Calendario, Cita del día,
/// Estanterías y Libros favoritos.
abstract final class ProfileLayout {
  /// Tarjetas que el usuario elige en "Elige tus tarjetas". Se pintan juntas,
  /// en el sitio del grupo.
  static const List<String> cardGroupIds = [
    'quick_stats',
    'reading_now',
    'library_summary',
    'reading_identity',
    'custom_shelf',
  ];

  /// Widgets que se muestran, ocultan y reordenan en "Widgets y orden".
  static const List<String> widgetIds = [
    kProfileCardsWidgetId,
    'goal',
    'calendar',
    'quote_of_day',
    'shelves',
    'favorite_books',
  ];

  /// Las diez claves de `profileCardsOrder`: las cinco del grupo más los
  /// cinco widgets sueltos.
  static const List<String> allCardIds = [
    ...cardGroupIds,
    'goal',
    'calendar',
    'quote_of_day',
    'shelves',
    'favorite_books',
  ];

  /// Orden de fábrica de `profileCardsOrder`.
  static List<String> get defaultOrder => const UserProfile().profileCardsOrder;

  /// Orden de los widgets según `profileCardsOrder`. El grupo ocupa el sitio
  /// de su primera tarjeta. Las claves desconocidas se ignoran y los widgets
  /// que falten se añaden al final.
  static List<String> widgetOrder(List<String> cardsOrder) {
    final result = <String>[];
    for (final id in cardsOrder) {
      final widgetId = cardGroupIds.contains(id) ? kProfileCardsWidgetId : id;
      if (widgetIds.contains(widgetId) && !result.contains(widgetId)) {
        result.add(widgetId);
      }
    }
    for (final id in widgetIds) {
      if (!result.contains(id)) result.add(id);
    }
    return result;
  }

  /// Tarjetas del grupo en su orden relativo guardado, sin repetidas y con las
  /// que falten al final.
  static List<String> orderedGroupCards(List<String> cardsOrder) {
    final result = <String>[];
    for (final id in cardsOrder) {
      if (cardGroupIds.contains(id) && !result.contains(id)) result.add(id);
    }
    for (final id in cardGroupIds) {
      if (!result.contains(id)) result.add(id);
    }
    return result;
  }

  static bool isWidgetVisible(UserProfile profile, String widgetId) =>
      !profile.hiddenProfileCards.contains(widgetId);

  static bool isCardVisible(UserProfile profile, String cardId) =>
      !profile.hiddenProfileCards.contains(cardId);

  /// Tarjetas que Perfil pinta, en orden. Es lo que usan Perfil y la vista
  /// previa, para que ambas muestren lo mismo.
  static List<String> visibleCardIds(UserProfile profile) {
    final hidden = profile.hiddenProfileCards.toSet();
    final ids = <String>[];
    for (final widgetId in widgetOrder(profile.profileCardsOrder)) {
      if (hidden.contains(widgetId)) continue;
      if (widgetId == kProfileCardsWidgetId) {
        ids.addAll(
          orderedGroupCards(
            profile.profileCardsOrder,
          ).where((id) => !hidden.contains(id)),
        );
      } else {
        ids.add(widgetId);
      }
    }
    return ids;
  }

  /// Muestra u oculta un widget entero.
  static UserProfile setWidgetVisible(
    UserProfile profile,
    String widgetId,
    bool visible,
  ) => _withHidden(profile, widgetId, visible);

  /// Muestra u oculta una tarjeta del grupo, sin tocar el interruptor del
  /// widget "Tarjetas de perfil".
  static UserProfile setCardVisible(
    UserProfile profile,
    String cardId,
    bool visible,
  ) => _withHidden(profile, cardId, visible);

  static UserProfile _withHidden(
    UserProfile profile,
    String id,
    bool visible,
  ) {
    final hidden = profile.hiddenProfileCards.toList();
    hidden.remove(id);
    if (!visible) hidden.add(id);
    return profile.copyWith(hiddenProfileCards: hidden);
  }

  /// Mueve un widget de [oldIndex] a [newIndex], con la convención de
  /// `ReorderableListView` (el destino se cuenta antes de quitar el original).
  static UserProfile reorderWidgets(
    UserProfile profile,
    int oldIndex,
    int newIndex,
  ) {
    final widgets = widgetOrder(profile.profileCardsOrder);
    if (oldIndex < 0 || oldIndex >= widgets.length) return profile;
    var target = newIndex;
    if (target > oldIndex) target -= 1;
    target = target.clamp(0, widgets.length - 1);
    final moved = widgets.removeAt(oldIndex);
    widgets.insert(target, moved);
    return profile.copyWith(
      profileCardsOrder: _expand(widgets, profile.profileCardsOrder),
    );
  }

  static List<String> _expand(List<String> widgets, List<String> cardsOrder) {
    final group = orderedGroupCards(cardsOrder);
    return [
      for (final id in widgets)
        if (id == kProfileCardsWidgetId) ...group else id,
    ];
  }

  /// Orden, visibilidad y estilo de estantes de fábrica. No toca el nombre,
  /// la foto, la cita ni la estantería personalizada.
  static UserProfile resetToDefaults(UserProfile profile) => profile.copyWith(
    profileCardsOrder: defaultOrder,
    hiddenProfileCards: const [],
    profileShelfStyle: ProfileShelfStyle.standard,
  );
}

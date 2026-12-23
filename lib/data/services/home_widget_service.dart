import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../domain/use_cases/home_widgets_payload.dart';
import '../../l10n/generated/app_localizations.dart';
import '../repositories/readlog_repository.dart';

/// Envía los datos a los widgets de Android y recibe sus toques.
class HomeWidgetService {
  static const channel = MethodChannel('readlog/widgets');

  static String? _lastPayload;
  static ReadlogRepository? _repository;
  static Timer? _debounce;
  static Timer? _midnight;
  static _LifecycleObserver? _observer;

  /// Mantiene los widgets al día mientras la app está abierta.
  static void start(ReadlogRepository repository) {
    WidgetsFlutterBinding.ensureInitialized();
    _repository = repository;
    repository.addListener(() {
      _debounce?.cancel();
      _debounce = Timer(const Duration(seconds: 1), () {
        _debounce = null;
        unawaited(_push(repository));
      });
    });
    _observer ??= _LifecycleObserver();
    WidgetsBinding.instance.addObserver(_observer!);
    _scheduleMidnight(repository);
    unawaited(_push(repository));
  }

  /// Envía los datos aunque el JSON no haya cambiado (al volver a primer plano).
  static Future<void> refresh() async {
    final repository = _repository;
    if (repository == null) return;
    await _push(repository, force: true);
  }

  /// Envía ya un cambio pendiente (al pasar a segundo plano).
  static void flushPending() {
    final repository = _repository;
    if (repository == null || _debounce == null) return;
    _debounce!.cancel();
    _debounce = null;
    unawaited(_push(repository));
  }

  /// Envía a medianoche local, cuando cambian la racha y el calendario.
  static void _scheduleMidnight(ReadlogRepository repository) {
    _midnight?.cancel();
    final now = DateTime.now();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1);
    _midnight = Timer(
      nextMidnight.difference(now) + const Duration(seconds: 1),
      () {
        _lastPayload = null;
        unawaited(_push(repository, force: true));
        _scheduleMidnight(repository);
      },
    );
  }

  static Future<void> _push(
    ReadlogRepository repository, {
    bool force = false,
  }) async {
    try {
      final l10n = await AppLocalizations.delegate.load(
        Locale(repository.settings.localeCode),
      );
      final payload = jsonEncode(
        buildHomeWidgetsPayload(
          l10n: l10n,
          books: repository.books,
          shelves: repository.shelves,
          sessions: repository.sessions,
          quotes: repository.quotes,
          goals: repository.goals,
          profile: repository.profile,
        ),
      );
      if (!force && payload == _lastPayload) return;
      await channel.invokeMethod<void>('update', payload);
      _lastPayload = payload;
    } catch (error) {
      // Un fallo de los widgets no debe afectar a la app.
      debugPrint('Widgets: $error');
    }
  }

  /// Llama a [open] con la ruta del widget que abrió la app, ahora o después.
  static Future<void> listenForRoutes(ValueChanged<String> open) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    void openIfValid(Object? route) {
      if (route is String && isWidgetRoute(route)) open(route);
    }

    channel.setMethodCallHandler((call) async {
      if (call.method == 'openRoute') openIfValid(call.arguments);
    });
    try {
      openIfValid(await channel.invokeMethod<String>('consumeRoute'));
    } on MissingPluginException {
      // Pruebas sin el canal nativo.
    } on PlatformException catch (error) {
      debugPrint('Widgets: $error');
    }
  }

  /// Preferencias visuales compartidas por todos los widgets de Android.
  static Future<Map<String, Object?>> loadPrefs() async {
    const defaults = <String, Object?>{
      'opacity': 0.92,
      'theme': 'system',
      'cornerRadius': 20,
      'discreet': false,
      'compact': false,
      'shelfStyle': 'covers',
    };
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return defaults;
    }
    try {
      final raw = await channel.invokeMethod<String>('loadPrefs');
      if (raw == null || raw.isEmpty) return defaults;
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, Object?>) {
        return {...defaults, ...decoded};
      }
      if (decoded is Map) {
        return {...defaults, ...decoded.cast<String, Object?>()};
      }
    } catch (error) {
      debugPrint('Widgets loadPrefs: $error');
    }
    return defaults;
  }

  /// Guarda preferencias de widgets y redibuja todos los widgets activos.
  static Future<void> savePrefs(Map<String, Object?> prefs) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await channel.invokeMethod<void>('savePrefs', jsonEncode(prefs));
      await refresh();
    } catch (error) {
      debugPrint('Widgets savePrefs: $error');
    }
  }

  /// Abre el selector de libro del widget de temporizador (Android).
  static Future<bool> openTimerPicker() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      final opened = await channel.invokeMethod<bool>('openTimerPicker');
      return opened ?? false;
    } catch (error) {
      debugPrint('Widgets openTimerPicker: $error');
      return false;
    }
  }

  /// La actividad es pública: solo se aceptan rutas que usan los widgets.
  static bool isWidgetRoute(String route) =>
      route == '/library' ||
      route == '/stats' ||
      route == '/profile/goals' ||
      route == '/library/quotes' ||
      RegExp(r'^/book/[^/?#]+(\?timer=1)?$').hasMatch(route);
}

class _LifecycleObserver with WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(HomeWidgetService.refresh());
    } else if (state == AppLifecycleState.paused) {
      HomeWidgetService.flushPending();
    }
  }
}

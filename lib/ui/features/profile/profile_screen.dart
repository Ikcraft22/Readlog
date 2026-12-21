import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/constants/catalogs.dart';
import '../../../data/repositories/readlog_repository.dart';
import '../../../domain/models/book.dart';
import '../../../domain/models/goal_and_profile.dart';
import '../../../domain/models/shelf.dart';
import '../../../domain/use_cases/calendar_layout.dart';
import '../../../domain/use_cases/profile_layout.dart';
import '../../../l10n/context_localizations.dart';
import '../../../domain/use_cases/stats_calculator.dart';
import '../../core/widgets/book_cover_widget.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.repository});

  final ReadlogRepository repository;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.repository,
      builder: (context, _) {
        final repo = widget.repository;
        final profile = repo.profile;
        final inputs = profileCardInputs(repo);
        final stats = inputs.stats;
        final visibleCardIds = ProfileLayout.visibleCardIds(profile);

        return Scaffold(
          appBar: AppBar(
            title: Text(context.l10n.profile),
            actions: [
              IconButton(
                tooltip: context.l10n.editProfile,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) =>
                      ProfileEditorDialog(repository: repo, profile: profile),
                ),
              ),
              IconButton(
                tooltip: context.l10n.shareProfile,
                icon: const Icon(Icons.share_rounded),
                onPressed: () {
                  SharePlus.instance.share(
                    ShareParams(
                      text: context.l10n.profileShareMessage(
                        profile.displayName,
                        profile.username,
                        stats.finishedBooksCount,
                        stats.totalPagesRead,
                        stats.daysReadCount,
                      ),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: context.l10n.settings,
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => context.push('/settings'),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              // Encabezado del perfil
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 32,
                        backgroundImage:
                            (!kIsWeb &&
                                profile.avatarPath != null &&
                                File(profile.avatarPath!).existsSync())
                            ? FileImage(File(profile.avatarPath!))
                            : null,
                        child: (profile.avatarPath == null || kIsWeb)
                            ? Text(
                                profile.displayName.isEmpty
                                    ? 'R'
                                    : profile.displayName[0].toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile.displayName,
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              profile.username,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary,
                                  ),
                            ),
                            if (profile.bio.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                profile.bio,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              for (final cardId in visibleCardIds)
                ProfileCardView(
                  key: ValueKey('profile-card-view-$cardId'),
                  cardId: cardId,
                  repository: repo,
                  stats: stats,
                  primaryGoal: inputs.primaryGoal,
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Datos que comparten todas las tarjetas de Perfil: estadísticas y meta
/// principal. Se calculan una vez y se reparten a cada [ProfileCardView].
({ReadlogStatsSnapshot stats, ReadingGoal? primaryGoal}) profileCardInputs(
  ReadlogRepository repo,
) {
  final stats = StatsCalculator.compute(
    allBooks: repo.books,
    shelves: repo.shelves,
    sessions: repo.sessions,
    quotes: repo.quotes,
  );
  final pinnedGoals = repo.goals.where((g) => g.isPinnedToProfile).toList();
  final primaryGoal = pinnedGoals.isNotEmpty
      ? pinnedGoals.first
      : (repo.goals.isNotEmpty ? repo.goals.first : null);
  return (stats: stats, primaryGoal: primaryGoal);
}

/// Una tarjeta de Perfil ya construida. La usan Perfil y la vista previa de
/// "Diseño del perfil", así ambas pintan exactamente lo mismo.
class ProfileCardView extends StatefulWidget {
  const ProfileCardView({
    super.key,
    required this.cardId,
    required this.repository,
    required this.stats,
    required this.primaryGoal,
    this.shelfStyle,
    this.showEmptyPlaceholder = false,
  });

  final String cardId;
  final ReadlogRepository repository;
  final ReadlogStatsSnapshot stats;
  final ReadingGoal? primaryGoal;

  /// Estilo de estantes a usar en lugar del guardado en el perfil (para
  /// previsualizar una opción antes de elegirla).
  final ProfileShelfStyle? shelfStyle;

  /// En la vista previa, una tarjeta sin datos muestra un aviso en lugar de
  /// desaparecer, como hace en Perfil.
  final bool showEmptyPlaceholder;

  @override
  State<ProfileCardView> createState() => _ProfileCardViewState();
}

class _ProfileCardViewState extends State<ProfileCardView> {
  DateTime _calendarMonth = DateTime(DateTime.now().year, DateTime.now().month);

  Widget _emptyPreview(String title) {
    if (!widget.showEmptyPlaceholder) return const SizedBox.shrink();
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              context.l10n.profileDesignPreviewEmpty,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cardId = widget.cardId;
    final repo = widget.repository;
    final stats = widget.stats;
    final primaryGoal = widget.primaryGoal;
    switch (cardId) {
      case 'quick_stats':
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.l10n.summaryStatistics,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextButton(
                      onPressed: () => context.go('/stats'),
                      child: Text(context.l10n.view),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _MiniStat(
                      '${stats.totalBooksFiltered}',
                      context.l10n.booksReading,
                    ),
                    _MiniStat('${stats.daysReadCount}', context.l10n.daysRead),
                    _MiniStat(
                      '${stats.totalPagesRead}',
                      context.l10n.pagesRead,
                    ),
                  ],
                ),
                if (stats.totalBooksInLibrary != stats.totalBooksFiltered)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      context.l10n.libraryTotalWishlist(
                        stats.totalBooksInLibrary,
                      ),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
              ],
            ),
          ),
        );

      case 'goal':
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: primaryGoal == null
                ? ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.flag_outlined),
                    title: Text(context.l10n.createReadingGoal),
                    subtitle: Text(context.l10n.goalEmptyDescription),
                    trailing: FilledButton(
                      onPressed: () => context.push('/profile/goals'),
                      child: Text(context.l10n.createGoal),
                    ),
                  )
                : _GoalRingSummary(
                    goal: primaryGoal,
                    repo: repo,
                    onManageGoals: () => context.push('/profile/goals'),
                  ),
          ),
        );

      case 'calendar':
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: _MonthlyReadingCalendar(
              month: _calendarMonth,
              repo: repo,
              onChangeMonth: (delta) => setState(() {
                _calendarMonth = DateTime(
                  _calendarMonth.year,
                  _calendarMonth.month + delta,
                );
              }),
              onOpenSettings: () => context.push('/settings/calendar'),
            ),
          ),
        );

      case 'shelves':
        final shelfStyle = widget.shelfStyle ?? repo.profile.profileShelfStyle;
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.shelves,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                if (shelfStyle == ProfileShelfStyle.standard)
                  for (final s in repo.shelves)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        ReadlogCatalogs.shelfIcons[s.iconKey] ??
                            Icons.auto_stories,
                        color: Color(s.colorHex),
                      ),
                      title: Text(s.name),
                      trailing: Text('${repo.booksForShelf(s.id).length}'),
                      onTap: () => context.push('/library/shelf/${s.id}'),
                    )
                else
                  for (final s in repo.shelves)
                    _ProfileShelfRow(
                      shelf: s,
                      books: repo.booksForShelf(s.id),
                      style: shelfStyle,
                      onTap: () => context.push('/library/shelf/${s.id}'),
                    ),
              ],
            ),
          ),
        );

      case 'reading_now':
        final readingShelf = repo.shelfBySlug(ShelfSlug.reading);
        final readingBooks = readingShelf == null
            ? const <Book>[]
            : repo.booksForShelf(readingShelf.id);
        if (readingBooks.isEmpty) {
          return _emptyPreview(context.l10n.readingNow);
        }
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.readingNow,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                for (final b in readingBooks.take(3))
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: BookCoverThumbnail(book: b, width: 38, height: 56),
                    title: Text(b.title),
                    subtitle: Text(
                      context.l10n.completedPercent(b.progressPercent),
                    ),
                    onTap: () => context.push('/book/${b.id}'),
                  ),
              ],
            ),
          ),
        );

      case 'library_summary':
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.librarySummaryTitle,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 16,
                  runSpacing: 12,
                  children: [
                    _SummaryStat(
                      context.l10n.summaryTotalBooks,
                      '${stats.totalBooksFiltered}',
                    ),
                    _SummaryStat(
                      context.l10n.summaryFinishedBooks,
                      '${stats.finishedBooksCount}',
                    ),
                    _SummaryStat(
                      context.l10n.summaryTotalPages,
                      '${stats.totalPagesRead}',
                    ),
                    _SummaryStat(
                      context.l10n.summaryDaysRead,
                      '${stats.daysReadCount}',
                    ),
                    _SummaryStat(
                      context.l10n.summaryCurrentStreak,
                      '${stats.currentStreakDays}',
                    ),
                    _SummaryStat(
                      context.l10n.summaryBestStreak,
                      '${stats.bestStreakDays}',
                    ),
                  ],
                ),
              ],
            ),
          ),
        );

      case 'reading_identity':
        final hasData = stats.totalSessions > 0;
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.readingIdentityTitle,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                if (!hasData)
                  Text(
                    context.l10n.insufficientData,
                    style: Theme.of(context).textTheme.bodySmall,
                  )
                else ...[
                  _IdentityStat(
                    context.l10n.bestReadingDay,
                    _formatBestDay(stats.mostPagesInADay),
                  ),
                  const SizedBox(height: 8),
                  _IdentityStat(
                    context.l10n.averageSessionDuration,
                    _formatDuration(stats.totalMinutesRead / stats.totalSessions),
                  ),
                ],
              ],
            ),
          ),
        );

      case 'custom_shelf':
        final customBooks = [
          for (final id in repo.profile.customShelfBookIds)
            for (final b in repo.books)
              if (b.id == id && b.deletedAt == null) b,
        ];
        if (customBooks.isEmpty) {
          return _emptyPreview(context.l10n.customShelfTitle);
        }
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.customShelfTitle,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                for (final b in customBooks.take(3))
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: BookCoverThumbnail(book: b, width: 38, height: 56),
                    title: Text(b.title),
                    onTap: () => context.push('/book/${b.id}'),
                  ),
              ],
            ),
          ),
        );

      case 'quote_of_day':
        final quote = repo.profile.quoteOfTheDay;
        if (quote == null || quote.isEmpty) {
          return _emptyPreview(context.l10n.quoteOfTheDayTitle);
        }
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.quoteOfTheDayTitle,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  quote,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontStyle: FontStyle.italic,
                      ),
                ),
              ],
            ),
          ),
        );

      case 'favorite_books':
        final favorites = repo.books.where((b) => b.isFavorite).toList();
        if (favorites.isEmpty) {
          return _emptyPreview(context.l10n.favoriteBooksTitle);
        }
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.favoriteBooksTitle,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                for (final b in favorites.take(3))
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: BookCoverThumbnail(book: b, width: 38, height: 56),
                    title: Text(b.title),
                    onTap: () => context.push('/book/${b.id}'),
                  ),
              ],
            ),
          ),
        );

      default:
        return const SizedBox.shrink();
    }
  }

  String _formatBestDay(int pages) {
    if (pages == 0) return context.l10n.notApplicable;
    return context.l10n.pagesPerDay(pages);
  }

  String _formatDuration(double minutes) {
    if (minutes <= 0) return context.l10n.notApplicable;
    final hours = (minutes / 60).floor();
    final mins = (minutes % 60).floor();
    if (hours > 0) {
      return context.l10n.hoursMinutes(hours, mins);
    }
    return context.l10n.minutesOnly(mins);
  }
}

/// Un estante de Perfil en estilo miniestantería (portadas) o lomo.
class _ProfileShelfRow extends StatelessWidget {
  const _ProfileShelfRow({
    required this.shelf,
    required this.books,
    required this.style,
    required this.onTap,
  });

  final Shelf shelf;
  final List<Book> books;
  final ProfileShelfStyle style;
  final VoidCallback onTap;

  static const double _gap = 4;
  static const double _sidePadding = 8;

  @override
  Widget build(BuildContext context) {
    final isSpine = style == ProfileShelfStyle.spine;
    final itemWidth = isSpine ? 20.0 : 36.0;
    final itemHeight = isSpine ? 60.0 : 54.0;
    return InkWell(
      key: ValueKey('profile-shelf-${shelf.id}'),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  ReadlogCatalogs.shelfIcons[shelf.iconKey] ??
                      Icons.auto_stories,
                  size: 18,
                  color: Color(shelf.colorHex),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    shelf.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text('${books.length}'),
              ],
            ),
            const SizedBox(height: 6),
            ShelfLedgeBar(
              boardColorHex: shelf.shelfBoardColorHex,
              rowHeight: itemHeight + 4,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final room = constraints.maxWidth - _sidePadding * 2;
                  final fit = ((room + _gap) / (itemWidth + _gap)).floor();
                  final shown = books.take(fit.clamp(1, 12)).toList();
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: _sidePadding,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (final book in shown)
                          Padding(
                            padding: const EdgeInsets.only(right: _gap),
                            child: isSpine
                                ? BookSpineThumbnail(
                                    book: book,
                                    width: itemWidth,
                                    height: itemHeight,
                                  )
                                : BookCoverThumbnail(
                                    book: book,
                                    width: itemWidth,
                                    height: itemHeight,
                                  ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileEditorDialog extends StatefulWidget {
  const ProfileEditorDialog({
    super.key,
    required this.repository,
    required this.profile,
  });

  final ReadlogRepository repository;
  final UserProfile profile;

  @override
  State<ProfileEditorDialog> createState() => _ProfileEditorDialogState();
}

class _ProfileEditorDialogState extends State<ProfileEditorDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _usernameController;
  late final TextEditingController _bioController;
  Uint8List? _avatarBytes;
  String? _avatarExtension;
  bool _isSaving = false;
  bool _isPickingAvatar = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.displayName);
    _usernameController = TextEditingController(text: widget.profile.username);
    _bioController = TextEditingController(text: widget.profile.bio);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _selectAvatar() async {
    setState(() => _isPickingAvatar = true);
    try {
      final file = await FilePicker.pickFile(type: FileType.image);
      if (!mounted || file == null) return;
      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) {
        throw const FormatException(
          'El archivo seleccionado no contiene datos.',
        );
      }
      setState(() {
        _avatarBytes = bytes;
        _avatarExtension = file.extension == null
            ? '.img'
            : '.${file.extension}';
      });
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.profilePhotoError(error.toString())),
        ),
      );
    } on UnsupportedError catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.profilePhotoError(error.toString())),
        ),
      );
    } finally {
      if (mounted) setState(() => _isPickingAvatar = false);
    }
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    try {
      var avatarPath = widget.profile.avatarPath;
      if (_avatarBytes case final bytes?) {
        avatarPath = await widget.repository.coverService.persistProfileAvatar(
          bytes,
          extension: _avatarExtension ?? '.img',
        );
      }
      await widget.repository.updateProfile(
        widget.profile.copyWith(
          displayName: _nameController.text.trim(),
          username: _usernameController.text.trim(),
          bio: _bioController.text.trim(),
          avatarPath: avatarPath,
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.profileSaveError(error.toString())),
        ),
      );
    } on UnsupportedError catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.profileSaveError(error.toString())),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final avatarPath = widget.profile.avatarPath;
    ImageProvider? avatarImage;
    if (_avatarBytes case final bytes?) {
      avatarImage = MemoryImage(bytes);
    } else if (!kIsWeb && avatarPath != null && File(avatarPath).existsSync()) {
      avatarImage = FileImage(File(avatarPath));
    }

    return AlertDialog(
      title: Text(context.l10n.editProfile),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundImage: avatarImage,
                      child: avatarImage == null
                          ? Text(
                              _nameController.text.isEmpty
                                  ? 'R'
                                  : _nameController.text[0].toUpperCase(),
                              style: const TextStyle(fontSize: 26),
                            )
                          : null,
                    ),
                    TextButton.icon(
                      onPressed: _isPickingAvatar ? null : _selectAvatar,
                      icon: _isPickingAvatar
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.photo_outlined),
                      label: Text(context.l10n.changeProfilePhoto),
                    ),
                  ],
                ),
              ),
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: context.l10n.profileName,
                ),
              ),
              TextField(
                controller: _usernameController,
                decoration: InputDecoration(
                  labelText: context.l10n.profileUsername,
                ),
              ),
              TextField(
                controller: _bioController,
                minLines: 2,
                maxLines: 4,
                decoration: InputDecoration(labelText: context.l10n.profileBio),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                key: const ValueKey('profile-editor-open-design'),
                onPressed: () {
                  final router = GoRouter.of(context);
                  Navigator.of(context).pop();
                  router.push('/settings/profile-design');
                },
                icon: const Icon(Icons.dashboard_customize_outlined),
                label: Text(context.l10n.settingsProfileDesign),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _save,
          child: _isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(context.l10n.save),
        ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat(this.value, this.label);

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _GoalRingSummary extends StatelessWidget {
  const _GoalRingSummary({
    required this.goal,
    required this.repo,
    required this.onManageGoals,
  });

  final ReadingGoal goal;
  final ReadlogRepository repo;
  final VoidCallback onManageGoals;

  @override
  Widget build(BuildContext context) {
    final current = StatsCalculator.computeGoalProgress(
      goal: goal,
      books: repo.books,
      shelves: repo.shelves,
      sessions: repo.sessions,
    );
    final fraction = goal.targetAmount <= 0
        ? 0.0
        : (current / goal.targetAmount).clamp(0.0, 1.0);
    final ringColor = Color(goal.ringColorHex);
    final now = DateTime.now();
    final daysUntilStart = goal.startDate.difference(now).inDays;

    return InkWell(
      onTap: onManageGoals,
      borderRadius: BorderRadius.circular(12),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            height: 72,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: fraction,
                  strokeWidth: 8,
                  color: ringColor,
                  backgroundColor: ringColor.withValues(alpha: 0.18),
                ),
                Center(
                  child: Text(
                    '${(fraction * 100).round()}%',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  goal.title?.isNotEmpty == true
                      ? goal.title!
                      : context.l10n.goalYear(goal.startDate.year),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.goalCurrentProgress(
                    current,
                    goal.targetAmount,
                    goal.metric.label.toLowerCase(),
                  ),
                ),
                if (daysUntilStart > 0)
                  Text(
                    context.l10n.goalStartsInDays(daysUntilStart),
                    style: Theme.of(context).textTheme.bodySmall,
                  )
                else
                  Text(
                    context.l10n.goalUntilDate(
                      DateFormat('dd/MM/yyyy').format(goal.endDate),
                    ),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}

class _MonthlyReadingCalendar extends StatelessWidget {
  const _MonthlyReadingCalendar({
    required this.month,
    required this.repo,
    required this.onChangeMonth,
    required this.onOpenSettings,
  });

  final DateTime month;
  final ReadlogRepository repo;
  final ValueChanged<int> onChangeMonth;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final settings = repo.settings;
    final dates = CalendarMonthLayout.monthCells(
      year: month.year,
      month: month.month,
      firstDayOfWeek: settings.calendarFirstDayOfWeek,
      showAdjacentDays: settings.calendarShowAdjacentDays,
    );
    final booksById = {for (final b in repo.books) b.id: b};
    final dayBooks = <DateTime, Book>{};

    for (final s in repo.sessions) {
      final local = s.startedAt.toLocal();
      final b = booksById[s.bookId];
      if (b != null) {
        dayBooks[DateTime(local.year, local.month, local.day)] = b;
      }
    }
    for (final b in repo.books) {
      if (b.finishedAt != null) {
        final local = b.finishedAt!.toLocal();
        dayBooks.putIfAbsent(
          DateTime(local.year, local.month, local.day),
          () => b,
        );
      }
    }

    final booksWithSessions = {for (final s in repo.sessions) s.bookId};

    final weekdayHeaders =
        CalendarMonthLayout.weekdays(settings.calendarFirstDayOfWeek).map(
          (weekday) =>
              DateFormat.E('es')
                  .format(DateTime(2024, 1, weekday))
                  .substring(0, 1)
                  .toUpperCase(),
        );

    final monthLabel = DateFormat.yMMMM('es').format(month);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              context.l10n.readingCalendar,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Row(
              children: [
                IconButton(
                  key: const ValueKey('calendar-options'),
                  tooltip: context.l10n.calendarOptions,
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.tune),
                  onPressed: onOpenSettings,
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => onChangeMonth(-1),
                ),
                Text(
                  '${monthLabel[0].toUpperCase()}${monthLabel.substring(1)}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => onChangeMonth(1),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            for (final w in weekdayHeaders)
              Expanded(
                child: Center(
                  child: Text(w, style: Theme.of(context).textTheme.bodySmall),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
            childAspectRatio: 0.85,
          ),
          itemCount: dates.length,
          itemBuilder: (context, idx) {
            final date = dates[idx];
            if (date == null) return const SizedBox.shrink();
            final isCurrentMonth =
                date.year == month.year && date.month == month.month;
            final activeBook =
                dayBooks[DateTime(date.year, date.month, date.day)];
            return Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: activeBook != null
                    ? Theme.of(context).colorScheme.primary
                          .withValues(alpha: isCurrentMonth ? 0.16 : 0.08)
                    : Theme.of(context).colorScheme.surfaceContainerHighest
                          .withValues(alpha: isCurrentMonth ? 0.35 : 0.16),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (activeBook != null)
                    Opacity(
                      opacity: 0.85,
                      child: BookCoverThumbnail(
                        book: activeBook,
                        width: 34,
                        height: 46,
                      ),
                    ),
                  Positioned(
                    top: 2,
                    left: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: activeBook != null
                            ? Colors.black54
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '${date.day}',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: activeBook != null
                              ? Colors.white
                              : (isCurrentMonth
                                    ? null
                                    : Theme.of(context).colorScheme.onSurface
                                          .withValues(alpha: 0.45)),
                        ),
                      ),
                    ),
                  ),
                  if (CalendarMonthLayout.drawsTimeline(
                    mode: settings.calendarTimelineLines,
                    hasBook: activeBook != null,
                    bookHasSessions:
                        activeBook != null &&
                        booksWithSessions.contains(activeBook.id),
                  ))
                    Positioned(
                      left: 4,
                      right: 4,
                      bottom: 3,
                      child: Container(
                        key: ValueKey(
                          'calendar-timeline-${date.toIso8601String()}',
                        ),
                        height: 1,
                        color: Theme.of(context).colorScheme.primary.withValues(
                          alpha: activeBook == null ? 0.22 : 0.72,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _IdentityStat extends StatelessWidget {
  const _IdentityStat(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }
}

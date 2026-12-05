import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/demo_state.dart';
import '../../data/mock_repository.dart';
import '../../shared/theme.dart';
import '../../shared/widgets.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({
    super.key,
    required this.route,
    required this.state,
    required this.preview,
  });
  final String route;
  final DemoState state;
  final bool preview;
  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  String get route => widget.route;
  DemoState get state => widget.state;
  late String query = state.search;
  bool failPayment = false;

  int get index {
    if (route.endsWith('/algebra') && route.startsWith('/market/product')) {
      return 1;
    }
    if (route.endsWith('/differential')) return 2;
    if (route == '/market/free-note') return 3;
    return state.noteIndex;
  }

  StudyNote get note => state.data.notes[index];

  @override
  Widget build(BuildContext context) {
    if (route == '/market') return discover();
    if (route.contains('/browse') ||
        route.contains('/topic/') ||
        route == '/market/search') {
      return browse();
    }
    if (route == '/market/empty') {
      return StatusPage(
        title: 'Marketplace',
        heading: 'No notes found',
        description: 'Try a different search or clear your filters.',
        icon: const Icon(Icons.search, size: 42, color: orange),
        action: AppActions(
          'Clear filters',
          () {
            state.update(() => state.search = '');
            replace(context, '/market/browse');
          },
          secondary: 'Back to Marketplace',
          onSecondary: () => startAt(context, '/market'),
        ),
      );
    }
    if (route == '/market/library' || route == '/market/library-empty') {
      return library();
    }
    if (route == '/market/checkout') return checkout();
    if (route == '/market/payment-error') {
      return StatusPage(
        title: 'Checkout',
        heading: 'Payment didn’t go through',
        description: 'Check the details and retry the sample payment.',
        icon: const Icon(Icons.credit_card, size: 40, color: orange),
        action: AppActions(
          'Try payment again',
          () => replace(context, '/market/checkout'),
          secondary: 'Back to note details',
          onSecondary: () => replace(context, '/market/product'),
        ),
      );
    }
    if (route == '/market/purchased') {
      return StatusPage(
        title: 'Your Notes',
        heading: 'You’re all set!',
        description: '${note.title} is in My Notes.',
        icon: const Icon(Icons.check_circle_outline, size: 44, color: orange),
        action: AppActions(
          'Open Notes',
          () => replace(context, '/market/reader'),
          secondary: 'My Notes',
          onSecondary: () => replace(context, '/market/library'),
        ),
      );
    }
    if (route.startsWith('/market/reader')) return reader();
    if (route == '/market/share') {
      return AppPage(
        title: 'Share notes',
        center: true,
        children: [
          Intro(
            note.title,
            'Share this note by copying its title.',
            center: true,
          ),
          AppButton('Copy title', () {
            Clipboard.setData(ClipboardData(text: note.title));
            replace(context, '/market/product/copied');
          }, icon: Icons.copy),
        ],
      );
    }
    return product();
  }

  Widget discover() => AppPage(
    header: const Brand(),
    tab: 3,
    trailing: IconButton(
      tooltip: 'Upload notes',
      onPressed: () => open(context, '/seller/upload'),
      icon: const Icon(Icons.cloud_upload_outlined),
    ),
    children: [
      const SizedBox(height: 18),
      const Intro(
        'Marketplace',
        'Discover, share and get high-quality math notes.',
      ),
      TextField(
        decoration: const InputDecoration(
          hintText: 'Search notes, summaries, …',
          prefixIcon: Icon(Icons.search),
        ),
        onSubmitted: (value) {
          state.update(() => state.search = value.trim());
          open(context, '/market/search');
        },
      ),
      const SizedBox(height: 16),
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 130,
          mainAxisExtent: 90,
          crossAxisSpacing: 8,
        ),
        itemCount: state.data.categories.length,
        itemBuilder: (context, i) {
          final category = state.data.categories[i];
          return Panel(
            tint: true,
            onTap: () {
              state.update(() => state.topic = category);
              open(
                context,
                i == 0
                    ? '/market/topic/calculus'
                    : i == 1
                    ? '/market/topic/algebra'
                    : '/market/topic/other',
              );
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  [
                    Icons.functions,
                    Icons.calculate_outlined,
                    Icons.category_outlined,
                    Icons.bar_chart,
                    Icons.device_hub,
                    Icons.apps,
                  ][i],
                  color: orange,
                ),
                Flexible(child: Text(category, textAlign: TextAlign.center)),
              ],
            ),
          );
        },
      ),
      AppRow('Browse all notes', onTap: () => open(context, '/market/browse')),
      AppRow(
        'My Notes',
        icon: const Art('bookmark', height: 24),
        onTap: () => open(
          context,
          state.library.isEmpty ? '/market/library-empty' : '/market/library',
        ),
      ),
      AppRow('My listings', onTap: () => open(context, '/seller/listings')),
    ],
  );

  Widget browse() {
    const filters = ['All', 'Notes', 'Summaries', 'Exams'];
    final filter = filters.firstWhere(
      (item) => route.endsWith('/${item.toLowerCase()}'),
      orElse: () => 'All',
    );
    final topic = route.endsWith('/calculus')
        ? 'Calculus'
        : route.endsWith('/algebra')
        ? 'Algebra'
        : state.topic;
    final notes = state.data.notes;
    final matches = List.generate(notes.length, (i) => i).where((i) {
      final note = notes[i];
      return (filter == 'All' || note.kind == filter) &&
          (!route.contains('/topic/') ||
              topic == 'More' ||
              note.topic == topic) &&
          (route != '/market/search' ||
              note.title.toLowerCase().contains(query.toLowerCase()) ||
              note.topic.toLowerCase().contains(query.toLowerCase()));
    }).toList();
    return AppPage(
      title: route.contains('/topic/') ? topic : 'Marketplace',
      children: [
        if (route == '/market/search')
          AppField(
            'Search notes',
            initialValue: query,
            onChanged: (text) => setState(() => query = text),
          ),
        Wrap(
          spacing: 7,
          children: filters
              .map(
                (item) => ChoiceChip(
                  label: Text(item),
                  selected: item == filter,
                  onSelected: (_) {
                    final next = item == 'All'
                        ? '/market/browse'
                        : '/market/browse/${item.toLowerCase()}';
                    if (next != route) replace(context, next);
                  },
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 14),
        if (matches.isEmpty) ...[
          const Intro(
            'No notes found',
            'Try another search or clear the current filters.',
          ),
          AppButton('Clear filters', () {
            state.update(() => state.search = '');
            replace(context, '/market/browse');
          }),
        ],
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: matches.length,
          itemBuilder: (context, i) {
            final id = matches[i];
            final note = notes[id];
            return AppRow(
              note.title,
              detail:
                  'PDF · ${note.pages} pages · ${note.priceLabel} · ★ ${note.rating}',
              icon: const Icon(
                Icons.description_outlined,
                color: orange,
                size: 32,
              ),
              onTap: () {
                state.update(() => state.noteIndex = id);
                open(
                  context,
                  id == 1
                      ? '/market/product/algebra'
                      : id == 2
                      ? '/market/product/differential'
                      : id == 3
                      ? '/market/free-note'
                      : '/market/product',
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget product() {
    final owned = state.library.contains(index);
    return AppPage(
      title: 'Note details',
      trailing: Row(
        children: [
          IconButton(
            tooltip: 'Share note',
            onPressed: () {
              state.update(() => state.noteIndex = index);
              open(context, '/market/share');
            },
            icon: const Icon(Icons.ios_share),
          ),
          IconButton(
            tooltip: 'Favorite',
            onPressed: () => state.update(() {
              if (!state.favorites.add(index)) state.favorites.remove(index);
            }),
            icon: Icon(
              state.favorites.contains(index)
                  ? Icons.favorite
                  : Icons.favorite_border,
            ),
          ),
        ],
      ),
      action: AppActions(
        owned
            ? 'Open Notes'
            : note.price == 0
            ? 'Get free notes'
            : 'Buy for ${note.priceLabel}',
        () {
          state.update(() => state.noteIndex = index);
          if (owned) {
            open(context, '/market/reader');
          } else if (note.price == 0) {
            state.obtain(index);
            open(context, '/market/purchased');
          } else {
            open(context, '/market/checkout');
          }
        },
        secondary: 'Preview',
        onSecondary: () {
          state.update(() => state.noteIndex = index);
          open(context, '/market/reader');
        },
      ),
      children: [
        cover(note),
        const SizedBox(height: 20),
        Intro(note.title, 'by ${note.author} · ★ ${note.rating}'),
        AppRow(
          'PDF',
          detail: '${note.pages} pages · ${note.topic}',
          icon: const Icon(Icons.description_outlined),
        ),
        if (route.endsWith('/copied')) const AppRow('Copied to clipboard'),
      ],
    );
  }

  Widget cover(StudyNote note) => Center(
    child: Container(
      width: 188,
      height: 210,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [peach, brightOrange],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.menu_book, color: orange, size: 36),
          const SizedBox(height: 12),
          Flexible(
            child: Text(
              note.title,
              textAlign: TextAlign.center,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: ink),
            ),
          ),
        ],
      ),
    ),
  );

  Widget checkout() => AppPage(
    title: 'Checkout',
    action: AppButton('Confirm Purchase', () {
      if (failPayment) {
        replace(context, '/market/payment-error');
        return;
      }
      state.obtain(index);
      replace(context, '/market/purchased');
    }),
    children: [
      cover(note),
      const SizedBox(height: 12),
      const Intro('Order summary', 'Review the note before the demo purchase.'),
      AppRow(note.title, detail: note.priceLabel),
      const AppRow(
        'Payment method',
        detail: 'Sample card',
        icon: Icon(Icons.credit_card),
      ),
      SwitchListTile(
        title: const Text('Try failed payment'),
        value: failPayment,
        onChanged: (value) => setState(() => failPayment = value),
      ),
    ],
  );

  Widget reader() {
    final next = route.endsWith('/next');
    return AppPage(
      title: 'Your Notes',
      action: AppActions(
        next ? 'Done' : 'Next',
        () {
          if (next) {
            Navigator.pop(context);
          } else {
            replace(context, '/market/reader/next');
          }
        },
        secondary: next ? 'Previous' : 'Close',
        onSecondary: () {
          if (next) {
            replace(context, '/market/reader');
          } else {
            Navigator.pop(context);
          }
        },
      ),
      children: [
        Intro(note.title, next ? 'Preview 2 of 2' : 'Preview 1 of 2'),
        AppRow(
          next ? 'Worked example' : 'Key ideas',
          detail: next
              ? 'Apply the rule carefully. Check the final answer.'
              : 'Review the rule, then follow the example.',
        ),
        Equation(next ? 'x³ / 3 + C' : '∫ x² dx'),
      ],
    );
  }

  Widget library() {
    if (route == '/market/library-empty' ||
        state.library.isEmpty && !widget.preview) {
      return StatusPage(
        title: 'My Notes',
        heading: 'Your library is empty',
        description: 'Notes you get in the marketplace will appear here.',
        icon: const Icon(Icons.library_books_outlined, size: 42, color: orange),
        action: AppButton(
          'Browse Marketplace',
          () => startAt(context, '/market'),
        ),
      );
    }
    final items = state.library.isEmpty ? [0, 3] : state.library.toList();
    return AppPage(
      title: 'My Notes',
      action: AppButton(
        'Browse Marketplace',
        () => startAt(context, '/market'),
      ),
      children: [
        const Intro(
          'Your study library',
          'Open notes you acquired for free or purchased in the demo.',
        ),
        for (final i in items)
          AppRow(
            state.data.notes[i].title,
            detail:
                '${state.data.notes[i].pages} pages · ${state.data.notes[i].price == 0 ? 'Free' : 'Purchased'}',
            onTap: () {
              state.update(() => state.noteIndex = i);
              open(context, '/market/reader');
            },
          ),
      ],
    );
  }
}

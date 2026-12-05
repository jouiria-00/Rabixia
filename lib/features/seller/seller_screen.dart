import 'dart:async';
import 'package:flutter/material.dart';
import '../../data/demo_state.dart';
import '../../data/mock_repository.dart';
import '../../shared/theme.dart';
import '../../shared/widgets.dart';

class SellerScreen extends StatefulWidget {
  const SellerScreen({
    super.key,
    required this.route,
    required this.state,
    required this.preview,
  });
  final String route;
  final DemoState state;
  final bool preview;
  @override
  State<SellerScreen> createState() => _SellerScreenState();
}

class _SellerScreenState extends State<SellerScreen> {
  final form = GlobalKey<FormState>();
  Timer? timer;
  bool failUpload = false;
  bool get editing => route == '/seller/edit';
  DemoState get state => widget.state;
  String get route => widget.route;
  late String title = editing ? listing.title : state.uploadTitle;
  late String description = state.uploadDescription;
  late String category = editing ? listing.topic : state.uploadCategory;
  late int price = editing ? listing.price : state.uploadPrice;
  late bool paid = route != '/seller/upload/free' && price > 0;
  StudyNote get listing =>
      state.listings[state.listingIndex.clamp(0, state.listings.length - 1)];

  @override
  void initState() {
    super.initState();
    if (route == '/seller/uploading' && !widget.preview) {
      timer = Timer(const Duration(milliseconds: 900), () {
        if (!mounted) return;
        state.update(() {
          state.listings.add(
            StudyNote(
              state.uploadTitle,
              state.uploadCategory,
              'Notes',
              12,
              state.uploadPrice,
              'New',
              author: state.name,
            ),
          );
          state.uploadTitle = '';
          state.uploadDescription = '';
          state.pdfSelected = false;
        });
        replace(context, '/seller/uploaded');
      });
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (route == '/seller/listings') return listings();
    if (route == '/seller/remove') {
      return StatusPage(
        title: 'Remove listing',
        heading: 'Remove this listing?',
        description: 'It will stop appearing in your demo listings.',
        icon: const Icon(Icons.delete_outline, color: orange, size: 41),
        action: AppActions(
          'Remove listing',
          () {
            if (state.listings.isNotEmpty) {
              state.update(() => state.listings.removeAt(state.listingIndex));
            }
            startAt(context, '/seller/listings');
          },
          secondary: 'Keep listing',
          onSecondary: () => Navigator.pop(context),
        ),
      );
    }
    if (route == '/seller/uploaded') {
      return StatusPage(
        title: 'Upload Notes',
        heading: 'Your notes are live!',
        description: 'Your listing now appears in My Listings.',
        icon: const Icon(Icons.check_circle_outline, size: 40, color: orange),
        action: AppActions(
          'My listings',
          () => replace(context, '/seller/listings'),
          secondary: 'Back to Marketplace',
          onSecondary: () => startAt(context, '/market'),
        ),
      );
    }
    if (route == '/seller/upload-error') {
      return StatusPage(
        title: 'Upload Notes',
        heading: 'Couldn’t upload your PDF',
        description: 'Try again. Your draft details are still here.',
        icon: const Icon(Icons.cloud_upload_outlined, size: 40, color: orange),
        action: AppActions(
          'Retry upload',
          () => replace(context, '/seller/uploading'),
          secondary: 'Choose a different file',
          onSecondary: () => replace(context, '/seller/upload'),
        ),
      );
    }
    if (route == '/seller/uploading') {
      return StatusPage(
        title: 'Upload Notes',
        heading: 'Uploading…',
        description: state.uploadTitle.isEmpty
            ? 'Preparing your sample PDF.'
            : state.uploadTitle,
        icon: const Icon(Icons.cloud_upload_outlined, size: 40, color: orange),
        busy: true,
        action: AppButton('Cancel upload', () {
          timer?.cancel();
          replace(context, '/seller/upload');
        }),
      );
    }
    if (editing && state.listings.isEmpty) return listings();
    return editor();
  }

  Widget listings() => AppPage(
    title: 'My listings',
    action: AppButton('Upload a note', () => open(context, '/seller/upload')),
    children: [
      const Intro(
        'Manage your notes',
        'View your published notes and make changes.',
        icon: Icon(Icons.description_outlined),
      ),
      if (state.listings.isEmpty)
        const AppRow(
          'No listings yet',
          detail: 'Use Upload a note to make one.',
        ),
      ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: state.listings.length,
        itemBuilder: (context, i) {
          final item = state.listings[i];
          return AppRow(
            item.title,
            detail: 'Published · ${item.priceLabel}',
            onTap: () {
              state.update(() => state.listingIndex = i);
              open(context, '/seller/edit');
            },
          );
        },
      ),
    ],
  );

  Widget editor() {
    final hasFile =
        state.pdfSelected ||
        (widget.preview &&
            (route.endsWith('/ready') || route.endsWith('/free')));
    return AppPage(
      title: editing ? 'Edit listing' : 'Upload Notes',
      action: AppActions(
        editing ? 'Save changes' : 'Upload',
        () {
          if (!(form.currentState?.validate() ?? false)) return;
          if (!editing && !state.pdfSelected) {
            message(context, 'Choose a PDF first.');
            return;
          }
          if (editing) {
            state.update(
              () => state.listings[state.listingIndex] = StudyNote(
                title.trim(),
                category,
                listing.kind,
                listing.pages,
                paid ? price : 0,
                listing.rating,
                author: listing.author,
              ),
            );
            Navigator.pop(context);
            return;
          }
          state.update(() {
            state.uploadTitle = title.trim();
            state.uploadDescription = description.trim();
            state.uploadCategory = category;
            state.uploadPrice = paid ? price : 0;
          });
          replace(
            context,
            failUpload ? '/seller/upload-error' : '/seller/uploading',
          );
        },
        secondary: editing ? 'Remove listing' : null,
        onSecondary: () => open(context, '/seller/remove'),
      ),
      children: [
        if (editing)
          const Intro(
            'Update your notes',
            'Change how the PDF appears in the marketplace.',
            icon: Icon(Icons.edit_outlined),
          ),
        if (!editing)
          Panel(
            tint: true,
            onTap: chooseFile,
            child: Column(
              children: [
                const Icon(
                  Icons.cloud_upload_outlined,
                  color: orange,
                  size: 34,
                ),
                const SizedBox(height: 10),
                Text(
                  hasFile
                      ? 'algebra-final-summary.pdf'
                      : 'Tap to choose your PDF',
                ),
                Text(
                  hasFile ? 'PDF · Ready to upload' : 'Browse files',
                  style: const TextStyle(color: orange),
                ),
              ],
            ),
          ),
        Form(
          key: form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppField(
                'Title',
                initialValue: title,
                hint: 'Algebra – Final Summary',
                validator: requiredField,
                onChanged: (value) => title = value,
              ),
              AppField(
                'Description',
                initialValue: description,
                lines: 2,
                onChanged: (value) => description = value,
              ),
              AppRow('Category', detail: category, onTap: chooseCategory),
              if (route == '/seller/upload/category')
                ...state.data.categories
                    .take(4)
                    .map(
                      (item) => AppRow(
                        item,
                        onTap: () => setState(() => category = item),
                      ),
                    ),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Free'),
                    selected: !paid,
                    onSelected: (_) => setState(() => paid = false),
                  ),
                  ChoiceChip(
                    label: const Text('Paid'),
                    selected: paid,
                    onSelected: (_) => setState(() => paid = true),
                  ),
                ],
              ),
              if (paid)
                AppField(
                  'Price (EGP)',
                  initialValue: price.toString(),
                  keyboard: TextInputType.number,
                  validator: (value) => (int.tryParse(value ?? '') ?? 0) <= 0
                      ? 'Enter a positive whole-number price'
                      : null,
                  onChanged: (value) => price = int.tryParse(value) ?? 0,
                ),
            ],
          ),
        ),
        if (!editing)
          SwitchListTile(
            title: const Text('Try failed upload'),
            value: failUpload,
            onChanged: (value) => setState(() => failUpload = value),
          ),
      ],
    );
  }

  Future<void> chooseCategory() async {
    final chosen = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: state.data.categories
              .take(5)
              .map(
                (item) => ListTile(
                  title: Text(item),
                  onTap: () => Navigator.pop(context, item),
                ),
              )
              .toList(),
        ),
      ),
    );
    if (chosen != null && mounted) setState(() => category = chosen);
  }

  Future<void> chooseFile() async {
    final file = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(title: Text('Choose a sample file')),
            ListTile(
              title: const Text('algebra-final-summary.pdf'),
              onTap: () => Navigator.pop(context, 'pdf'),
            ),
            ListTile(
              title: const Text('photo.jpg'),
              onTap: () => Navigator.pop(context, 'image'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || file == null) return;
    if (file != 'pdf') {
      message(context, 'Choose a PDF file.');
      return;
    }
    state.update(() => state.pdfSelected = true);
  }
}

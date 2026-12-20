import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/app_colors.dart';
import '../models/recipe.dart';
import '../services/cookbook_service.dart';

/// How the Saved recipes list is ordered.
enum CookbookSort { newest, quickest, easiest }

String sortLabel(CookbookSort sort) {
  switch (sort) {
    case CookbookSort.newest:
      return 'Newest saved';
    case CookbookSort.quickest:
      return 'Shortest cooking time';
    case CookbookSort.easiest:
      return 'Easiest first';
  }
}

const _sheetShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
);

Widget _sheetTitle(String text) => Text(
  text,
  style: GoogleFonts.poppins(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.forest,
  ),
);

// ------------------------------------------------------------ name dialog

/// Create / rename dialog. [onSubmit] returns an error message to show,
/// or null when it worked (the dialog then closes).
Future<void> showCollectionNameDialog(
    BuildContext context, {
      required String title,
      required String buttonLabel,
      String initialName = '',
      required String? Function(String name) onSubmit,
    }) {
  return showDialog<void>(
    context: context,
    builder: (_) => _NameDialog(
      title: title,
      buttonLabel: buttonLabel,
      initialName: initialName,
      onSubmit: onSubmit,
    ),
  );
}

class _NameDialog extends StatefulWidget {
  final String title;
  final String buttonLabel;
  final String initialName;
  final String? Function(String name) onSubmit;

  const _NameDialog({
    required this.title,
    required this.buttonLabel,
    required this.initialName,
    required this.onSubmit,
  });

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final TextEditingController _controller =
  TextEditingController(text: widget.initialName);
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final error = widget.onSubmit(_controller.text);
    if (error == null) {
      Navigator.pop(context);
    } else {
      setState(() => _error = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.cream,
      title: _sheetTitle(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 30,
        textCapitalization: TextCapitalization.sentences,
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          hintText: 'e.g. Healthy',
          errorText: _error,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _submit,
          child: Text(widget.buttonLabel),
        ),
      ],
    );
  }
}

// ----------------------------------------------------------- manage sheet

Future<void> showManageCollectionsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.cream,
    isScrollControlled: true,
    shape: _sheetShape,
    builder: (sheetContext) => SafeArea(
      child: ListenableBuilder(
        listenable: CookbookService.collections,
        builder: (ctx, _) {
          final cols = CookbookService.collections.value;
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sheetTitle('Manage collections'),
                const SizedBox(height: 8),
                if (cols.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      'No collections yet. Tap the + button to create one.',
                      style: GoogleFonts.inter(
                          fontSize: 14, color: AppColors.textBody),
                    ),
                  )
                else
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        for (final c in cols)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              c.name,
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textDark,
                              ),
                            ),
                            subtitle: Text(c.countLabel),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: 'Rename',
                                  icon: const Icon(Icons.edit_outlined,
                                      color: AppColors.forest),
                                  onPressed: () => showCollectionNameDialog(
                                    ctx,
                                    title: 'Rename collection',
                                    buttonLabel: 'Save',
                                    initialName: c.name,
                                    onSubmit: (name) => CookbookService
                                        .renameCollection(c.id, name),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Delete',
                                  icon: const Icon(Icons.delete_outline,
                                      color: AppColors.error),
                                  onPressed: () => _confirmDelete(ctx, c.id,
                                      c.name),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    ),
  );
}

Future<void> _confirmDelete(BuildContext context, String id, String name) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.cream,
      title: _sheetTitle('Delete "$name"?'),
      content: const Text('The recipes stay saved in your Cookbook.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Delete',
              style: TextStyle(color: AppColors.error)),
        ),
      ],
    ),
  );
  if (ok == true) CookbookService.deleteCollection(id);
}

// -------------------------------------------------------------- sort sheet

/// Returns the chosen sort, or null if the sheet was dismissed.
Future<CookbookSort?> showSortSheet(BuildContext context, CookbookSort current) {
  return showModalBottomSheet<CookbookSort>(
    context: context,
    backgroundColor: AppColors.cream,
    shape: _sheetShape,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sheetTitle('Sort saved recipes'),
            const SizedBox(height: 8),
            for (final s in CookbookSort.values)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(sortLabel(s)),
                trailing: s == current
                    ? const Icon(Icons.check_rounded, color: AppColors.forest)
                    : null,
                onTap: () => Navigator.pop(sheetContext, s),
              ),
          ],
        ),
      ),
    ),
  );
}

// ------------------------------------------------- add-to-collections sheet

/// Tick the collections this recipe should be in.
Future<void> showAddToCollectionsSheet(BuildContext context, Recipe recipe) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.cream,
    isScrollControlled: true,
    shape: _sheetShape,
    builder: (sheetContext) => SafeArea(
      child: ListenableBuilder(
        listenable: CookbookService.collections,
        builder: (ctx, _) {
          final cols = CookbookService.collections.value;
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sheetTitle('Add to collections'),
                const SizedBox(height: 4),
                Text(
                  recipe.title,
                  style: GoogleFonts.inter(
                      fontSize: 13, color: AppColors.textBody),
                ),
                const SizedBox(height: 8),
                if (cols.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      'You have no collections yet. Tap the + button on the Cookbook page to create one.',
                      style: GoogleFonts.inter(
                          fontSize: 14, color: AppColors.textBody),
                    ),
                  )
                else
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        for (final c in cols)
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            activeColor: AppColors.forest,
                            controlAffinity: ListTileControlAffinity.leading,
                            title: Text(c.name),
                            subtitle: Text(c.countLabel),
                            value:
                            CookbookService.isInCollection(c.id, recipe),
                            onChanged: (_) => CookbookService
                                .toggleInCollection(c.id, recipe),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    ),
  );
}
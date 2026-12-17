import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/app_top_bar.dart';

/// One internal note about a customer.
class CustomerNote {
  const CustomerNote({
    required this.text,
    required this.author,
    required this.time,
  });

  final String text;
  final String author;
  final String time;
}

/// Guide screen: ملاحظات العميل — every note written about the customer,
/// who wrote it and when, so the next person finds the whole story.
class CustomerNotesScreen extends StatefulWidget {
  const CustomerNotesScreen({required this.customerName, super.key});

  final String customerName;

  @override
  State<CustomerNotesScreen> createState() => _CustomerNotesScreenState();
}

class _CustomerNotesScreenState extends State<CustomerNotesScreen> {
  final TextEditingController _note = TextEditingController();

  final List<CustomerNote> _notes = <CustomerNote>[
    const CustomerNote(
      text: 'بتفضل الدور العالي، وميزانيتها لحد 3 مليون.',
      author: 'سلمى ناصر',
      time: 'امبارح 2:15 م',
    ),
    const CustomerNote(
      text: 'عايزة تشوف وحدة تانية قبل ما تقرر.',
      author: 'عمر حسن',
      time: 'النهارده 10:20 ص',
    ),
    const CustomerNote(
      text: 'اتصلت ومردتش، هحاول تاني بعد الضهر.',
      author: 'عمر حسن',
      time: 'النهارده 12:40 م',
    ),
  ];

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _add() {
    final String text = _note.text.trim();
    if (text.isEmpty) {
      return;
    }
    setState(() {
      _notes.insert(
        0,
        CustomerNote(text: text, author: 'أنت', time: 'النهارده دلوقتي'),
      );
      _note.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.customerNotes,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppTopBar(
              title: '${AppStrings.notesTitle} · ${widget.customerName}',
              leadingIcon: Icons.chevron_left_rounded,
              onLeading: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.sm,
                  AppSpacing.page,
                  AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      AppStrings.notesBody,
                      style: AppTypography.caption.copyWith(fontSize: 11),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (_notes.isEmpty)
                      const AppEmptyState(
                        icon: Icons.sticky_note_2_outlined,
                        title: AppStrings.notesEmptyTitle,
                        body: AppStrings.notesEmptyBody,
                      )
                    else
                      for (final CustomerNote note in _notes)
                        _NoteCard(note: note),
                    const SizedBox(height: AppSpacing.sm),
                    AppTextField(
                      label: AppStrings.notesAdd,
                      controller: _note,
                      hint: AppStrings.notesHint,
                      maxLines: 3,
                      height: 78,
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppPrimaryButton(
                      label: AppStrings.notesSave,
                      icon: Icons.add_rounded,
                      onPressed: _note.text.trim().isEmpty ? null : _add,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.note});

  final CustomerNote note;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: AppCard(
        color: AppColors.sandChip,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              note.text,
              style: AppTypography.captionStrong.copyWith(
                fontSize: 12,
                color: AppColors.sandText,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: <Widget>[
                Text(
                  note.author,
                  style: AppTypography.caption.copyWith(
                    fontSize: 10,
                    color: AppColors.sandText,
                  ),
                ),
                const Spacer(),
                Text(
                  note.time,
                  style: AppTypography.caption.copyWith(
                    fontSize: 10,
                    color: AppColors.sandText,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

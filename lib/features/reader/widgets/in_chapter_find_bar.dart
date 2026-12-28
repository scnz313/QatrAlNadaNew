import 'package:material_ui/material_ui.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/app_typography.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/arabic_text_utils.dart';
import '../../../core/widgets/agy_primitives.dart';

/// Floating Antigravity-minimal search bar for jumping across matches inside
/// the currently open chapter.
class InChapterFindBar extends StatelessWidget {
  final TextEditingController controller;
  final AppStrings strings;
  final bool useArabicNumerals;
  final String query;
  final int currentMatchIndex; // 0-based
  final int totalMatches;
  final ValueChanged<String> onChanged;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onClose;

  const InChapterFindBar({
    super.key,
    required this.controller,
    required this.strings,
    required this.useArabicNumerals,
    required this.query,
    required this.currentMatchIndex,
    required this.totalMatches,
    required this.onChanged,
    required this.onPrevious,
    required this.onNext,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final hasQuery = query.trim().isNotEmpty;
    final countLabel = !hasQuery
        ? ''
        : totalMatches == 0
            ? strings.noMatchesInChapter
            : '${ArabicTextUtils.formatNumber(currentMatchIndex + 1, useArabicIndic: useArabicNumerals)}/${ArabicTextUtils.formatNumber(totalMatches, useArabicIndic: useArabicNumerals)}';

    return Container(
      decoration: BoxDecoration(
        color: p.canvas,
        border: Border(
          bottom: BorderSide(color: p.divider, width: 0.75),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Row(
            children: [
              AgyCircleButton(
                icon: Icons.close_rounded,
                tooltip: strings.close,
                size: 36,
                onPressed: onClose,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: controller,
                  autofocus: true,
                  textInputAction: TextInputAction.search,
                  autocorrect: false,
                  onChanged: onChanged,
                  onSubmitted: (_) {
                    if (totalMatches > 0) onNext();
                  },
                  style: TextStyle(
                    fontFamily: AppTypography.uiFont,
                    fontSize: 13.5,
                    color: p.ink,
                  ),
                  decoration: InputDecoration(
                    hintText: strings.findInChapterHint,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      size: 17,
                      color: p.inkMuted,
                    ),
                    suffixIcon: hasQuery
                        ? Padding(
                            padding: const EdgeInsetsDirectional.only(end: 10),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  countLabel,
                                  style: TextStyle(
                                    fontFamily: AppTypography.uiFont,
                                    fontSize: 11.5,
                                    color: totalMatches == 0
                                        ? p.dotOrange
                                        : p.inkMuted,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          )
                        : null,
                    suffixIconConstraints: const BoxConstraints(
                      minWidth: 0,
                      minHeight: 0,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              AgyCircleButton(
                icon: Icons.keyboard_arrow_up_rounded,
                tooltip: strings.previousMatch,
                size: 34,
                iconColor: totalMatches > 0 ? p.ink : p.inkSubtle,
                onPressed: totalMatches > 0 ? onPrevious : () {},
              ),
              const SizedBox(width: 4),
              AgyCircleButton(
                icon: Icons.keyboard_arrow_down_rounded,
                tooltip: strings.nextMatch,
                size: 34,
                iconColor: totalMatches > 0 ? p.ink : p.inkSubtle,
                onPressed: totalMatches > 0 ? onNext : () {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}

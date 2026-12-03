import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/localization/app_translations.dart';

class WindowsPageNavBar extends StatelessWidget {
  final bool canGoBack;
  final bool canGoForward;
  final bool isHome;
  final String currentTitle;
  final String? previousTitle;
  final String? nextTitle;
  final String homeLabel;
  final VoidCallback onBack;
  final VoidCallback onForward;
  final VoidCallback onHome;

  const WindowsPageNavBar({
    super.key,
    required this.canGoBack,
    required this.canGoForward,
    required this.isHome,
    required this.currentTitle,
    this.previousTitle,
    this.nextTitle,
    required this.homeLabel,
    required this.onBack,
    required this.onForward,
    required this.onHome,
  });

  static String titleForIndex(
    int index, {
    bool isStudent = false,
    String langCode = AppTranslations.marathi,
  }) {
    return AppTranslations.menuTitle(index, langCode, isStudent: isStudent);
  }

  @override
  Widget build(BuildContext context) {
    final backTooltip = canGoBack
        ? (previousTitle != null
              ? context.trParams('nav_back_to_tooltip', {'title': previousTitle!})
              : context.tr('nav_back_tooltip'))
        : context.tr('nav_at_home_tooltip');

    final forwardTooltip = canGoForward
        ? (nextTitle != null
              ? context.trParams('nav_forward_to_tooltip', {'title': nextTitle!})
              : context.tr('nav_forward_tooltip'))
        : context.tr('nav_no_forward_tooltip');

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 520;
        final isUltraCompact = constraints.maxWidth < 380;

        return Container(
          height: 46,
          padding: EdgeInsets.symmetric(horizontal: isCompact ? 8 : 16),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              Tooltip(
                message: backTooltip,
                child: Material(
                  color: canGoBack
                      ? const Color(0xFFEEF2FF)
                      : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    key: const Key('windows_back_button'),
                    onTap: canGoBack ? onBack : null,
                    borderRadius: BorderRadius.circular(8),
                    hoverColor: const Color(0xFFE0E7FF),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isCompact ? 8 : 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: canGoBack
                              ? const Color(0xFFC7D2FE)
                              : AppColors.border,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.arrow_back_rounded,
                            size: 17,
                            color: canGoBack
                                ? AppColors.primary
                                : AppColors.textMuted,
                          ),
                          if (!isUltraCompact) ...[
                            const SizedBox(width: 6),
                            Text(
                              context.tr('nav_back'),
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: canGoBack
                                    ? AppColors.primary
                                    : AppColors.textMuted,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Tooltip(
                message: forwardTooltip,
                child: Material(
                  color: canGoForward
                      ? const Color(0xFFF8FAFC)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    key: const Key('windows_forward_button'),
                    onTap: canGoForward ? onForward : null,
                    borderRadius: BorderRadius.circular(8),
                    hoverColor: const Color(0xFFE2E8F0),
                    child: Container(
                      width: 32,
                      height: 30,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: canGoForward
                              ? AppColors.border
                              : Colors.transparent,
                        ),
                      ),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        size: 16,
                        color: canGoForward
                            ? AppColors.textPrimary
                            : AppColors.borderDark,
                      ),
                    ),
                  ),
                ),
              ),
              if (!isHome) ...[
                const SizedBox(width: 6),
                Tooltip(
                  message: homeLabel,
                  child: Material(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8),
                    child: InkWell(
                      key: const Key('windows_home_button'),
                      onTap: onHome,
                      borderRadius: BorderRadius.circular(8),
                      hoverColor: const Color(0xFFE2E8F0),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: isCompact ? 8 : 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.home_outlined,
                              size: 16,
                              color: AppColors.textSecondary,
                            ),
                            if (!isCompact) ...[
                              const SizedBox(width: 5),
                              Text(
                                homeLabel,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 8),
              Container(width: 1, height: 20, color: AppColors.border),
              const SizedBox(width: 8),
              Expanded(
                child: Row(
                  children: [
                    if (!isCompact && canGoBack && previousTitle != null) ...[
                      Flexible(
                        child: Text(
                          previousTitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6),
                        child: Icon(
                          Icons.chevron_right_rounded,
                          size: 16,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                    Flexible(
                      flex: 2,
                      child: Text(
                        currentTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import '../../services/language/app_language.dart';
import '../../services/settings/text_size_controller.dart';
import '../../services/settings/theme_controller.dart';
import '../../theme/app_theme.dart';
import '../../widgets/day_night_toggle.dart';
import '../../widgets/underwater_background.dart';
import '../history/history_screen.dart';
import '../about/about_screen.dart';
import '../safety/food_safety_screen.dart';

/// One row in the bottom-sheet picker (used for Language).
class _Choice {
  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onSelect;

  const _Choice({
    required this.label,
    required this.selected,
    required this.onSelect,
    required this.icon,
  });
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _showSheet(BuildContext context, String title, List<_Choice> choices) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final pal = sheetContext.pal;
        return SafeArea(
          child: Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: pal.surface,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                  child: Text(
                    title,
                    style: TextStyle(
                      color: pal.text,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                for (final c in choices)
                  ListTile(
                    leading: c.icon == null
                        ? null
                        : Icon(c.icon, color: pal.link),
                    title: Text(
                      c.label,
                      style: TextStyle(
                        color: pal.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    trailing: c.selected
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.accent,
                          )
                        : null,
                    onTap: () {
                      c.onSelect();
                      Navigator.pop(sheetContext);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _pickLanguage(BuildContext context) {
    final language = AppLanguageScope.of(context);
    _showSheet(context, context.tr('lang_choose'), [
      for (final l in AppLang.values)
        _Choice(
          label: AppLanguage.nativeName(l),
          selected: language.lang == l,
          onSelect: () => language.set(l),
          icon: null,
        ),
    ]);
  }

  void _setDark(bool dark) {
    ThemeController.instance.set(dark ? ThemeMode.dark : ThemeMode.light);
  }

  void _showAbout(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AboutScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Space for the floating nav bar (main Scaffold uses extendBody)
    final bottomReserved = MediaQuery.paddingOf(context).bottom;
    final language = AppLanguageScope.of(context);

    return UnderwaterBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            context.tr('settings_title'),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        body: ListenableBuilder(
          listenable: Listenable.merge([
            ThemeController.instance,
            TextSizeController.instance,
          ]),
          builder: (context, _) {
            final isDark = ThemeController.instance.isDark;
            return ListView(
              padding: EdgeInsets.fromLTRB(20, 12, 20, bottomReserved + 20),
              children: [
                _sectionLabel(context.tr('sec_general')),
                _tile(
                  context,
                  Icons.language_rounded,
                  context.tr('set_language'),
                  AppLanguage.nativeName(language.lang),
                  onTap: () => _pickLanguage(context),
                ),
                _tile(
                  context,
                  isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                  context.tr('set_theme'),
                  context.tr(isDark ? 'theme_dark' : 'theme_light'),
                  // The whole row toggles too, not just the switch
                  onTap: () => _setDark(!isDark),
                  trailing: DayNightToggle(isDark: isDark, onChanged: _setDark),
                ),
                _textSizeCard(context),
                const SizedBox(height: 20),
                _sectionLabel(context.tr('sec_data')),
                _tile(
                  context,
                  Icons.history_rounded,
                  context.tr('set_history'),
                  context.tr('set_history_sub'),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const HistoryScreen()),
                  ),
                ),
                const SizedBox(height: 20),
                _sectionLabel(context.pick('Safety', 'Kaligtasan')),
                _tile(
                  context,
                  Icons.health_and_safety_rounded,
                  context.pick(
                    'Food safety & cautions',
                    'Kaligtasan sa pagkain',
                  ),
                  context.pick(
                    'Handling, cooking and who should be careful',
                    'Paghawak, pagluluto at sino ang dapat mag-ingat',
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const FoodSafetyScreen()),
                  ),
                ),
                const SizedBox(height: 20),
                _sectionLabel(context.tr('sec_about')),
                _tile(
                  context,
                  Icons.info_outline_rounded,
                  context.tr('set_about'),
                  context.tr('set_about_sub'),
                  onTap: () => _showAbout(context),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Text size: a slider from 90% to 130%. The whole app changes at once.
  Widget _textSizeCard(BuildContext context) {
    final pal = context.pal;
    final size = TextSizeController.instance;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
      decoration: BoxDecoration(
        color: pal.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: pal.link.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.text_fields_rounded,
                  color: pal.link,
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.pick('Text size', 'Laki ng text'),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: pal.text,
                      ),
                    ),
                    Text(
                      context.pick(
                        'Make the text easier to read',
                        'Gawing mas madaling basahin ang text',
                      ),
                      style: TextStyle(fontSize: 12, color: pal.muted),
                    ),
                  ],
                ),
              ),
              Text(
                size.label,
                style: TextStyle(fontWeight: FontWeight.w700, color: pal.link),
              ),
            ],
          ),
          Row(
            children: [
              Text('A', style: TextStyle(fontSize: 13, color: pal.muted)),
              Expanded(
                child: Slider(
                  value: size.scale,
                  min: TextSizeController.min,
                  max: TextSizeController.max,
                  divisions: TextSizeController.steps,
                  label: size.label,
                  activeColor: AppColors.accent,
                  onChanged: (v) => size.set(v),
                ),
              ),
              Text('A', style: TextStyle(fontSize: 22, color: pal.muted)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white.withValues(alpha: 0.9),
          letterSpacing: 0.6,
        ),
      ),
    );
  }

  Widget _tile(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle, {
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    final pal = context.pal;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: pal.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: pal.link.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: pal.link, size: 20),
        ),
        title: Text(
          title,
          style: TextStyle(fontWeight: FontWeight.w600, color: pal.text),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(fontSize: 12, color: pal.muted),
        ),
        trailing:
            trailing ??
            Icon(Icons.chevron_right_rounded, size: 20, color: pal.muted),
        onTap: onTap ?? () {},
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../services/language/app_language.dart';
import '../../theme/app_theme.dart';
import '../../widgets/underwater_background.dart';
import '../history/history_screen.dart';
import '../about/about_screen.dart';
import '../safety/food_safety_screen.dart';
import 'appearance_screen.dart';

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

  void _open(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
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
        body: ListView(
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
              Icons.palette_rounded,
              context.pick('Appearance', 'Hitsura'),
              context.pick(
                'Theme, background and text size',
                'Tema, background at laki ng text',
              ),
              onTap: () => _open(context, const AppearanceScreen()),
            ),
            const SizedBox(height: 20),
            _sectionLabel(context.tr('sec_data')),
            _tile(
              context,
              Icons.history_rounded,
              context.tr('set_history'),
              context.tr('set_history_sub'),
              onTap: () => _open(context, const HistoryScreen()),
            ),
            const SizedBox(height: 10),
            _sectionLabel(context.pick('Safety', 'Kaligtasan')),
            _tile(
              context,
              Icons.health_and_safety_rounded,
              context.pick('Food safety & cautions', 'Kaligtasan sa pagkain'),
              context.pick(
                'Handling, cooking and who should be careful',
                'Paghawak, pagluluto at sino ang dapat mag-ingat',
              ),
              onTap: () => _open(context, const FoodSafetyScreen()),
            ),
            const SizedBox(height: 10),
            _sectionLabel(context.tr('sec_about')),
            _tile(
              context,
              Icons.info_outline_rounded,
              context.tr('set_about'),
              context.tr('set_about_sub'),
              onTap: () => _open(context, const AboutScreen()),
            ),
          ],
        ),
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
    required VoidCallback onTap,
  }) {
    final pal = context.pal;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: pal.surface.withValues(alpha: 0.92),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 4,
          ),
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
          trailing: Icon(
            Icons.chevron_right_rounded,
            size: 20,
            color: pal.muted,
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../services/language/app_language.dart';
import '../../services/settings/background_controller.dart';
import '../../services/settings/settings_controller.dart';
import '../../theme/app_theme.dart';
import '../../widgets/day_night_toggle.dart';
import '../../widgets/underwater_background.dart';

/// Choices are previewed live and only saved when Apply is pressed.
class AppearanceScreen extends StatefulWidget {
  const AppearanceScreen({super.key});

  @override
  State<AppearanceScreen> createState() => _AppearanceScreenState();
}

class _AppearanceScreenState extends State<AppearanceScreen> {
  bool _dark = ThemeController.instance.isDark;
  WaterColor _color = BackgroundController.instance.color;
  WaterMotion _motion = BackgroundController.instance.motion;
  double _size = TextSizeController.instance.scale;

  bool get _changed =>
      _dark != ThemeController.instance.isDark ||
      _color != BackgroundController.instance.color ||
      _motion != BackgroundController.instance.motion ||
      (_size - TextSizeController.instance.scale).abs() > 0.01;

  Future<void> _apply() async {
    await Future.wait([
      ThemeController.instance.set(_dark ? ThemeMode.dark : ThemeMode.light),
      BackgroundController.instance.setColor(_color),
      BackgroundController.instance.setMotion(_motion),
      TextSizeController.instance.set(_size),
    ]);
    if (!mounted) return;
    Navigator.pop(context); // go back to Settings
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;

    return UnderwaterBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            context.pick('Appearance', 'Hitsura'),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          foregroundColor: Colors.white,
        ),
        body: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
            children: [
              Material(
                color: pal.surface,
                borderRadius: BorderRadius.circular(24),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: _label(context.tr('set_theme'))),
                          DayNightToggle(
                            isDark: _dark,
                            onChanged: (v) => setState(() => _dark = v),
                          ),
                        ],
                      ),
                      const Divider(height: 28),

                      // Color and animation on the left, live preview beside them
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 6,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _label(context.pick('Color', 'Kulay')),
                                _colors(),
                                const SizedBox(height: 18),
                                _label(context.pick('Animation', 'Animasyon')),
                                _motions(),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 5,
                            child: SizedBox(height: 320, child: _preview()),
                          ),
                        ],
                      ),
                      const Divider(height: 28),

                      _label(
                        '${context.pick('Text size', 'Laki ng text')}: '
                        '${(_size * 100).round()}%',
                      ),
                      Slider(
                        value: _size,
                        min: TextSizeController.min,
                        max: TextSizeController.max,
                        divisions: TextSizeController.steps,
                        activeColor: AppColors.accent,
                        onChanged: (v) => setState(() => _size = v),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: _changed ? _apply : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: pal.surface.withValues(alpha: 0.5),
                  minimumSize: const Size.fromHeight(52),
                ),
                child: Text(context.pick('Apply', 'Ilapat')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      text,
      style: TextStyle(color: context.pal.text, fontWeight: FontWeight.w700),
    ),
  );

  Widget _preview() {
    final phone = MediaQueryData.fromView(View.of(context)).textScaler.scale(1);
    final factor = (phone * _size).clamp(0.6, 1.6).toDouble();

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Theme(
        data: _dark ? AppTheme.dark : AppTheme.light,
        child: UnderwaterBackground(
          fishCount: 4,
          bubbleCount: 8,
          color: _color,
          motion: _motion,
          child: MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(factor)),
            child: Builder(
              builder: (context) => Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: context.pal.surface.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.set_meal_rounded, color: context.pal.link),
                        const SizedBox(height: 8),
                        Text(
                          'Bangus',
                          style: TextStyle(
                            color: context.pal.text,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          context.pick(
                            'This is how your text will look.',
                            'Ganito ang itsura ng text mo.',
                          ),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: context.pal.muted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _colors() {
    final base = _dark ? AppPalette.dark : AppPalette.light;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final c in WaterColor.values)
          Semantics(
            button: true,
            selected: _color == c,
            label: context.pick(c.en, c.tl),
            child: GestureDetector(
              onTap: () => setState(() => _color = c),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors:
                        c.colors ??
                        [base.waterTop, base.waterMid, base.waterBottom],
                  ),
                  border: Border.all(
                    color: _color == c ? AppColors.accent : Colors.transparent,
                    width: 3,
                  ),
                ),
                child: _color == c
                    ? const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 18,
                      )
                    : null,
              ),
            ),
          ),
      ],
    );
  }

  Widget _motions() {
    final pal = context.pal;
    return Wrap(
      spacing: 8,
      children: [
        for (final m in WaterMotion.values)
          ChoiceChip(
            label: Text(context.pick(m.en, m.tl)),
            selected: _motion == m,
            showCheckmark: false,
            selectedColor: AppColors.accent,
            backgroundColor: pal.surface,
            labelStyle: TextStyle(
              color: _motion == m ? Colors.white : pal.text,
              fontSize: 12,
            ),
            onSelected: (_) => setState(() => _motion = m),
          ),
      ],
    );
  }
}

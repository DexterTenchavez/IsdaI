import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'glass.dart';

/// Bottom bar: Home | Recipes | [big Scan button] | Live | Settings
///
/// Page indexes stay the same as before (0 Home, 1 Scan, 2 Live, 3 Settings),
/// so MainNavigationWrapper and HomeScreen keep working. Recipes is not a tab:
/// it opens its own screen through [onRecipes].
class AppNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback onRecipes;

  const AppNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.onRecipes,
  });

  /// Flutter has no official "which navigation mode?" API, so we read the
  /// system bottom inset instead:
  ///   - 3-button bar (Back / Home / Recents): about 48dp
  ///   - gesture pill: about 16-24dp
  ///   - no inset (older Android, not edge-to-edge): 0
  static const double _threeButtonInset = 32;
  static const double _barHeight = 68;

  /// Home, Recipes, Scan (middle), Live, Settings.
  static const int _slotCount = 5;

  /// The big scan button. It sits fully inside the bar.
  static const double _scanSize = 56;

  /// Page index -> position in the bar (the Scan button is not in the lens).
  static const Map<int, int> _slotOfPage = {0: 0, 2: 3, 3: 4};

  // Icon colors. In light mode the bar sits on bright blue water, so the
  // icons need to be dark enough to read on the white glass.
  static Color unselectedColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? context.pal.muted : const Color(0xFF3B4A63);
  }

  static Color selectedColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? context.pal.link : AppColors.primary;
  }

  @override
  Widget build(BuildContext context) {
    final view = MediaQuery.viewPaddingOf(context);
    final threeButton = view.bottom >= _threeButtonInset;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bottomGap = threeButton
        ? view.bottom + 10
        : math.max(view.bottom + 6, 18.0);

    final leftGap = 20.0 + view.left;
    final rightGap = 20.0 + view.right;

    final pal = context.pal;

    // Extra solid layer so the icons don't blur into the water behind.
    final readableFill = isDark
        ? Colors.transparent
        : Colors.white.withValues(alpha: 0.62);

    final lensSlot = _slotOfPage[currentIndex]; // null on the Scan page

    return Padding(
      padding: EdgeInsets.fromLTRB(leftGap, 0, rightGap, bottomGap),
      child: LiquidGlass(
        height: _barHeight,
        radius: 34,
        tint: pal.navGlass,
        blur: 16,
        // A bit more solid in 3-button mode so it doesn't blur into the buttons
        opacity: threeButton ? 1.3 : 1.0,
        child: DecoratedBox(
          decoration: BoxDecoration(color: readableFill),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final slotW = constraints.maxWidth / _slotCount;
              const inset = 4.0;

              return Stack(
                children: [
                  // Liquid "lens" that slides (with a little overshoot) to the
                  // selected item.
                  if (lensSlot != null)
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 520),
                      curve: Curves.easeOutBack,
                      left: lensSlot * slotW + inset,
                      top: 7,
                      width: slotW - inset * 2,
                      height: _barHeight - 14,
                      child: const _LensPill(),
                    ),
                  Row(
                    children: [
                      _slot(
                        child: _icon(context, Icons.home_rounded, 0),
                        onTap: () => onTap(0),
                        label: 'Home',
                      ),
                      _slot(
                        // Recipes opens its own screen, so it is never
                        // "selected" in the bar.
                        child: _icon(
                          context,
                          Icons.restaurant_menu_rounded,
                          -1,
                        ),
                        onTap: onRecipes,
                        label: 'Recipes',
                      ),
                      // Big scan button, inside the bar.
                      Expanded(
                        child: Center(
                          child: _ScanButton(onTap: () => onTap(1)),
                        ),
                      ),
                      _slot(
                        child: _LiveIcon(selected: currentIndex == 2),
                        onTap: () => onTap(2),
                        label: 'Live detection',
                      ),
                      _slot(
                        child: _icon(context, Icons.settings_rounded, 3),
                        onTap: () => onTap(3),
                        label: 'Settings',
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _slot({
    required Widget child,
    required VoidCallback onTap,
    required String label,
  }) {
    return Expanded(
      child: Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Center(child: child),
        ),
      ),
    );
  }

  Widget _icon(BuildContext context, IconData icon, int index) {
    final selected = currentIndex == index;
    final off = unselectedColor(context);
    final on = selectedColor(context);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: selected ? 1 : 0),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutBack,
      builder: (context, t, _) => Transform.scale(
        scale: 1 + 0.12 * t,
        child: Icon(
          icon,
          size: 26,
          color: Color.lerp(off, on, t.clamp(0.0, 1.0)),
        ),
      ),
    );
  }
}

/// The big round orange Scan button (scan icon, not a camera icon).
class _ScanButton extends StatelessWidget {
  final VoidCallback onTap;
  const _ScanButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Scan',
      child: Container(
        width: AppNavBar._scanSize,
        height: AppNavBar._scanSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF4DD0E1), Color(0xFF00ACC1), Color(0xFF00838F)],
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.9),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00ACC1).withValues(alpha: 0.5),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: const Center(
              child: Icon(
                Icons.center_focus_strong_rounded,
                color: Colors.white,
                size: 30,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The glass bubble behind the selected icon.
class _LensPill extends StatelessWidget {
  const _LensPill();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const r = 26.0;

    // Light mode: a soft blue bubble (white on white would be invisible).
    final top = isDark
        ? Colors.white.withValues(alpha: 0.22)
        : AppColors.primary.withValues(alpha: 0.20);
    final bottom = isDark
        ? Colors.white.withValues(alpha: 0.06)
        : AppColors.primary.withValues(alpha: 0.08);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(r),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [top, bottom],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.30 : 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const CustomPaint(foregroundPainter: LiquidRimPainter(radius: r)),
    );
  }
}

/// Live item with a video-camera icon + pulsing "LIVE" badge.
class _LiveIcon extends StatefulWidget {
  final bool selected;
  const _LiveIcon({required this.selected});

  @override
  State<_LiveIcon> createState() => _LiveIconState();
}

class _LiveIconState extends State<_LiveIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.selected
        ? AppNavBar.selectedColor(context)
        : AppNavBar.unselectedColor(context);

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        AnimatedScale(
          scale: widget.selected ? 1.12 : 1,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutBack,
          child: Icon(Icons.videocam_rounded, size: 26, color: color),
        ),
        Positioned(
          top: -6,
          right: -14,
          child: AnimatedBuilder(
            animation: _pulse,
            builder: (context, _) {
              final glow = 4 + (_pulse.value * 6);
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: AppColors.danger,
                  borderRadius: BorderRadius.circular(5),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.danger.withValues(alpha: 0.6),
                      blurRadius: glow,
                      spreadRadius: 0.5,
                    ),
                  ],
                ),
                child: const Text(
                  'LIVE',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 7,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.4,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

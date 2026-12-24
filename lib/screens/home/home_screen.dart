import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../data/fish_species_data.dart';
import '../../services/language/app_language.dart';
import '../../theme/app_theme.dart';
import '../../widgets/coach_tour.dart';
import '../../widgets/glass.dart';
import '../../widgets/underwater_background.dart';
import '../history/history_screen.dart';
import '../info/fish_info_screen.dart';
import '../recipes/recipe_recommendation_screen.dart';
import '../info/fish_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  /// Switches tabs in MainNavigationWrapper:
  /// 0 = home, 1 = camera, 2 = live scan, 3 = settings.
  final ValueChanged<int> onNavigate;

  const HomeScreen({super.key, required this.onNavigate});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final PageController _tipsController = PageController();
  Timer? _autoSlide;
  int _tipPage = 0;

  /// Drives the LIVE badge glow.
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  // Targets for the first-time tour.
  final GlobalKey _scanKey = GlobalKey();
  final GlobalKey _slidesKey = GlobalKey();
  final GlobalKey _liveKey = GlobalKey();
  final GlobalKey _infoKey = GlobalKey();
  final GlobalKey _historyKey = GlobalKey();

  final List<_Tip> _tips = const [
    _Tip(Icons.visibility_rounded, 'guide1_title', 'guide1_desc'),
    _Tip(Icons.bolt_rounded, 'guide2_title', 'guide2_desc'),
    _Tip(Icons.wifi_off_rounded, 'guide3_title', 'guide3_desc'),
    _Tip(Icons.set_meal_rounded, 'guide4_title', 'guide4_desc'),
    _Tip(Icons.videocam_rounded, 'guide5_title', 'guide5_desc'),
    _Tip(Icons.restaurant_menu_rounded, 'guide6_title', 'guide6_desc'),
  ];

  @override
  void initState() {
    super.initState();
    _autoSlide = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!_tipsController.hasClients) return;
      _tipsController.animateToPage(
        (_tipPage + 1) % _tips.length,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    });

    // First-time tour (shows only once).
    WidgetsBinding.instance.addPostFrameCallback((_) => _startTour());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Respect the system "remove animations" setting.
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse.stop();
    } else if (!_pulse.isAnimating) {
      _pulse.repeat();
    }
  }

  @override
  void dispose() {
    CoachTour.dismiss(owner: this);
    _autoSlide?.cancel();
    _tipsController.dispose();
    _pulse.dispose();
    super.dispose();
  }

  void _startTour() {
    if (!mounted) return;
    CoachTour.showOnce(
      context,
      owner: this,
      id: 'home',
      steps: [
        const CoachStep(
          titleKey: 'tour_home_welcome_t',
          bodyKey: 'tour_home_welcome_b',
        ),
        CoachStep(
          target: _scanKey,
          titleKey: 'tour_home_scan_t',
          bodyKey: 'tour_home_scan_b',
        ),
        CoachStep(
          target: _slidesKey,
          titleKey: 'tour_home_slides_t',
          bodyKey: 'tour_home_slides_b',
        ),
        CoachStep(
          target: _liveKey,
          titleKey: 'tour_home_live_t',
          bodyKey: 'tour_home_live_b',
        ),
        CoachStep(
          target: _infoKey,
          titleKey: 'tour_home_info_t',
          bodyKey: 'tour_home_info_b',
        ),
        CoachStep(
          target: _historyKey,
          titleKey: 'tour_home_history_t',
          bodyKey: 'tour_home_history_b',
        ),
        const CoachStep(
          titleKey: 'tour_home_nav_t',
          bodyKey: 'tour_home_nav_b',
        ),
      ],
    );
  }

  void _open(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    // The main Scaffold uses extendBody, so padding.bottom here equals the
    // floating nav bar's height (including the system navigation inset).
    final bottomReserved = MediaQuery.paddingOf(context).bottom;

    final actions = <_Action>[
      _Action(
        icon: Icons.document_scanner_rounded,
        label: context.tr('act_scan'),
        hint: context.tr('act_scan_hint'),
        onTap: () => widget.onNavigate(1),
        tourKey: _scanKey,
      ),
      _Action(
        icon: Icons.videocam_rounded,
        label: context.tr('act_live'),
        hint: context.tr('act_live_hint'),
        onTap: () => widget.onNavigate(2),
        tourKey: _liveKey,
        live: true,
      ),
      _Action(
        icon: Icons.menu_book_rounded,
        label: context.tr('act_fishinfo'),
        hint: context.tr('act_fishinfo_hint'),
        onTap: () => _open(const FishInfoScreen()),
        tourKey: _infoKey,
      ),
      _Action(
        icon: Icons.restaurant_menu_rounded,
        label: context.pick('Recipes', 'Mga Recipe'),
        hint: context.pick(
          'Find recipes for the fish',
          'Maghanap ng recipe sa isda',
        ),
        onTap: () => _open(const RecipeRecommendationScreen()),
      ),
      _Action(
        icon: Icons.history_rounded,
        label: context.tr('act_history'),
        hint: context.tr('act_history_hint'),
        onTap: () => _open(const HistoryScreen()),
        tourKey: _historyKey,
      ),
      _Action(
        icon: Icons.settings_rounded,
        label: context.tr('settings_title'),
        hint: context.pick(
          'Language, theme and text size',
          'Wika, tema at laki ng text',
        ),
        onTap: () => widget.onNavigate(3),
      ),
    ];

    return UnderwaterBackground(
      child: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 12, 20, bottomReserved + 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(context),
              const SizedBox(height: 20),

              // Tips carousel + dots
              SizedBox(
                key: _slidesKey,
                height: 122,
                child: PageView.builder(
                  controller: _tipsController,
                  itemCount: _tips.length,
                  onPageChanged: (i) => setState(() => _tipPage = i),
                  itemBuilder: (context, i) => _TipCard(tip: _tips[i]),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _tips.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == _tipPage ? 20 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(
                          alpha: i == _tipPage ? 0.95 : 0.4,
                        ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),

              // Quick actions
              _sectionTitle(context.tr('quick_actions')),
              const SizedBox(height: 12),
              for (var i = 0; i < actions.length; i += 3) ...[
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var j = i; j < i + 3; j++) ...[
                        Expanded(
                          child: j < actions.length
                              ? _ActionTile(action: actions[j], pulse: _pulse)
                              : const SizedBox.shrink(),
                        ),
                        if (j < i + 2) const SizedBox(width: 10),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 14),

              // Supported species
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _open(const FishInfoScreen()),
                child: Row(
                  children: [
                    Expanded(
                      child: _sectionTitle(
                        context.tr('fishinfo_species_title'),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 98,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: supportedSpecies.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (context, i) =>
                      _speciesItem(context.pal, supportedSpecies[i]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- pieces --------------------------------------------------------------

  Widget _sectionTitle(String text) => Text(
    text,
    style: const TextStyle(
      color: Colors.white,
      fontSize: 18,
      fontWeight: FontWeight.w800,
    ),
  );

  Widget _header(BuildContext context) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset(
            'assets/logo/logo_isdaai.png',
            width: 44,
            height: 44,
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(width: 12),
        const Text(
          'IsdaAI',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        const Spacer(),
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.wifi_off_rounded,
                  size: 14,
                  color: Colors.white,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    context.tr('about_offline_title'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _speciesItem(AppPalette pal, FishSpecies s) {
    const photo = 64.0;
    final fallback = Container(
      width: photo,
      height: photo,
      color: pal.surface,
      child: Icon(Icons.set_meal_rounded, color: pal.link, size: 28),
    );

    return GestureDetector(
      onTap: () => _open(FishDetailScreen(species: s)),
      child: SizedBox(
        width: 74,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.9),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipOval(
                child: s.imageAsset == null
                    ? fallback
                    : Image.asset(
                        s.imageAsset!,
                        width: photo,
                        height: photo,
                        fit: BoxFit.cover,
                        cacheWidth: 200,
                        errorBuilder: (_, __, ___) => fallback,
                      ),
              ),
            ),
            const SizedBox(height: 7),
            Text(
              s.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// Tips (dark blue glass, white text)
// ============================================================================

class _Tip {
  final IconData icon;
  final String titleKey;
  final String descKey;
  const _Tip(this.icon, this.titleKey, this.descKey);
}

class _TipCard extends StatelessWidget {
  final _Tip tip;
  const _TipCard({required this.tip});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: GlassCard(
        radius: 24,
        padding: const EdgeInsets.all(16),
        opacity: 1.6,
        tint: AppColors.primaryDark,
        fill: AppColors.primaryDark.withValues(alpha: 0.25),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(tip.icon, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr(tip.titleKey),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.tr(tip.descKey),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.88),
                      fontSize: 12,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// Quick action tiles (glass in light mode, solid card in dark mode)
// ============================================================================

class _Action {
  final IconData icon;
  final String label;
  final String hint;
  final VoidCallback onTap;
  final GlobalKey? tourKey;
  final bool live;

  const _Action({
    required this.icon,
    required this.label,
    required this.hint,
    required this.onTap,
    this.tourKey,
    this.live = false,
  });
}

class _ActionTile extends StatelessWidget {
  final _Action action;
  final Animation<double> pulse;

  const _ActionTile({required this.action, required this.pulse});

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final content = Stack(
      clipBehavior: Clip.none,
      children: [
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: pal.link.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(action.icon, color: pal.link, size: 26),
              ),
              const SizedBox(height: 8),
              Text(
                action.label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: pal.text,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                action.hint,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: pal.muted, fontSize: 11, height: 1.25),
              ),
            ],
          ),
        ),
        if (action.live)
          Positioned(top: -6, right: -2, child: _LiveBadge(pulse: pulse)),
      ],
    );

    const radius = 22.0;
    const padding = EdgeInsets.symmetric(horizontal: 8, vertical: 14);

    final Widget tile = isDark
        // Dark mode: plain solid card, no blur / rim / sheen
        ? Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: Material(
              color: pal.surface,
              borderRadius: BorderRadius.circular(radius),
              child: InkWell(
                borderRadius: BorderRadius.circular(radius),
                onTap: action.onTap,
                child: Padding(padding: padding, child: content),
              ),
            ),
          )
        // Light mode: keep the glass look
        : GlassCard(
            radius: radius,
            padding: padding,
            onTap: action.onTap,
            child: content,
          );

    return action.tourKey == null
        ? tile
        : KeyedSubtree(key: action.tourKey, child: tile);
  }
}

/// Small red LIVE marker with a soft glow, same look as the nav bar one.
class _LiveBadge extends StatelessWidget {
  final Animation<double> pulse;
  const _LiveBadge({required this.pulse});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: pulse,
      builder: (context, _) {
        final glow = 3 + 5 * math.sin(pulse.value * math.pi);
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.danger,
            borderRadius: BorderRadius.circular(6),
            boxShadow: [
              BoxShadow(
                color: AppColors.danger.withValues(alpha: 0.55),
                blurRadius: glow,
                spreadRadius: 0.5,
              ),
            ],
          ),
          child: const Text(
            'LIVE',
            style: TextStyle(
              color: Colors.white,
              fontSize: 8,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        );
      },
    );
  }
}

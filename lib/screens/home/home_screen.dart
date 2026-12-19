import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../data/fish_species_data.dart';
import '../../services/language/app_language.dart';
import '../../theme/app_theme.dart';
import '../../widgets/coach_tour.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/liquid_glass.dart';
import '../../widgets/underwater_background.dart';
import '../history/history_screen.dart';
import '../info/fish_info_screen.dart';
import '../about/about_screen.dart';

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
  final PageController _guideController = PageController();
  Timer? _autoSlide;
  int _guidePage = 0;

  /// Drives the scan button rings and the LIVE badge glow.
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  // Targets for the first-time tour.
  final GlobalKey _slidesKey = GlobalKey();
  final GlobalKey _scanKey = GlobalKey();
  final GlobalKey _liveKey = GlobalKey();
  final GlobalKey _infoKey = GlobalKey();
  final GlobalKey _historyKey = GlobalKey();

  // Text comes from the translation table by key.
  final List<_GuideSlide> _slides = const [
    _GuideSlide(
      icon: Icons.visibility_rounded,
      titleKey: 'guide1_title',
      descKey: 'guide1_desc',
    ),
    _GuideSlide(
      icon: Icons.bolt_rounded,
      titleKey: 'guide2_title',
      descKey: 'guide2_desc',
    ),
    _GuideSlide(
      icon: Icons.wifi_off_rounded,
      titleKey: 'guide3_title',
      descKey: 'guide3_desc',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _autoSlide = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!_guideController.hasClients) return;
      _guideController.animateToPage(
        (_guidePage + 1) % _slides.length,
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
    _guideController.dispose();
    _pulse.dispose();
    super.dispose();
  }

  void _startTour() {
    if (!mounted) return;
    CoachTour.showOnce(
      context,
      owner: this,
      id: 'home',
      // Same order as the screen: scan, tips, then the other actions.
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

  void _openHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const HistoryScreen()),
    );
  }

  void _openFishInfo() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const FishInfoScreen()),
    );
  }

  void _showAbout() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AboutScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // The main Scaffold uses extendBody, so padding.bottom here equals the
    // floating nav bar's height (including the system navigation inset).
    final bottomReserved = MediaQuery.paddingOf(context).bottom;

    return UnderwaterBackground(
      child: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 12, 20, bottomReserved + 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(context),

              const SizedBox(height: 22),
              Text(
                context.tr('home_title'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  height: 1.08,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                context.tr('home_sub'),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.88),
                  fontSize: 14,
                  height: 1.35,
                ),
              ),

              const SizedBox(height: 22),

              // The main action. This is the one loud thing on the screen.
              KeyedSubtree(
                key: _scanKey,
                child: _ScanHero(
                  pulse: _pulse,
                  label: context.tr('act_scan'),
                  hint: context.tr('act_scan_hint'),
                  onTap: () => widget.onNavigate(1),
                ),
              ),

              const SizedBox(height: 22),

              // How-it-works slideshow
              SizedBox(
                key: _slidesKey,
                height: 176,
                child: PageView.builder(
                  controller: _guideController,
                  itemCount: _slides.length,
                  onPageChanged: (i) => setState(() => _guidePage = i),
                  itemBuilder: (context, i) => _GuideCard(slide: _slides[i]),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (i) {
                  final active = i == _guidePage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: active ? 20 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(
                        alpha: active ? 0.95 : 0.4,
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),

              const SizedBox(height: 26),

              // Supported species: the app's own subject, shown with the
              // photos already in assets/fish_images.
              _speciesSection(context),

              const SizedBox(height: 26),
              Text(
                context.tr('quick_actions'),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 12),

              // Two feature tiles
              SizedBox(
                height: 158,
                child: Row(
                  children: [
                    Expanded(
                      child: KeyedSubtree(
                        key: _liveKey,
                        child: _FeatureTile(
                          icon: Icons.videocam_rounded,
                          label: context.tr('act_live'),
                          hint: context.tr('act_live_hint'),
                          badge: _LiveBadge(pulse: _pulse),
                          onTap: () => widget.onNavigate(2),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: KeyedSubtree(
                        key: _infoKey,
                        child: _FeatureTile(
                          icon: Icons.menu_book_rounded,
                          label: context.tr('act_fishinfo'),
                          hint: context.tr('act_fishinfo_hint'),
                          onTap: _openFishInfo,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Two slim rows: lower priority than the tiles above
              KeyedSubtree(
                key: _historyKey,
                child: _SlimRow(
                  icon: Icons.history_rounded,
                  label: context.tr('act_history'),
                  hint: context.tr('act_history_hint'),
                  onTap: _openHistory,
                ),
              ),
              const SizedBox(height: 10),
              _SlimRow(
                icon: Icons.info_outline_rounded,
                label: context.tr('act_about'),
                hint: context.tr('act_about_hint'),
                onTap: _showAbout,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- header --------------------------------------------------------------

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
        // Offline status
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

  // --- species strip -------------------------------------------------------

  Widget _speciesSection(BuildContext context) {
    final pal = context.pal;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _openFishInfo,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  context.tr('fishinfo_species_title'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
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
            itemBuilder: (context, i) => _speciesItem(pal, supportedSpecies[i]),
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
      onTap: _openFishInfo,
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
                        cacheWidth: 200, // small copy in memory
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

class _GuideSlide {
  final IconData icon;
  final String titleKey;
  final String descKey;
  const _GuideSlide({
    required this.icon,
    required this.titleKey,
    required this.descKey,
  });
}

class _GuideCard extends StatelessWidget {
  final _GuideSlide slide;
  const _GuideCard({required this.slide});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      // Dark blue glass: the text on it is white, so the tint and the fill
      // are blue instead of the white used by normal cards.
      child: GlassCard(
        radius: 24,
        padding: const EdgeInsets.all(18),
        opacity: 1.6,
        tint: AppColors.primaryDark,
        fill: AppColors.primaryDark.withValues(alpha: 0.25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(slide.icon, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    context.tr(slide.titleKey),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      height: 1.15,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Text(
                context.tr(slide.descKey),
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.88),
                  fontSize: 13,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// Scan hero
// ============================================================================

/// The main action: a big orange card with a camera button that gently
/// pulses, so it is clear where to start.
class _ScanHero extends StatelessWidget {
  final Animation<double> pulse;
  final String label;
  final String hint;
  final VoidCallback onTap;

  const _ScanHero({
    required this.pulse,
    required this.label,
    required this.hint,
    required this.onTap,
  });

  static const double _radius = 28;

  @override
  Widget build(BuildContext context) {
    final core = Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.24),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.6),
          width: 1.5,
        ),
      ),
      child: const Icon(
        Icons.document_scanner_rounded,
        color: Colors.white,
        size: 30,
      ),
    );

    Widget ring(double p) => Opacity(
      opacity: ((1 - p) * 0.55).clamp(0.0, 1.0),
      child: Transform.scale(
        scale: 1 + 0.4 * p,
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
          ),
        ),
      ),
    );

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(_radius),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFF8A65), AppColors.accent, Color(0xFFE64A19)],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withValues(alpha: 0.45),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: CustomPaint(
        foregroundPainter: const LiquidRimPainter(radius: _radius),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(_radius),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 18, 20),
              child: Row(
                children: [
                  SizedBox(
                    width: 84,
                    height: 84,
                    child: RepaintBoundary(
                      child: AnimatedBuilder(
                        animation: pulse,
                        child: core,
                        builder: (context, child) {
                          final p1 = pulse.value;
                          final p2 = (pulse.value + 0.5) % 1.0;
                          return Stack(
                            alignment: Alignment.center,
                            clipBehavior: Clip.none,
                            children: [ring(p1), ring(p2), child!],
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            height: 1.15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          hint,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.92),
                            fontSize: 13,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.22),
                    ),
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// How-it-works slides
// ============================================================================

// ============================================================================
// Secondary actions
// ============================================================================

/// Medium-weight action: icon on top, text below. Optional [badge] sits in
/// the top-right corner (used for the LIVE marker).
class _FeatureTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String hint;
  final Widget? badge;
  final VoidCallback onTap;

  const _FeatureTile({
    required this.icon,
    required this.label,
    required this.hint,
    required this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;

    return GlassCard(
      radius: 22,
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: pal.link.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: pal.link, size: 24),
              ),
              if (badge != null) ...[const Spacer(), badge!],
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: pal.text,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                hint,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: pal.muted, fontSize: 12, height: 1.25),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Low-priority action: one slim row with a chevron.
class _SlimRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String hint;
  final VoidCallback onTap;

  const _SlimRow({
    required this.icon,
    required this.label,
    required this.hint,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;

    return GlassCard(
      radius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: pal.link.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: pal.link, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: pal.text,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  hint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: pal.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: pal.muted),
        ],
      ),
    );
  }
}

/// Small red LIVE marker with a soft glow, same look as the one on the
/// bottom nav bar.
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
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.danger,
            borderRadius: BorderRadius.circular(7),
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
              fontSize: 9,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        );
      },
    );
  }
}

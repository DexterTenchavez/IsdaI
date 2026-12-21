import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../data/fish_species_data.dart';
import '../../data/recipe_data.dart';
import '../../models/recipe.dart';
import '../../services/language/app_language.dart';
import '../../theme/app_theme.dart';
import '../../widgets/underwater_background.dart';
import '../recipes/recipe_detail_screen.dart';
import '../recipes/recipe_recommendation_screen.dart';
import '../safety/food_safety_screen.dart';

/// The sections of the Fish Details screen.
enum FishDetailTab { info, recipes, benefits, precautions, contraindications }

/// Fish Details. Open it with
///
///   Navigator.push(context, MaterialPageRoute(
///     builder: (_) => FishDetailScreen(species: species)));
class FishDetailScreen extends StatefulWidget {
  final FishSpecies species;
  final FishDetailTab initialTab;

  const FishDetailScreen({
    super.key,
    required this.species,
    this.initialTab = FishDetailTab.info,
  });

  @override
  State<FishDetailScreen> createState() => _FishDetailScreenState();
}

class _FishDetailScreenState extends State<FishDetailScreen> {
  late FishDetailTab _tab = widget.initialTab;

  static const Color _amber = Color(0xFFF59E0B);

  /// Your own icon for Precautions. File lives in assets/icons/.
  static const String _alertSvg = 'assets/icons/alert.svg';

  FishSpecies get s => widget.species;

  List<Recipe> get _recipes => allRecipes
      .where(
        (r) => r.species.any((x) => x.toLowerCase() == s.name.toLowerCase()),
      )
      .toList();

  String _t(Bi b) => context.pick(b.en, b.tl);

  bool get _isFreshWater =>
      (s.classification?.en ?? '').toLowerCase().contains('fresh');

  // ==========================================================================
  // Build
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    return UnderwaterBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          automaticallyImplyLeading: false,
          leading: Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Center(
              child: Material(
                color: Colors.black.withValues(alpha: 0.35),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.maybePop(context),
                  child: const Padding(
                    padding: EdgeInsets.all(9),
                    child: Icon(
                      Icons.arrow_back_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            _hero(),
            const SizedBox(height: 14),
            _chipBar(),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Column(
                  key: ValueKey(_tab),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: _content(),
                ),
              ),
            ),
            SizedBox(height: MediaQuery.paddingOf(context).bottom),
          ],
        ),
      ),
    );
  }

  List<Widget> _content() {
    switch (_tab) {
      case FishDetailTab.info:
        return _overview();
      case FishDetailTab.recipes:
        return _recipesTab();
      case FishDetailTab.benefits:
        return _benefitsTab();
      case FishDetailTab.precautions:
        return _precautionsTab();
      case FishDetailTab.contraindications:
        return _avoidTab();
    }
  }

  // ==========================================================================
  // Hero
  // ==========================================================================

  Widget _hero() {
    final top = MediaQuery.paddingOf(context).top;
    final height = 300.0 + top;

    final fallback = Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryLight, AppColors.primaryDark],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.set_meal_rounded,
          size: 96,
          color: Colors.white.withValues(alpha: 0.5),
        ),
      ),
    );

    return SizedBox(
      height: height,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(34)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            s.imageAsset == null
                ? fallback
                : Image.asset(
                    s.imageAsset!,
                    fit: BoxFit.cover,
                    cacheWidth: 900,
                    errorBuilder: (_, __, ___) => fallback,
                  ),
            // Dark fade so the text is readable on any photo
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.25),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.78),
                  ],
                  stops: const [0, 0.35, 1],
                ),
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      if (s.classification != null)
                        _heroBadge(
                          _isFreshWater
                              ? Icons.water_drop_rounded
                              : Icons.waves_rounded,
                          _t(s.classification!),
                        ),
                      if (s.family != null)
                        _heroBadge(Icons.account_tree_rounded, s.family!),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    s.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      height: 1.05,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
                  ),
                  if (s.englishName != null || s.scientificName != null) ...[
                    const SizedBox(height: 4),
                    Text.rich(
                      TextSpan(
                        children: [
                          if (s.englishName != null)
                            TextSpan(
                              text: s.englishName!,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          if (s.englishName != null && s.scientificName != null)
                            const TextSpan(text: '  •  '),
                          if (s.scientificName != null)
                            TextSpan(
                              text: s.scientificName!,
                              style: const TextStyle(
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                        ],
                      ),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.92),
                        fontSize: 13.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _heroBadge(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: Colors.white),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // Section chip bar
  // ==========================================================================

  /// Your alert.svg, recolored to [color].
  Widget _alertIcon(Color color, double size) {
    return SvgPicture.asset(
      _alertSvg,
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
  }

  /// Icon for each tab. Precautions uses your own alert.svg.
  Widget _tabIcon(FishDetailTab t, Color color, double size) {
    switch (t) {
      case FishDetailTab.info:
        return Icon(Icons.auto_stories_rounded, size: size, color: color);
      case FishDetailTab.recipes:
        return Icon(Icons.restaurant_menu_rounded, size: size, color: color);
      case FishDetailTab.benefits:
        return Icon(Icons.favorite_rounded, size: size, color: color);
      case FishDetailTab.precautions:
        return _alertIcon(color, size);
      case FishDetailTab.contraindications:
        return Icon(Icons.do_not_disturb_on_rounded, size: size, color: color);
    }
  }

  String _tabLabel(FishDetailTab t) {
    switch (t) {
      case FishDetailTab.info:
        return context.pick('Overview', 'Pangkalahatan');
      case FishDetailTab.recipes:
        return context.pick('Recipes', 'Mga Recipe');
      case FishDetailTab.benefits:
        return context.pick('Benefits', 'Benepisyo');
      case FishDetailTab.precautions:
        return context.pick('Precautions', 'Pag-iingat');
      case FishDetailTab.contraindications:
        return context.pick('Who should avoid', 'Dapat umiwas');
    }
  }

  int? _tabCount(FishDetailTab t) {
    switch (t) {
      case FishDetailTab.recipes:
        return _recipes.length;
      case FishDetailTab.benefits:
        return s.benefits.length;
      case FishDetailTab.precautions:
        return s.precautions.length;
      case FishDetailTab.contraindications:
        return s.contraindications.length;
      case FishDetailTab.info:
        return null;
    }
  }

  Widget _chipBar() {
    final pal = context.pal;
    return SizedBox(
      height: 46,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: FishDetailTab.values.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final t = FishDetailTab.values[i];
          final selected = _tab == t;
          final count = _tabCount(t);
          final fg = selected ? Colors.white : pal.text;
          return Material(
            color: selected
                ? AppColors.accent
                : pal.surface.withValues(alpha: 0.93),
            borderRadius: BorderRadius.circular(24),
            elevation: selected ? 4 : 0,
            shadowColor: AppColors.accent.withValues(alpha: 0.5),
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () => setState(() => _tab = t),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    _tabIcon(t, selected ? Colors.white : pal.link, 18),
                    const SizedBox(width: 7),
                    Text(
                      _tabLabel(t),
                      style: TextStyle(
                        color: fg,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (count != null && count > 0) ...[
                      const SizedBox(width: 7),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? Colors.white.withValues(alpha: 0.28)
                              : pal.link.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$count',
                          style: TextStyle(
                            color: selected ? Colors.white : pal.link,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ==========================================================================
  // Overview
  // ==========================================================================

  List<Widget> _overview() {
    final pal = context.pal;
    final halfWidth = (MediaQuery.sizeOf(context).width - 40 - 10) / 2;
    final sourceLabel = context.pick('Source', 'Pinagkunan');
    final sciLabel = context.pick('Scientific name', 'Siyentipikong pangalan');

    final facts = <(IconData, String, String)>[
      if (s.classification != null)
        (
          _isFreshWater ? Icons.water_drop_rounded : Icons.waves_rounded,
          context.pick('Water', 'Tubig'),
          _isFreshWater
              ? context.pick('Fresh', 'Tabang')
              : context.pick('Salt', 'Alat'),
        ),
      if (s.size != null)
        (
          Icons.straighten_rounded,
          context.pick('Size', 'Laki'),
          _shortSize(_t(s.size!)),
        ),
      if (s.origin != null)
        (
          Icons.public_rounded,
          context.pick('Origin', 'Pinagmulan'),
          _shortOrigin(_t(s.origin!)),
        ),
    ];

    final idTiles = <(String, String)>[
      if (s.scientificName != null) (sciLabel, s.scientificName!),
      if (s.englishName != null)
        (context.pick('Common name', 'Karaniwang pangalan'), s.englishName!),
      (context.pick('Local name', 'Lokal na pangalan'), s.name),
      if (s.family != null) (context.pick('Family', 'Pamilya'), s.family!),
      if (s.source != null) (sourceLabel, s.source!),
    ];

    return [
      // Quick facts
      if (facts.isNotEmpty) ...[
        Row(
          children: [
            for (var i = 0; i < facts.length; i++) ...[
              Expanded(child: _factTile(facts[i])),
              if (i < facts.length - 1) const SizedBox(width: 10),
            ],
          ],
        ),
        const SizedBox(height: 14),
      ],

      // Field notes
      _panel(
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 4,
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.pick('FIELD NOTES', 'TALA SA PALENGKE'),
                      style: const TextStyle(
                        color: AppColors.accent,
                        fontSize: 11,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      context.pick(s.descEn, s.descTl),
                      style: TextStyle(
                        color: pal.text,
                        fontSize: 14.5,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),

      // Habitat
      if (s.habitat != null) ...[
        const SizedBox(height: 12),
        _panel(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _iconBox(Icons.explore_rounded, pal.link),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.pick('Where it lives', 'Saan ito nakatira'),
                      style: TextStyle(
                        color: pal.text,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _t(s.habitat!),
                      style: TextStyle(
                        color: pal.muted,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],

      // ID card tiles
      const SizedBox(height: 18),
      _heading(
        _hIcon(Icons.badge_rounded),
        context.pick('Fish ID card', 'ID ng isda'),
      ),
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final t in idTiles)
            SizedBox(
              width: t.$1 == sourceLabel ? halfWidth * 2 + 10 : halfWidth,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: pal.surface.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: pal.link.withValues(alpha: 0.15)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.$1.toUpperCase(),
                      style: TextStyle(
                        color: pal.muted,
                        fontSize: 10,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      t.$2,
                      style: TextStyle(
                        color: pal.text,
                        fontSize: 13.5,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                        fontStyle: t.$1 == sciLabel
                            ? FontStyle.italic
                            : FontStyle.normal,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),

      const SizedBox(height: 18),
      ElevatedButton.icon(
        onPressed: _recipes.isEmpty
            ? null
            : () => setState(() => _tab = FishDetailTab.recipes),
        icon: const Icon(Icons.restaurant_menu_rounded),
        label: Text(
          _recipes.isEmpty
              ? context.pick('No recipes available yet', 'Wala pang recipe')
              : context.pick(
                  'See ${_recipes.length} recipes for ${s.name}',
                  'Tingnan ang ${_recipes.length} recipe para sa ${s.name}',
                ),
        ),
        style: _buttonStyle(),
      ),
    ];
  }

  /// "Farmed fish are usually sold at about 250 to 500 g." -> "250 to 500 g"
  String _shortSize(String text) {
    final m = RegExp(
      r'(\d+(?:\.\d+)?\s*(?:to|-)\s*\d+(?:\.\d+)?\s*(?:cm|g))',
    ).firstMatch(text);
    if (m != null) return m.group(1)!;
    final one = RegExp(r'(\d+(?:\.\d+)?\s*(?:cm|g))').firstMatch(text);
    return one?.group(1) ?? text;
  }

  String _shortOrigin(String text) {
    final cut = text.indexOf('.');
    final first = cut == -1 ? text : text.substring(0, cut);
    return first.length > 22 ? '${first.substring(0, 20)}…' : first;
  }

  Widget _factTile((IconData, String, String) f) {
    final pal = context.pal;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: pal.surface.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(f.$1, color: AppColors.accent, size: 24),
          const SizedBox(height: 6),
          Text(
            f.$3,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: pal.text,
              fontSize: 13,
              height: 1.2,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(f.$2, style: TextStyle(color: pal.muted, fontSize: 11)),
        ],
      ),
    );
  }

  // ==========================================================================
  // Recipes
  // ==========================================================================

  List<Widget> _recipesTab() {
    final recipes = _recipes;
    if (recipes.isEmpty) {
      return [
        _emptyPanel(
          Icons.restaurant_rounded,
          context.pick(
            'No recipes for this fish are available yet.',
            'Wala pang recipe para sa isdang ito.',
          ),
        ),
      ];
    }

    final featured = recipes.first;
    final rest = recipes.skip(1).toList();

    return [
      _heading(
        _hIcon(Icons.local_dining_rounded),
        context.pick('Cook ${s.name}', 'Lutuin ang ${s.name}'),
      ),
      _featuredRecipe(featured),
      if (rest.isNotEmpty) ...[
        const SizedBox(height: 14),
        for (final r in rest) _recipeRow(r),
      ],
      const SizedBox(height: 4),
      ElevatedButton.icon(
        onPressed: _openAllRecipes,
        icon: const Icon(Icons.list_alt_rounded),
        label: Text(
          context.pick('Open recipe finder', 'Buksan ang recipe finder'),
        ),
        style: _buttonStyle(),
      ),
    ];
  }

  void _openRecipe(Recipe r) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RecipeDetailScreen(recipe: r)),
    );
  }

  Widget _featuredRecipe(Recipe r) {
    return GestureDetector(
      onTap: () => _openRecipe(r),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFF8A65), AppColors.accent, Color(0xFFE64A19)],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.accent.withValues(alpha: 0.4),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    context.pick('TRY FIRST', 'SUBUKAN MUNA'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      letterSpacing: 1,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const Spacer(),
                const Icon(Icons.set_meal_rounded, color: Colors.white70),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              r.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 21,
                height: 1.15,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              r.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.92),
                fontSize: 12.5,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.timer_outlined, size: 16, color: Colors.white),
                const SizedBox(width: 5),
                Text(
                  recipeTimeLabel(context, r),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                const Icon(
                  Icons.arrow_forward_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _recipeRow(Recipe r) {
    final pal = context.pal;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: pal.surface.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => _openRecipe(r),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: pal.text,
                          fontSize: 14.5,
                          height: 1.2,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Icon(Icons.timer_outlined, size: 14, color: pal.link),
                          Text(
                            recipeTimeLabel(context, r),
                            style: TextStyle(color: pal.link, fontSize: 12),
                          ),
                          for (final tag in r.tags.take(2))
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: pal.link.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                tag,
                                style: TextStyle(
                                  color: pal.muted,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: pal.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openAllRecipes() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RecipeRecommendationScreen(species: s.name),
      ),
    );
  }

  // ==========================================================================
  // Benefits: green-striped cards
  // ==========================================================================

  List<Widget> _benefitsTab() {
    final pal = context.pal;
    return [
      _heading(
        _hIcon(Icons.favorite_rounded),
        context.pick('Why eat ${s.name}', 'Bakit kainin ang ${s.name}'),
      ),
      if (s.benefits.isEmpty)
        _emptyPanel(
          Icons.info_outline_rounded,
          context.pick(
            'No benefits have been added for this fish yet.',
            'Wala pang naidagdag na benepisyo para sa isdang ito.',
          ),
        )
      else
        for (final n in s.benefits) _stripeCard(n, pal.good),
      _sources(),
    ];
  }

  Widget _stripeCard(FishNote n, Color stripe) {
    final pal = context.pal;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Container(
          color: pal.surface.withValues(alpha: 0.95),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(width: 6, color: stripe),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _iconBox(_iconOf(n.icon), stripe),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _t(n.title),
                                style: TextStyle(
                                  color: pal.text,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _t(n.detail),
                                style: TextStyle(
                                  color: pal.muted,
                                  fontSize: 13,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // Precautions: numbered timeline
  // ==========================================================================

  List<Widget> _precautionsTab() {
    final pal = context.pal;
    final items = s.precautions;

    return [
      // Heading uses your alert.svg
      _heading(
        _alertIcon(Colors.white, 22),
        context.pick('Handle it right', 'Hawakan nang tama'),
      ),
      if (s.precautionsIntro != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: _panel(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _iconBox(Icons.soup_kitchen_rounded, pal.link),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _t(s.precautionsIntro!),
                    style: TextStyle(
                      color: pal.text,
                      fontSize: 13.5,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      for (var i = 0; i < items.length; i++)
        _timelineStep(i + 1, items[i], last: i == items.length - 1),
      const SizedBox(height: 14),
      _callout(
        context.pick('Tip:', 'Tip:'),
        context.pick(
          'IsdaAI only estimates freshness from a photo. Always check the fish yourself: clear eyes, red or pink gills, firm flesh and a mild sea smell.',
          'Tantiya lang ang resulta ng IsdaAI mula sa larawan. Suriin pa rin ang isda: malinaw na mata, pula o rosas na hasang, matigas na laman at banayad na amoy-dagat.',
        ),
        Icons.lightbulb_outline_rounded,
      ),
      const FoodSafetyLink(),
      _sources(),
    ];
  }

  Widget _timelineStep(int number, FishNote n, {required bool last}) {
    final pal = context.pal;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 34,
            child: Column(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.accent,
                  ),
                  child: Text(
                    '$number',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                if (!last)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      color: Colors.white.withValues(alpha: 0.45),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 12),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: pal.surface.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(_iconOf(n.icon), size: 18, color: pal.link),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _t(n.title),
                            style: TextStyle(
                              color: pal.text,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _t(n.detail),
                      style: TextStyle(
                        color: pal.muted,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // Who should avoid: amber warning cards
  // ==========================================================================

  List<Widget> _avoidTab() {
    final pal = context.pal;
    return [
      _heading(
        _hIcon(Icons.do_not_disturb_on_rounded),
        context.pick('Who should be careful', 'Sino ang dapat mag-ingat'),
      ),
      Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _amber.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _amber.withValues(alpha: 0.7), width: 1.2),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.medical_services_rounded, color: _amber),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                context.pick(
                  'Situations or health conditions where eating this fish should be limited or discussed with a health professional first.',
                  'Mga sitwasyon o kondisyong pangkalusugan na dapat limitahan o pag-usapan muna sa doktor ang pagkain ng isdang ito.',
                ),
                style: TextStyle(color: pal.text, fontSize: 13, height: 1.4),
              ),
            ),
          ],
        ),
      ),
      if (s.contraindications.isEmpty)
        _emptyPanel(
          Icons.info_outline_rounded,
          context.pick(
            'No dietary considerations have been added for this fish yet.',
            'Wala pang naidagdag na paalala sa pagkain para sa isdang ito.',
          ),
        )
      else
        for (final n in s.contraindications) _warningCard(n),
      const SizedBox(height: 4),
      _callout(
        context.pick('Note:', 'Paalala:'),
        context.pick(
          'These are general reminders for everyone. They do not replace the advice of your doctor.',
          'Pangkalahatang paalala ito para sa lahat. Hindi nito pinapalitan ang payo ng doktor mo.',
        ),
        Icons.info_outline_rounded,
      ),
      const FoodSafetyLink(tab: 1),
      _sources(),
    ];
  }

  Widget _warningCard(FishNote n) {
    final pal = context.pal;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: pal.surface.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _amber.withValues(alpha: 0.55)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _amber.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(_iconOf(n.icon), color: _amber, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _t(n.title),
                  style: TextStyle(
                    color: pal.text,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _t(n.detail),
                  style: TextStyle(color: pal.muted, fontSize: 13, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // Building blocks
  // ==========================================================================

  ButtonStyle _buttonStyle() => ElevatedButton.styleFrom(
    backgroundColor: AppColors.accent,
    foregroundColor: Colors.white,
    minimumSize: const Size.fromHeight(52),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
    textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
  );

  /// White icon used in the headings that sit on the water background.
  Widget _hIcon(IconData i) => Icon(i, color: Colors.white, size: 22);

  /// Heading on the water background. [icon] can be any widget
  /// (a Material icon via _hIcon, or your alert.svg).
  Widget _heading(Widget icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 2, bottom: 12),
      child: Row(
        children: [
          icon,
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _panel({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.pal.surface.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _emptyPanel(IconData icon, String text) {
    final pal = context.pal;
    return _panel(
      child: Row(
        children: [
          Icon(icon, color: pal.muted),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: pal.muted, fontSize: 13.5, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconBox(IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, color: color, size: 22),
    );
  }

  IconData _iconOf(NoteIcon icon) {
    switch (icon) {
      case NoteIcon.protein:
        return Icons.fitness_center_rounded;
      case NoteIcon.heart:
        return Icons.favorite_rounded;
      case NoteIcon.vitamin:
        return Icons.eco_rounded;
      case NoteIcon.cold:
        return Icons.ac_unit_rounded;
      case NoteIcon.clean:
        return Icons.cleaning_services_rounded;
      case NoteIcon.cook:
        return Icons.local_fire_department_rounded;
      case NoteIcon.bones:
        return Icons.search_rounded;
      case NoteIcon.smell:
        return Icons.air_rounded;
      case NoteIcon.histamine:
        return Icons.thermostat_rounded;
      case NoteIcon.allergy:
        return Icons.warning_amber_rounded;
      case NoteIcon.pregnancy:
        return Icons.pregnant_woman_rounded;
      case NoteIcon.gout:
        return Icons.water_drop_outlined;
      case NoteIcon.kidney:
        return Icons.water_drop_outlined;
      case NoteIcon.general:
        return Icons.health_and_safety_outlined;
    }
  }

  /// Highlighted line with an accent border (a "Tip" or a "Note").
  Widget _callout(String label, String text, IconData icon) {
    final pal = context.pal;
    return Container(
      margin: const EdgeInsets.only(top: 4, bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: pal.surface.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.accent, width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.accent, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$label  ',
                    style: TextStyle(
                      color: pal.text,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                  TextSpan(
                    text: text,
                    style: TextStyle(
                      color: pal.text,
                      fontSize: 13,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Collapsible "Sources" card.
  Widget _sources() {
    final pal = context.pal;
    return Container(
      margin: const EdgeInsets.only(top: 6),
      decoration: BoxDecoration(
        color: pal.surface.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          iconColor: pal.link,
          collapsedIconColor: pal.muted,
          textColor: pal.text,
          collapsedTextColor: pal.text,
          tilePadding: const EdgeInsets.symmetric(horizontal: 14),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          title: Text(
            context.pick('Sources', 'Mga pinagkunan'),
            style: TextStyle(
              color: pal.text,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          children: [
            SelectableText(
              fishInfoSources.join('\n\n'),
              style: TextStyle(color: pal.muted, fontSize: 11, height: 1.4),
            ),
            const SizedBox(height: 8),
            Text(
              context.pick(
                'General information only. It is not medical advice.',
                'Pangkalahatang impormasyon lamang. Hindi ito medikal na payo.',
              ),
              style: TextStyle(color: pal.muted, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

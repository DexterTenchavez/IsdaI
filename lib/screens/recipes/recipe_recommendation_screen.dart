import 'package:flutter/material.dart';
import '../../data/recipe_data.dart';
import '../../models/recipe.dart';
import '../../services/language/app_language.dart';
import '../../services/storage/local_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/underwater_background.dart';
import '../safety/food_safety_screen.dart';
import 'recipe_detail_screen.dart';

class RecipeRecommendationScreen extends StatefulWidget {
  /// Species from the scan (null if unclear). Adds a "This fish" chip.
  final String? species;

  /// Not needed anymore (the full list is always shown) but kept so the
  /// older calls still compile.
  final bool showAll;

  const RecipeRecommendationScreen({
    super.key,
    this.species,
    this.showAll = false,
  });

  @override
  State<RecipeRecommendationScreen> createState() =>
      _RecipeRecommendationScreenState();
}

/// The filter chips. A recipe can be in more than one group (for example
/// "Fried" and "Quick"), because the groups come from its tags.
enum _Group { thisFish, all, fried, grilled, soup, stew, quick, saved }

class _RecipeRecommendationScreenState
    extends State<RecipeRecommendationScreen> {
  String _search = '';
  late _Group _group;
  Set<String> _saved = {};

  bool get _hasSpecies =>
      widget.species != null &&
      allRecipes.any((r) => r.suits(widget.species) && r.species.isNotEmpty);

  @override
  void initState() {
    super.initState();
    _group = _hasSpecies ? _Group.thisFish : _Group.all;
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final s = await RecipeStore.loadSaved();
    if (mounted) setState(() => _saved = s);
  }

  Future<void> _open(Recipe r) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RecipeDetailScreen(recipe: r)),
    );
    _loadSaved(); // refresh bookmark icons after coming back
  }

  bool _hasTag(Recipe r, List<String> words) {
    final tags = r.tags.map((t) => t.toLowerCase());
    return tags.any((t) => words.any(t.contains));
  }

  bool _inGroup(Recipe r) {
    switch (_group) {
      case _Group.thisFish:
        return r.suits(widget.species);
      case _Group.all:
        return true;
      case _Group.fried:
        return _hasTag(r, ['fried']);
      case _Group.grilled:
        return _hasTag(r, ['grilled', 'air fryer']);
      case _Group.soup:
        return _hasTag(r, ['soup']);
      case _Group.stew:
        return _hasTag(r, ['stew', 'coconut milk']);
      case _Group.quick:
        return _hasTag(r, ['quick']);
      case _Group.saved:
        return _saved.contains(r.id);
    }
  }

  List<Recipe> get _visible {
    final q = _search.trim().toLowerCase();
    return allRecipes.where((r) {
      if (!_inGroup(r)) return false;
      if (q.isEmpty) return true;
      final text = '${r.title} ${r.tags.join(' ')} ${r.species.join(' ')}'
          .toLowerCase();
      return text.contains(q);
    }).toList();
  }

  String _groupLabel(_Group g) {
    switch (g) {
      case _Group.thisFish:
        return context.tr('chip_this', args: {'species': widget.species ?? ''});
      case _Group.all:
        return context.pick('All', 'Lahat');
      case _Group.fried:
        return context.pick('Fried', 'Prito');
      case _Group.grilled:
        return context.pick('Grilled', 'Inihaw');
      case _Group.soup:
        return context.pick('Soup', 'Sabaw');
      case _Group.stew:
        return context.pick('Stew', 'Nilaga / Paksiw');
      case _Group.quick:
        return context.pick('Quick', 'Mabilis');
      case _Group.saved:
        return context.tr('chip_saved');
    }
  }

  Widget _chip(_Group g) {
    final pal = context.pal;
    final selected = _group == g;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(_groupLabel(g)),
        selected: selected,
        showCheckmark: false,
        // Readable in both themes: solid card color, accent when selected
        backgroundColor: pal.surface.withValues(alpha: 0.9),
        selectedColor: AppColors.accent,
        side: BorderSide.none,
        labelStyle: TextStyle(
          color: selected ? Colors.white : pal.text,
          fontWeight: FontWeight.w600,
        ),
        onSelected: (_) => setState(() => _group = g),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final recipes = _visible;
    final groups = <_Group>[
      if (_hasSpecies) _Group.thisFish,
      _Group.all,
      _Group.fried,
      _Group.grilled,
      _Group.soup,
      _Group.stew,
      _Group.quick,
      _Group.saved,
    ];

    return UnderwaterBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            context.tr(widget.species != null ? 'rec_suggestions' : 'rec_all'),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        body: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              // Search
              TextField(
                onChanged: (v) => setState(() => _search = v),
                style: TextStyle(color: pal.text),
                decoration: InputDecoration(
                  hintText: context.pick(
                    'Search recipe or fish…',
                    'Maghanap ng recipe o isda…',
                  ),
                  hintStyle: TextStyle(color: pal.muted),
                  prefixIcon: Icon(Icons.search_rounded, color: pal.muted),
                  filled: true,
                  fillColor: pal.surface.withValues(alpha: 0.95),
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Groups
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: [for (final g in groups) _chip(g)]),
              ),
              const SizedBox(height: 14),

              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 10),
                child: Text(
                  context.pick(
                    '${recipes.length} recipes',
                    '${recipes.length} recipe',
                  ),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              if (recipes.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: pal.surface.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.restaurant_rounded, size: 40, color: pal.link),
                      const SizedBox(height: 12),
                      Text(
                        _group == _Group.saved && _search.trim().isEmpty
                            ? context.tr('rec_none_saved')
                            : context.pick(
                                'No matching recipes.',
                                'Walang tugmang recipe.',
                              ),
                        textAlign: TextAlign.center,
                        style: TextStyle(color: pal.muted, height: 1.4),
                      ),
                    ],
                  ),
                )
              else
                for (final r in recipes)
                  _RecipeTile(
                    recipe: r,
                    saved: _saved.contains(r.id),
                    onTap: () => _open(r),
                  ),

              const SizedBox(height: 6),
              const FoodSafetyLink(),
            ],
          ),
        ),
      ),
    );
  }
}

/// One recipe in the list: photo, name, time and tags.
class _RecipeTile extends StatelessWidget {
  final Recipe recipe;
  final bool saved;
  final VoidCallback onTap;

  const _RecipeTile({
    required this.recipe,
    required this.saved,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final tags = recipe.tags.take(2).join('  •  ');

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: pal.surface.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    recipeImage(recipe),
                    width: 76,
                    height: 76,
                    fit: BoxFit.cover,
                    cacheWidth: 300, // small copy, the photos are large
                    errorBuilder: (_, __, ___) => Container(
                      width: 76,
                      height: 76,
                      color: AppColors.accent,
                      child: const Icon(
                        Icons.set_meal_rounded,
                        color: Colors.white,
                        size: 36,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        recipe.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: pal.text,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.timer_outlined, size: 15, color: pal.link),
                          const SizedBox(width: 4),
                          Text(
                            recipeTimeLabel(context, recipe),
                            style: TextStyle(color: pal.link, fontSize: 12),
                          ),
                          if (tags.isNotEmpty) ...[
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                tags,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: pal.muted,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                if (saved)
                  const Padding(
                    padding: EdgeInsets.only(left: 4),
                    child: Icon(
                      Icons.bookmark_rounded,
                      color: AppColors.accent,
                      size: 22,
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
}

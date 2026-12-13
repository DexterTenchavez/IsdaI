import 'dart:io';
import 'package:flutter/material.dart';
import '../../models/scan_record.dart';
import '../../services/language/app_language.dart';
import '../../services/ai/classifier_service.dart';
import '../../services/language/date_label.dart';
import '../../services/storage/history_database.dart';
import '../../theme/app_theme.dart';
import '../../widgets/coach_tour.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/underwater_background.dart';
import '../recipes/recipe_recommendation_screen.dart';

/// Shows a scan result. It is used in two ways:
///  - right after a scan (record == null): has a "Save to history" button
///  - from the history list (record != null): read-only details of a saved scan
class ResultScreen extends StatefulWidget {
  final ClassificationResult result;
  final String? imagePath;

  /// Set when opened from the history list.
  final ScanRecord? record;

  const ResultScreen({
    super.key,
    required this.result,
    this.imagePath,
    this.record,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _saved = false;
  bool _saving = false;

  // Targets for the first-time tour.
  final GlobalKey _verdictKey = GlobalKey();
  final GlobalKey _saveKey = GlobalKey();
  final GlobalKey _recipeKey = GlobalKey();

  ClassificationResult get result => widget.result;
  String? get imagePath => widget.imagePath;
  bool get _fromHistory => widget.record != null;

  bool get _isOk => result.status == ScanStatus.ok;
  bool get _isFreshOk => _isOk && result.isFresh;
  bool get _isStaleOk => _isOk && !result.isFresh;

  @override
  void initState() {
    super.initState();
    // The Save and Recipe buttons only exist for a fresh result that was
    // just scanned, so the first-time tour waits for that.
    if (_isFreshOk && !_fromHistory) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _startTour());
    }
  }

  @override
  void dispose() {
    CoachTour.dismiss(owner: this);
    super.dispose();
  }

  void _startTour() {
    if (!mounted) return;
    CoachTour.showOnce(
      context,
      owner: this,
      id: 'result',
      steps: [
        CoachStep(
          target: _verdictKey,
          titleKey: 'tour_res_verdict_t',
          bodyKey: 'tour_res_verdict_b',
        ),
        CoachStep(
          target: _saveKey,
          titleKey: 'tour_res_save_t',
          bodyKey: 'tour_res_save_b',
        ),
        CoachStep(
          target: _recipeKey,
          titleKey: 'tour_res_recipe_t',
          bodyKey: 'tour_res_recipe_b',
        ),
      ],
    );
  }

  Future<void> _save() async {
    if (_saved || _saving) return;
    setState(() => _saving = true);

    var ok = false;
    try {
      await HistoryDatabase.instance.saveScan(
        result: result,
        imagePath: imagePath,
      );
      ok = true;
    } catch (e) {
      debugPrint('Save to history error: $e');
    }

    if (!mounted) return;
    setState(() {
      _saving = false;
      if (ok) _saved = true;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            context.tr(ok ? 'snack_history_saved' : 'snack_history_fail'),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;

    // Same underwater scene as the other screens, so the glass cards have
    // something to blur. The Scaffold itself must be transparent.
    return UnderwaterBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            context.tr(_fromHistory ? 'history_detail_title' : 'result_title'),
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
            // Build everything, even below the screen edge, so the tour can
            // find the buttons and scroll to them.
            cacheExtent: 2000,
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              if (imagePath != null) ...[
                _photoCard(),
                const SizedBox(height: 16),
              ],
              if (_fromHistory) ...[
                Row(
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      size: 16,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      scanDateLabel(context, widget.record!.createdAt),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              _isOk
                  ? KeyedSubtree(key: _verdictKey, child: _verdictCard(context))
                  : _problemCard(context),
              const SizedBox(height: 16),
              if (_isStaleOk) ...[
                _staleWarningCard(context),
                const SizedBox(height: 16),
              ],
              if (_isFreshOk) ...[
                _tipsCard(context),
                const SizedBox(height: 16),
              ],
              Text(
                context.tr('disclaimer'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),

              // Recipe button: only for a Fresh result
              if (_isFreshOk) ...[
                ElevatedButton.icon(
                  key: _recipeKey,
                  onPressed: () {
                    final species = result.species;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            RecipeRecommendationScreen(species: species),
                      ),
                    );
                  },
                  icon: const Icon(Icons.restaurant_menu_rounded),
                  label: Text(context.tr('btn_recipe')),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(54),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // Save button: only right after a scan that was classified
              if (_isOk && !_fromHistory) ...[
                ElevatedButton.icon(
                  key: _saveKey,
                  onPressed: (_saved || _saving) ? null : _save,
                  icon: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          _saved
                              ? Icons.check_circle_rounded
                              : Icons.bookmark_add_rounded,
                        ),
                  label: Text(
                    context.tr(
                      _saved ? 'btn_saved_history' : 'btn_save_history',
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: pal.surface.withValues(alpha: 0.92),
                    foregroundColor: pal.link,
                    disabledBackgroundColor: pal.surface.withValues(alpha: 0.7),
                    disabledForegroundColor: _saved ? pal.good : pal.muted,
                    minimumSize: const Size.fromHeight(54),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // Live detection button: only when there are too many fish
              if (result.status == ScanStatus.multipleFish &&
                  !_fromHistory) ...[
                ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context, 'live'),
                  icon: const Icon(Icons.videocam_rounded),
                  label: Text(context.tr('btn_use_live')),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(54),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],

              ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: Icon(
                  _fromHistory
                      ? Icons.arrow_back_rounded
                      : Icons.camera_alt_rounded,
                ),
                label: Text(
                  context.tr(
                    _fromHistory
                        ? 'btn_back_history'
                        : (_isOk ? 'btn_scan_again' : 'btn_retake'),
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryDark.withValues(
                    alpha: 0.85,
                  ),
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// All content cards on this screen are glass now.
  Widget _card(BuildContext context, {required Widget child}) {
    return GlassCard(
      radius: 24,
      padding: const EdgeInsets.all(20),
      child: child,
    );
  }

  Widget _photoCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: Image.file(
          File(imagePath!),
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: AppColors.primaryLight.withValues(alpha: 0.3),
            child: const Icon(
              Icons.image_not_supported_rounded,
              color: Colors.white,
              size: 40,
            ),
          ),
        ),
      ),
    );
  }

  Widget _verdictCard(BuildContext context) {
    final pal = context.pal;
    final fresh = result.isFresh;
    final color = fresh ? pal.good : pal.bad;

    // Species is user-selected per SRS FR-08 — not matched by the model.
    final speciesLabel = (result.species == null || result.species!.isEmpty)
        ? context.tr('species_unknown')
        : result.species!;

    return _card(
      context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Badge + subtitle (matches Fig 9.0)
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      fresh
                          ? Icons.check_circle_rounded
                          : Icons.warning_rounded,
                      color: color,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      context.tr(fresh ? 'badge_fresh' : 'badge_stale'),
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            context.tr(
              fresh ? 'result_subtitle_fresh' : 'result_subtitle_stale',
            ),
            style: TextStyle(color: pal.muted, fontSize: 14, height: 1.4),
          ),
          const SizedBox(height: 16),

          // Single confidence meter (Fresh)
          _meter(
            context,
            context.tr('meter_fresh'),
            result.freshnessConfidence,
            color,
          ),
          const SizedBox(height: 8),

          // Species line — same card, small text (matches Fig 9.0)
          Text(
            '${context.tr('Species')}: $speciesLabel',
            style: TextStyle(
              color: pal.text,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _meter(BuildContext context, String label, double value, Color color) {
    final pal = context.pal;
    final v = value.clamp(0.0, 1.0).toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                label,
                style: TextStyle(color: pal.muted, fontWeight: FontWeight.w500),
              ),
            ),
            Text(
              '${(v * 100).round()}%',
              style: TextStyle(color: pal.text, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: v,
            minHeight: 10,
            color: color,
            backgroundColor: color.withValues(alpha: 0.15),
          ),
        ),
      ],
    );
  }

  Widget _staleWarningCard(BuildContext context) {
    final pal = context.pal;
    return _card(
      context,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.dangerous_rounded, color: pal.bad, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('stale_title'),
                  style: TextStyle(
                    color: pal.bad,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.tr('stale_body'),
                  style: TextStyle(color: pal.text, fontSize: 14, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _problemCard(BuildContext context) {
    final pal = context.pal;
    final IconData icon;
    final String title;
    final String body;

    switch (result.status) {
      case ScanStatus.notFish:
        icon = Icons.search_off_rounded;
        title = context.tr('notfish_title');
        body = context.tr('notfish_body');
        break;
      case ScanStatus.multipleFish:
        icon = Icons.grid_view_rounded;
        title = context.tr('multi_title');
        body = context.tr('multi_body');
        break;

      case ScanStatus.otherFish:
        icon = Icons.help_outline_rounded;
        title = context.tr('other_title');
        body = context.tr('other_body');
        break;
      case ScanStatus.wrongSpecies:
        icon = Icons.swap_horiz_rounded;
        title = context.tr(
          'wrong_title',
          args: {'picked': result.pickedSpecies ?? ''},
        );
        body = context.tr(
          'wrong_body',
          args: {
            'detected': result.species ?? context.tr('species_unknown'),
            'pct': '${(result.speciesConfidence * 100).round()}',
          },
        );
        break;
      case ScanStatus.lowConfidence:
      case ScanStatus.ok:
        icon = Icons.blur_on_rounded;
        title = context.tr('low_title');
        body = context.tr('low_body');
        break;
    }

    return _card(
      context,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.accent, size: 36),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: pal.text,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            textAlign: TextAlign.center,
            style: TextStyle(color: pal.muted, fontSize: 14, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _tipsCard(BuildContext context) {
    final pal = context.pal;
    final tips = [
      context.tr('tip1'),
      context.tr('tip2'),
      context.tr('tip3'),
      context.tr('tip4'),
    ];

    return _card(
      context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('tips_title'),
            style: TextStyle(
              color: pal.text,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          for (final tip in tips)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.check_rounded, color: pal.link, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      tip,
                      style: TextStyle(
                        color: pal.text,
                        fontSize: 14,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

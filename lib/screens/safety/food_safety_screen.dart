import 'package:flutter/material.dart';
import '../../services/language/app_language.dart';
import '../../theme/app_theme.dart';
import '../../widgets/underwater_background.dart';

/// One card: icon, title and a short explanation (English + Tagalog).
class _Entry {
  final IconData icon;
  final String titleEn, titleTl, bodyEn, bodyTl;
  const _Entry(this.icon, this.titleEn, this.titleTl, this.bodyEn, this.bodyTl);
}

const List<_Entry> _precautions = [
  _Entry(
    Icons.ac_unit_rounded,
    'Keep fish cold',
    'Panatilihing malamig ang isda',
    'Put fish in the refrigerator or on ice soon after buying it. Do not leave it in a warm place for a long time.',
    'Ilagay sa ref o sa yelo ang isda pagkabili. Huwag itong iwan sa mainit na lugar nang matagal.',
  ),
  _Entry(
    Icons.cleaning_services_rounded,
    'Keep raw fish separate',
    'Ihiwalay ang hilaw na isda',
    'Use a separate board and knife for raw fish. Wash your hands, tools and counter with soap and water after touching it.',
    'Gumamit ng hiwalay na sangkalan at kutsilyo para sa hilaw na isda. Maghugas ng kamay, gamit at mesa gamit ang sabon at tubig pagkatapos humawak nito.',
  ),
  _Entry(
    Icons.local_fire_department_rounded,
    'Cook it well',
    'Lutuin nang husto',
    'Cook fish until the thickest part reaches 63 °C (145 °F). The flesh should look opaque and flake easily.',
    'Lutuin ang isda hanggang umabot sa 63 °C (145 °F) ang pinakamakapal na bahagi. Dapat hindi na transparent ang laman at madaling matuklap.',
  ),
  _Entry(
    Icons.search_rounded,
    'Check for bones',
    'Tingnan kung may tinik',
    'Check carefully for small bones before serving, especially for children and older adults.',
    'Suriing mabuti ang maliliit na tinik bago ihain, lalo na para sa mga bata at nakatatanda.',
  ),
  _Entry(
    Icons.air_rounded,
    'Smell and touch',
    'Amuyin at hawakan',
    'Do not cook or eat fish that smells sour, sharp or like ammonia, or that feels slimy or sticky.',
    'Huwag lutuin o kainin ang isdang maasim, matapang o amoy-ammonia ang amoy, o malagkit at madulas ang pakiramdam.',
  ),
];

const List<_Entry> _cautions = [
  _Entry(
    Icons.warning_amber_rounded,
    'Fish allergy',
    'May allergy sa isda',
    'Fish is a common food allergen. If you or your child is allergic to fish, avoid it and ask a doctor before trying a new fish. If hives, swelling or trouble breathing appear, get medical help right away.',
    'Karaniwang allergen ang isda. Kung ikaw o ang anak mo ay may allergy sa isda, iwasan ito at magtanong muna sa doktor bago sumubok ng bagong isda. Kung magkaroon ng pantal, pamamaga o hirap sa paghinga, humingi agad ng tulong medikal.',
  ),
  _Entry(
    Icons.pregnant_woman_rounded,
    'Pregnant or breastfeeding',
    'Buntis o nagpapasuso',
    'Choose fish that are lower in mercury and cook fish fully. Avoid raw or undercooked fish. See the FDA and EPA advice on eating fish.',
    'Pumili ng isdang mababa sa mercury at lutuin nang husto. Iwasan ang hilaw o kulang-lutong isda. Basahin ang payo ng FDA at EPA tungkol sa pagkain ng isda.',
  ),
  _Entry(
    Icons.family_restroom_rounded,
    'Young children, older adults, weak immune system',
    'Maliliit na bata, nakatatanda, mahina ang resistensya',
    'Avoid raw or undercooked fish and shellfish.',
    'Iwasan ang hilaw o kulang-lutong isda at shellfish.',
  ),
  _Entry(
    Icons.water_drop_outlined,
    'Gout or kidney problems',
    'Gout o sakit sa bato',
    'Some fish are high in purines or protein. Ask your doctor how much fish is right for you.',
    'Ang ibang isda ay mataas sa purine o protina. Itanong sa doktor kung gaano karaming isda ang angkop sa iyo.',
  ),
  _Entry(
    Icons.health_and_safety_outlined,
    'Other health conditions',
    'Iba pang kondisyong medikal',
    'This app cannot tell if a fish is right for your health. Follow the advice of your doctor.',
    'Hindi masasabi ng app na ito kung angkop ang isda sa kalusugan mo. Sundin ang payo ng doktor mo.',
  ),
];

/// "Food safety & cautions": Precautions tab + "Who should be careful" tab.
class FoodSafetyScreen extends StatefulWidget {
  /// 0 = Precautions, 1 = Who should be careful
  final int initialTab;
  const FoodSafetyScreen({super.key, this.initialTab = 0});

  @override
  State<FoodSafetyScreen> createState() => _FoodSafetyScreenState();
}

class _FoodSafetyScreenState extends State<FoodSafetyScreen> {
  late int _tab = widget.initialTab;

  Widget _chip(String label, int value) {
    final pal = context.pal;
    final selected = _tab == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      backgroundColor: pal.surface.withValues(alpha: 0.9),
      selectedColor: AppColors.accent,
      side: BorderSide.none,
      labelStyle: TextStyle(
        color: selected ? Colors.white : pal.text,
        fontWeight: FontWeight.w600,
      ),
      onSelected: (_) => setState(() => _tab = value),
    );
  }

  Widget _entryCard(_Entry e) {
    final pal = context.pal;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: pal.surface.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: pal.link.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(e.icon, color: pal.link, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.pick(e.titleEn, e.titleTl),
                  style: TextStyle(
                    color: pal.text,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.pick(e.bodyEn, e.bodyTl),
                  style: TextStyle(color: pal.text, fontSize: 13, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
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

  Widget _sources() {
    final pal = context.pal;
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: pal.surface.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.pick('Sources', 'Mga pinagkunan'),
            style: TextStyle(
              color: pal.text,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          SelectableText(
            'FDA: Selecting and Serving Fresh and Frozen Seafood Safely\n'
            'https://www.fda.gov/food/buy-store-serve-safe-food/selecting-and-serving-fresh-and-frozen-seafood-safely\n\n'
            'FDA/EPA: Advice about Eating Fish\n'
            'https://www.fda.gov/food/consumers/advice-about-eating-fish',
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final entries = _tab == 0 ? _precautions : _cautions;

    return UnderwaterBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            context.pick('Food safety & cautions', 'Kaligtasan sa pagkain'),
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
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _chip(context.pick('Precautions', 'Pag-iingat'), 0),
                  _chip(
                    context.pick(
                      'Who should be careful',
                      'Sino ang dapat mag-ingat',
                    ),
                    1,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (_tab == 1)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: pal.surface.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    context.pick(
                      'Some people should limit certain fish or avoid raw or undercooked fish. If you are not sure, ask a doctor or dietitian.',
                      'Ang ilang tao ay dapat limitahan ang ilang isda o umiwas sa hilaw o kulang-lutong isda. Kung hindi sigurado, magtanong sa doktor o dietitian.',
                    ),
                    style: TextStyle(
                      color: pal.text,
                      fontSize: 13,
                      height: 1.35,
                    ),
                  ),
                ),
              for (final e in entries) _entryCard(e),
              if (_tab == 0)
                _callout(
                  context.pick('Tip:', 'Tip:'),
                  context.pick(
                    'IsdaAI only estimates freshness from a photo. Always check the fish yourself: clear eyes, red or pink gills, firm flesh and a mild sea smell.',
                    'Tantiya lang ang resulta ng IsdaAI mula sa larawan. Suriin pa rin ang isda: malinaw na mata, pula o rosas na hasang, matigas na laman at banayad na amoy-dagat.',
                  ),
                  Icons.lightbulb_outline_rounded,
                )
              else
                _callout(
                  context.pick('Note:', 'Paalala:'),
                  context.pick(
                    'These are general reminders for everyone. They do not replace the advice of your doctor.',
                    'Pangkalahatang paalala ito para sa lahat. Hindi nito pinapalitan ang payo ng doktor mo.',
                  ),
                  Icons.info_outline_rounded,
                ),
              _sources(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small card that opens the Food safety screen. Used on the recipe screens.
class FoodSafetyLink extends StatelessWidget {
  final String? message;
  final int tab;
  const FoodSafetyLink({super.key, this.message, this.tab = 0});

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Material(
      color: pal.surface.withValues(alpha: 0.95),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => FoodSafetyScreen(initialTab: tab)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.health_and_safety_rounded,
                  color: AppColors.accent,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.pick(
                        'Food safety & cautions',
                        'Kaligtasan sa pagkain',
                      ),
                      style: TextStyle(
                        color: pal.text,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      message ??
                          context.pick(
                            'Handling, cooking and who should be careful',
                            'Paghawak, pagluluto at sino ang dapat mag-ingat',
                          ),
                      style: TextStyle(color: pal.muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: pal.muted),
            ],
          ),
        ),
      ),
    );
  }
}

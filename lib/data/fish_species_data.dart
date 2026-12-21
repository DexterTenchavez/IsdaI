/// The six fish species IsdaAI supports (SRS FR-08, FR-32).
/// Used by the species picker on the camera screen, Fish Info & Guide and the
/// Fish Details screen (fish_detail_screen.dart).
///
/// Photos live in assets/fish_images/ (the folder is declared in pubspec.yaml).
/// The file names are case-sensitive on Android. If a photo is missing or the
/// name is wrong, the screen shows a fish icon instead.
///
/// Every field after [imageAsset] is optional. The Fish Details screen hides
/// any row or section that has no data, so you can fill them in one by one.

/// A text in English and Tagalog.
class Bi {
  final String en;
  final String tl;
  const Bi(this.en, this.tl);
}

/// Icon shown on a note card. The screen turns each one into a Material icon.
enum NoteIcon {
  protein,
  heart,
  vitamin,
  cold,
  clean,
  cook,
  bones,
  smell,
  histamine,
  allergy,
  pregnancy,
  gout,
  kidney,
  general,
}

/// One card in Benefits, Precautions or Contraindications.
class FishNote {
  final NoteIcon icon;
  final Bi title;
  final Bi detail;
  const FishNote(this.icon, this.title, this.detail);
}

class FishSpecies {
  final String name; // must match the labels / recipe species names
  final String? englishName;
  final String descEn;
  final String descTl;
  final String? imageAsset;

  // ---- Fish Details (same sections as Fish2Dish) ----
  final String? scientificName;
  final String? family;
  final Bi? classification;
  final Bi? habitat;
  final Bi? origin;
  final Bi? size;
  final String? source;

  final List<FishNote> benefits;
  final Bi? precautionsIntro;
  final List<FishNote> precautions;
  final List<FishNote> contraindications;

  const FishSpecies({
    required this.name,
    required this.descEn,
    required this.descTl,
    this.englishName,
    this.imageAsset,
    this.scientificName,
    this.family,
    this.classification,
    this.habitat,
    this.origin,
    this.size,
    this.source,
    this.benefits = const [],
    this.precautionsIntro,
    this.precautions = const [],
    this.contraindications = const [],
  });
}

/// Links shown in "Sources" on the Fish Details screen.
const List<String> fishInfoSources = [
  'FDA: Selecting and Serving Fresh and Frozen Seafood Safely\n'
      'https://www.fda.gov/food/buy-store-serve-safe-food/selecting-and-serving-fresh-and-frozen-seafood-safely',
  'FDA/EPA: Advice about Eating Fish\n'
      'https://www.fda.gov/food/consumers/advice-about-eating-fish',
  'FishBase: species information\n'
      'https://fishbase.org',
  'FishSource: Indian mackerel (alumahan) profile and local names\n'
      'https://fishsource.org/stock_page/2531',
];

// ============================================================================
// Shared notes (reused by several species)
// ============================================================================

// ---- Benefits ----
const FishNote _protein = FishNote(
  NoteIcon.protein,
  Bi('Good source of protein', 'Mainam na pinagkukunan ng protina'),
  Bi(
    'Fish provides protein that the body uses to build and repair tissue.',
    'May protinang ginagamit ng katawan sa pagbuo at pag-aayos ng tisyu ang isda.',
  ),
);

const FishNote _seaMinerals = FishNote(
  NoteIcon.vitamin,
  Bi('Vitamins and minerals', 'Mga bitamina at mineral'),
  Bi(
    'Fish generally supplies B vitamins and minerals such as phosphorus and selenium. Fish from the sea also supply iodine.',
    'Karaniwang may bitamina B at mga mineral gaya ng phosphorus at selenium ang isda. May iodine din ang isdang galing sa dagat.',
  ),
);

// ---- Precautions ----
const FishNote _keepCold = FishNote(
  NoteIcon.cold,
  Bi('Keep fish cold', 'Panatilihing malamig ang isda'),
  Bi(
    'Put fish in the refrigerator or on ice soon after buying it. Do not leave it in a warm place for a long time.',
    'Ilagay sa ref o sa yelo ang isda pagkabili. Huwag itong iwan sa mainit na lugar nang matagal.',
  ),
);

const FishNote _keepSeparate = FishNote(
  NoteIcon.clean,
  Bi('Keep raw fish separate', 'Ihiwalay ang hilaw na isda'),
  Bi(
    'Use a separate board and knife for raw fish. Wash your hands, tools and counter with soap and water after touching it.',
    'Gumamit ng hiwalay na sangkalan at kutsilyo para sa hilaw na isda. Maghugas ng kamay, gamit at mesa gamit ang sabon at tubig pagkatapos humawak nito.',
  ),
);

const FishNote _cookWell = FishNote(
  NoteIcon.cook,
  Bi('Cook it well', 'Lutuin nang husto'),
  Bi(
    'Cook fish until the thickest part reaches 63 °C (145 °F). The flesh should look opaque and flake easily.',
    'Lutuin ang isda hanggang umabot sa 63 °C (145 °F) ang pinakamakapal na bahagi. Dapat hindi na transparent ang laman at madaling matuklap.',
  ),
);

const FishNote _checkBones = FishNote(
  NoteIcon.bones,
  Bi('Check for bones', 'Tingnan kung may tinik'),
  Bi(
    'Check carefully for small bones before serving, especially for children and older adults.',
    'Suriing mabuti ang maliliit na tinik bago ihain, lalo na para sa mga bata at nakatatanda.',
  ),
);

const FishNote _smellTouch = FishNote(
  NoteIcon.smell,
  Bi('Smell and touch', 'Amuyin at hawakan'),
  Bi(
    'Do not cook or eat fish that smells sour, sharp or like ammonia, or that feels slimy or sticky.',
    'Huwag lutuin o kainin ang isdang maasim, matapang o amoy-ammonia ang amoy, o malagkit at madulas ang pakiramdam.',
  ),
);

// ---- Contraindications ----
const FishNote _allergy = FishNote(
  NoteIcon.allergy,
  Bi('Fish allergy', 'May allergy sa isda'),
  Bi(
    'Fish is a common food allergen. If you or your child is allergic to fish, avoid it and ask a doctor before trying a new fish. If hives, swelling or trouble breathing appear, get medical help right away.',
    'Karaniwang allergen ang isda. Kung ikaw o ang anak mo ay may allergy sa isda, iwasan ito at magtanong muna sa doktor bago sumubok ng bagong isda. Kung magkaroon ng pantal, pamamaga o hirap sa paghinga, humingi agad ng tulong medikal.',
  ),
);

const FishNote _pregnancy = FishNote(
  NoteIcon.pregnancy,
  Bi('Pregnant or breastfeeding', 'Buntis o nagpapasuso'),
  Bi(
    'Mercury levels differ from fish to fish, and this fish may not be rated in the FDA and EPA advice. Cook it fully, avoid raw or undercooked fish, and ask your doctor how often to eat it.',
    'Magkakaiba ang mercury sa bawat isda, at maaaring hindi nakalista ang isdang ito sa payo ng FDA at EPA. Lutuin ito nang husto, iwasan ang hilaw o kulang-lutong isda, at itanong sa doktor kung gaano kadalas ito puwedeng kainin.',
  ),
);

const FishNote _pregnancyTilapia = FishNote(
  NoteIcon.pregnancy,
  Bi('Pregnant or breastfeeding', 'Buntis o nagpapasuso'),
  Bi(
    'Tilapia is on the FDA and EPA lower-mercury Best Choices list. Cook it fully, avoid raw or undercooked fish, and ask your doctor how much is right for you.',
    'Kasama ang tilapia sa listahan ng FDA at EPA ng mga Best Choices na mababa sa mercury. Lutuin ito nang husto, iwasan ang hilaw o kulang-lutong isda, at itanong sa doktor kung gaano karami ang angkop sa iyo.',
  ),
);

const FishNote _gout = FishNote(
  NoteIcon.gout,
  Bi('Gout or high uric acid', 'Gout o mataas na uric acid'),
  Bi(
    'Some fish, especially oily fish and small fish eaten whole, are higher in purines, which can raise uric acid. Ask your doctor how much fish is right for you.',
    'Ang ibang isda, lalo na ang mamantikang isda at maliliit na isdang kinakain nang buo, ay mataas sa purine na maaaring magpataas ng uric acid. Itanong sa doktor kung gaano karaming isda ang angkop sa iyo.',
  ),
);

const FishNote _goutOily = FishNote(
  NoteIcon.gout,
  Bi('Gout or high uric acid', 'Gout o mataas na uric acid'),
  Bi(
    'Oily fish such as mackerel can be higher in purines, which can raise uric acid. Ask your doctor how much is right for you.',
    'Ang mamantikang isda gaya ng mackerel ay maaaring mataas sa purine na maaaring magpataas ng uric acid. Itanong sa doktor kung gaano karami ang angkop sa iyo.',
  ),
);

const FishNote _kidney = FishNote(
  NoteIcon.kidney,
  Bi('Kidney problems', 'Sakit sa bato'),
  Bi(
    'Fish is a high-protein food. If you have kidney problems, ask your doctor how much fish is right for you.',
    'Mataas sa protina ang isda. Kung may sakit ka sa bato, itanong sa doktor kung gaano karaming isda ang angkop sa iyo.',
  ),
);

const FishNote _general = FishNote(
  NoteIcon.general,
  Bi('Other health conditions', 'Iba pang kondisyong medikal'),
  Bi(
    'This app cannot tell if a fish is right for your health. Follow the advice of your doctor.',
    'Hindi masasabi ng app na ito kung angkop ang isda sa kalusugan mo. Sundin ang payo ng doktor mo.',
  ),
);

// ============================================================================
// The six species
// ============================================================================

const List<FishSpecies> supportedSpecies = [
  FishSpecies(
    name: 'Bangus',
    englishName: 'Milkfish',
    imageAsset: 'assets/fish_images/Bangus.jpg',
    descEn:
        'The national fish of the Philippines. Silvery body, widely farmed in ponds and pens and sold fresh in markets. Often fried, grilled, or cooked as sinigang.',
    descTl:
        'Ang pambansang isda ng Pilipinas. Pilak ang katawan, karaniwang inaalagaan sa palaisdaan at ibinebenta sa palengke. Madalas iprito, iihaw, o gawing sinigang.',
    scientificName: 'Chanos chanos',
    family: 'Chanidae (milkfishes)',
    classification: Bi(
      'Brackish and Salt Water Fish',
      'Isdang maalat-alat at tubig-alat',
    ),
    habitat: Bi(
      'Coastal sea and brackish water. Farmed in ponds, pens and cages.',
      'Dagat sa baybayin at maalat-alat na tubig. Inaalagaan sa palaisdaan, pen at kulungan.',
    ),
    origin: Bi(
      'Indo-Pacific. Widely farmed in the Philippines.',
      'Indo-Pacific. Malawakang inaalagaan sa Pilipinas.',
    ),
    size: Bi(
      'Farmed fish are usually sold at about 250 to 500 g.',
      'Karaniwang ibinebenta ang inaalagaang bangus na nasa 250 hanggang 500 g.',
    ),
    source: 'FishBase',
    benefits: [
      _protein,
      FishNote(
        NoteIcon.heart,
        Bi('Omega-3 fats', 'Omega-3 na taba'),
        Bi(
          'Bangus is a fatty fish. It contains omega-3 fatty acids, which are linked to heart health when fish is eaten regularly as part of a balanced diet.',
          'Mataba ang bangus. May omega-3 fatty acids ito na iniuugnay sa kalusugan ng puso kapag regular na kinakain ang isda bilang bahagi ng balanseng pagkain.',
        ),
      ),
      _seaMinerals,
    ],
    precautionsIntro: Bi(
      'Bangus is easy to cook, but handle it safely and watch for its many fine bones.',
      'Madaling lutuin ang bangus, pero hawakan ito nang ligtas at mag-ingat sa maraming maliliit na tinik nito.',
    ),
    precautions: [
      _keepCold,
      FishNote(
        NoteIcon.bones,
        Bi('Many fine bones', 'Maraming maliliit na tinik'),
        Bi(
          'Bangus has many small, forked bones in the flesh. Remove them carefully or buy deboned bangus, especially for children and older adults.',
          'Maraming maliliit at sanga-sangang tinik ang bangus sa laman nito. Tanggalin ito nang mabuti o bumili ng walang tinik na bangus, lalo na para sa mga bata at nakatatanda.',
        ),
      ),
      _cookWell,
      _keepSeparate,
    ],
    contraindications: [_allergy, _pregnancy, _gout, _kidney, _general],
  ),
  FishSpecies(
    name: 'Tilapia',
    imageAsset: 'assets/fish_images/Tilapia.jpg',
    descEn:
        'A freshwater fish widely farmed in ponds and cages. Mild-tasting and common in local markets. Often fried, grilled, or cooked in sweet and sour sauce.',
    descTl:
        'Isdang tabang na karaniwang inaalagaan sa palaisdaan at kulungan. Banayad ang lasa at karaniwan sa palengke. Madalas iprito, iihaw, o lutuin sa agridulce.',
    // The farmed tilapia is most often the Nile tilapia (O. niloticus), but
    // hybrids are common, so the genus is used.
    scientificName: 'Oreochromis spp.',
    family: 'Cichlidae (cichlids)',
    classification: Bi('Fresh Water Fish', 'Isdang tabang'),
    habitat: Bi(
      'Fresh water, and it also tolerates brackish water. Farmed in ponds and cages.',
      'Tubig-tabang, at kaya rin nito ang maalat-alat na tubig. Inaalagaan sa palaisdaan at kulungan.',
    ),
    origin: Bi(
      'Native to Africa. Introduced to the Philippines and now widely farmed.',
      'Katutubo sa Africa. Dinala sa Pilipinas at malawakan na ngayong inaalagaan.',
    ),
    size: Bi(
      'Farmed fish are usually sold at about 200 to 500 g.',
      'Karaniwang ibinebenta ang inaalagaang tilapia na nasa 200 hanggang 500 g.',
    ),
    source: 'FishBase',
    benefits: [
      FishNote(
        NoteIcon.heart,
        Bi('Lean white fish', 'Payat na puting isda'),
        Bi(
          'Tilapia is a lean fish: high in protein and low in fat.',
          'Payat na isda ang tilapia: mataas sa protina at mababa sa taba.',
        ),
      ),
      _protein,
      FishNote(
        NoteIcon.vitamin,
        Bi('Vitamins and minerals', 'Mga bitamina at mineral'),
        Bi(
          'Tilapia is a source of vitamin B12, niacin, phosphorus and selenium.',
          'Pinagkukunan ang tilapia ng bitamina B12, niacin, phosphorus at selenium.',
        ),
      ),
    ],
    precautionsIntro: Bi(
      'Handle and cook tilapia safely.',
      'Hawakan at lutuin nang ligtas ang tilapia.',
    ),
    precautions: [_keepCold, _cookWell, _checkBones, _keepSeparate],
    contraindications: [_allergy, _pregnancyTilapia, _gout, _kidney, _general],
  ),
  FishSpecies(
    name: 'Andohaw',
    // Anduhaw / anduhao is a Visayan name for the Indian mackerel (alumahan).
    englishName: 'Indian mackerel',
    imageAsset: 'assets/fish_images/Anduhaw.jpg',
    descEn:
        'A mackerel-type fish with a slim, streamlined body. Often cooked fried, in coconut milk, or as fish steak.',
    descTl:
        'Isdang katulad ng mackerel na may balingkinitan at makinis na katawan. Madalas iprito, iluto sa gata, o gawing fish steak.',
    scientificName: 'Rastrelliger kanagurta',
    family: 'Scombridae (mackerels and tunas)',
    classification: Bi('Salt Water Fish', 'Isdang tubig-alat'),
    habitat: Bi(
      'Coastal sea water. Swims in schools.',
      'Tubig-alat sa baybayin. Lumalangoy nang pangkat.',
    ),
    origin: Bi(
      'Indo-West Pacific, including Philippine waters.',
      'Indo-West Pacific, kasama ang katubigan ng Pilipinas.',
    ),
    size: Bi(
      'Commonly about 20 to 25 cm, up to about 35 cm.',
      'Karaniwang nasa 20 hanggang 25 cm, hanggang mga 35 cm.',
    ),
    source: 'FishBase, FishSource',
    benefits: [
      FishNote(
        NoteIcon.heart,
        Bi('Omega-3 fats', 'Omega-3 na taba'),
        Bi(
          'Mackerel is an oily fish and a good source of omega-3 fatty acids, which are linked to heart health when fish is eaten regularly as part of a balanced diet.',
          'Mamantika ang mackerel at mainam na pinagkukunan ng omega-3 fatty acids na iniuugnay sa kalusugan ng puso kapag regular na kinakain ang isda bilang bahagi ng balanseng pagkain.',
        ),
      ),
      _protein,
      _seaMinerals,
    ],
    precautionsIntro: Bi(
      'Mackerel spoils fast when it is warm, so keep it cold from the moment you buy it.',
      'Mabilis masira ang mackerel kapag mainit, kaya panatilihin itong malamig pagkabili pa lang.',
    ),
    precautions: [
      FishNote(
        NoteIcon.histamine,
        Bi(
          'Keep it ice cold (histamine)',
          'Panatilihing napakalamig (histamine)',
        ),
        Bi(
          'Mackerel and other fish of the same family can build up histamine if they stay warm after being caught. Cooking does not remove it, and it can cause scombroid poisoning with flushing, headache, rash and stomach upset. Ice the fish quickly and do not eat fish that tastes peppery or sharp.',
          'Ang mackerel at iba pang isdang kauri nito ay maaaring magkaroon ng histamine kapag nanatiling mainit pagkahuli. Hindi ito naaalis ng pagluluto at maaari itong magdulot ng scombroid poisoning na may pamumula ng balat, sakit ng ulo, pantal at sakit ng tiyan. Lagyan agad ng yelo ang isda at huwag kainin kung maanghang o matalas ang lasa.',
        ),
      ),
      _cookWell,
      _keepSeparate,
      _smellTouch,
    ],
    contraindications: [_allergy, _pregnancy, _goutOily, _kidney, _general],
  ),
  FishSpecies(
    name: 'Timbungan',
    // TODO: "Timbungan" is a local name used for goatfishes (family Mullidae).
    // Confirm the exact species with your adviser, then fill in scientificName
    // and size.
    englishName: 'Goatfish',
    imageAsset: 'assets/fish_images/Timbungan.jpg',
    descEn:
        'A fish commonly sold in the markets of Trinidad, Bohol. Often cooked as paksiw, fried, or in coconut milk.',
    descTl:
        'Isdang karaniwang ibinebenta sa mga palengke ng Trinidad, Bohol. Madalas gawing paksiw, iprito, o iluto sa gata.',
    family: 'Mullidae (goatfishes)',
    classification: Bi('Salt Water Fish', 'Isdang tubig-alat'),
    habitat: Bi(
      'Sea water. Goatfish usually feed along sandy or muddy bottoms and reefs.',
      'Tubig-alat. Karaniwang naghahanap ng pagkain ang goatfish sa mabuhangin o maputik na ilalim at sa bahura.',
    ),
    source: 'Philippine local-name references (family level)',
    benefits: [_protein, _seaMinerals],
    precautionsIntro: Bi(
      'Handle and cook timbungan safely.',
      'Hawakan at lutuin nang ligtas ang timbungan.',
    ),
    precautions: [_keepCold, _cookWell, _checkBones, _keepSeparate],
    contraindications: [_allergy, _pregnancy, _gout, _kidney, _general],
  ),
  FishSpecies(
    name: 'Silay',
    // Silay / bisugo is the local name of several threadfin breams
    // (genus Nemipterus), so the genus is used.
    englishName: 'Threadfin bream',
    imageAsset: 'assets/fish_images/Silay.jpg',
    descEn:
        'Also called bisugo. Often fried, stewed in vinegar (paksiw), or dried as daing for breakfast.',
    descTl:
        'Tinatawag ding bisugo. Madalas iprito, gawing paksiw, o patuyuin bilang daing na pang-almusal.',
    scientificName: 'Nemipterus spp.',
    family: 'Nemipteridae (threadfin breams)',
    classification: Bi('Salt Water Fish', 'Isdang tubig-alat'),
    habitat: Bi(
      'Sea water. Lives near sandy or muddy sea bottoms.',
      'Tubig-alat. Naninirahan malapit sa mabuhangin o maputik na ilalim ng dagat.',
    ),
    origin: Bi(
      'Western Pacific, including the Philippines.',
      'Kanlurang Pacific, kasama ang Pilipinas.',
    ),
    size: Bi(
      'Commonly about 15 to 20 cm.',
      'Karaniwang nasa 15 hanggang 20 cm.',
    ),
    source: 'FAO species catalogue, FishBase',
    benefits: [
      FishNote(
        NoteIcon.heart,
        Bi('Lean white flesh', 'Payat na puting laman'),
        Bi(
          'Silay has lean white flesh: high in protein and low in fat.',
          'Payat at puti ang laman ng silay: mataas sa protina at mababa sa taba.',
        ),
      ),
      _protein,
      _seaMinerals,
    ],
    precautionsIntro: Bi(
      'Handle and cook silay safely.',
      'Hawakan at lutuin nang ligtas ang silay.',
    ),
    precautions: [
      _keepCold,
      FishNote(
        NoteIcon.bones,
        Bi('Sharp fin spines', 'Matutulis na tinik sa palikpik'),
        Bi(
          'Silay has sharp spines on its fins. Handle it carefully when cleaning.',
          'May matutulis na tinik sa palikpik ang silay. Mag-ingat sa paghawak at paglilinis nito.',
        ),
      ),
      _cookWell,
      _checkBones,
    ],
    contraindications: [_allergy, _pregnancy, _gout, _kidney, _general],
  ),
  FishSpecies(
    name: 'Carabalyas',
    // TODO: "Karabalyas" is listed among the local names of scads (family
    // Carangidae). Confirm the exact species with your adviser, then fill in
    // scientificName and size.
    englishName: 'Scad',
    imageAsset: 'assets/fish_images/Carabalyas.jpg',
    descEn:
        'A fish commonly sold in the markets of Trinidad, Bohol. Often cooked as paksiw, fried, or in coconut milk.',
    descTl:
        'Isdang karaniwang ibinebenta sa mga palengke ng Trinidad, Bohol. Madalas gawing paksiw, iprito, o iluto sa gata.',
    family: 'Carangidae (scads and jacks)',
    classification: Bi('Salt Water Fish', 'Isdang tubig-alat'),
    habitat: Bi(
      'Sea water. Scads usually swim in schools.',
      'Tubig-alat. Karaniwang lumalangoy nang pangkat ang scad.',
    ),
    source: 'Philippine local-name references (family level)',
    benefits: [_protein, _seaMinerals],
    precautionsIntro: Bi(
      'Scads spoil fast when they are warm, so keep carabalyas cold from the moment you buy it.',
      'Mabilis masira ang scad kapag mainit, kaya panatilihing malamig ang carabalyas pagkabili pa lang.',
    ),
    precautions: [
      FishNote(
        NoteIcon.histamine,
        Bi(
          'Keep it ice cold (histamine)',
          'Panatilihing napakalamig (histamine)',
        ),
        Bi(
          'Some scads and jacks can also form histamine when they stay warm. Cooking does not remove it. Ice the fish quickly and do not eat fish that tastes peppery or sharp.',
          'Ang ilang scad at jack ay maaari ring magkaroon ng histamine kapag nanatiling mainit. Hindi ito naaalis ng pagluluto. Lagyan agad ng yelo ang isda at huwag kainin kung maanghang o matalas ang lasa.',
        ),
      ),
      _cookWell,
      _checkBones,
      _keepSeparate,
    ],
    contraindications: [_allergy, _pregnancy, _gout, _kidney, _general],
  ),
];

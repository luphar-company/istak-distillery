// Catalogue content for the Istak app, mirrored from the website (js/data.js).

import 'dart:ui' show Color;

class Volume {
  final String label;
  final int price; // AMD
  const Volume(this.label, this.price);
}

class Product {
  final String id;
  final String name;
  final String familyId;
  final String image;
  final int abv;
  final List<Volume> sizes;
  final String text;
  final bool limited;

  const Product({
    required this.id,
    required this.name,
    required this.familyId,
    required this.image,
    required this.abv,
    required this.sizes,
    required this.text,
    this.limited = false,
  });

  int get fromPrice => sizes.map((s) => s.price).reduce((a, b) => a < b ? a : b);
  Family get family => Catalog.family(familyId);

  /// Soft backdrop colour and deeper accent, taken from each bottle's label.
  Color get tint => Color(_tints[id]![0]);
  Color get accent => Color(_tints[id]![1]);
  bool get darkStage => limited;
}

const _tints = <String, List<int>>{
  'botanical': [0xFFE3E9D9, 0xFF5E7A3A],
  'bar': [0xFFE8E6E0, 0xFF8A7A55],
  'mandarin': [0xFFF6E2CF, 0xFFC46A22],
  'christmas': [0xFFF1DCD8, 0xFFA8322D],
  'tigran': [0xFF1C1917, 0xFF8FB3C9],
  'wheat': [0xFFDCECEF, 0xFF1F94A8],
  'barley': [0xFFF7E8CF, 0xFFD9800F],
  'maltmix': [0xFFF4DEDA, 0xFFC93324],
  'nightlife': [0xFFE4E4E8, 0xFF55565E],
  'vsop': [0xFFF3E3C8, 0xFFB8741A],
  'xo': [0xFFF1DACB, 0xFFA2401C],
};

class Family {
  final String id;
  final String name;
  final String short;
  final String medium;
  final String intro;
  final String photo;
  const Family({
    required this.id,
    required this.name,
    required this.short,
    required this.medium,
    required this.intro,
    required this.photo,
  });
}

class Cocktail {
  final String name;
  final String note;
  final String image;
  final String base;
  final List<List<String>> items;
  final String method;
  const Cocktail(this.name, this.note, this.image, this.base, this.items, this.method);
}

class Catalog {
  static const address = 'Republic Square 1, Yerevan, Armenia';
  static const email = 'sales@istakdistillery.net';
  static const phone = '+374 44 166 446';
  static const phoneHref = '+37444166446';
  static const hours = [
    ['Monday – Thursday', '09:00 – 22:00'],
    ['Friday', '09:00 – 23:00'],
    ['Saturday', '10:00 – 23:00'],
    ['Sunday', '12:00 – 20:00'],
  ];

  static const families = [
    Family(
      id: 'gin',
      name: '202 Dry Gin',
      short: 'Gin',
      medium: 'Juniper · grain spirit · botanicals',
      intro:
          'Seventy percent grain-derived alpha spirit meets juniper for two weeks, until it turns the colour of tea. Distilled to 75%, softened with filtered water, then finished with selected botanicals and rested for two to four weeks.',
      photo: 'assets/photos/p-gin-arch.webp',
    ),
    Family(
      id: 'vodka',
      name: 'Istak Vodka',
      short: 'Vodka',
      medium: 'Wheat & barley malt · spring water',
      intro:
          'Malted grain mash ferments naturally for three to five days, is distilled in copper rectification stills to 96.6% alpha spirit, filtered through charcoal and brought to 40% with spring water.',
      photo: 'assets/photos/p-copper-stills.webp',
    ),
    Family(
      id: 'brandy',
      name: 'Sharlie Apple Brandy',
      short: 'Brandy',
      medium: 'Armenian apples · oak · cellar time',
      intro:
          'Where Istak began, in 2015. Freshly pressed Armenian apple juice ferments for three to five days, is double-distilled in copper, then rests in oak in a dedicated cellar.',
      photo: 'assets/photos/p-cellar.webp',
    ),
  ];

  static const edition = Product(
    id: 'tigran',
    name: '202 × Tigran Tsitoghtsyan',
    familyId: 'gin',
    image: 'assets/bottles/b-tigran.webp',
    abv: 38,
    limited: true,
    sizes: [Volume('0.5 L', 26500)],
    text:
        'A limited edition of 202 Dry Gin dressed in the work of Armenian artist Tigran Tsitoghtsyan. Grain alpha spirit and juniper, distilled to 75%, brought to 38% and finished with unique botanicals, rested two to four weeks.',
  );

  static const products = [
    Product(
      id: 'botanical', name: 'Botanical Gin', familyId: 'gin', image: 'assets/bottles/b-botanical.webp', abv: 42,
      sizes: [Volume('0.5 L', 13000), Volume('0.7 L', 16000), Volume('1 L', 19000)],
      text:
          'The base of 202 Botanical Gin is 70% grain-derived alpha spirit, to which juniper is added. After two weeks the mixture takes on a tea-like hue and is distilled into a 75% spirit, then diluted with filtered water to 42% — the foundation of 202. In the final stage, carefully selected botanicals are added.',
    ),
    Product(
      id: 'bar', name: 'Bar Edition', familyId: 'gin', image: 'assets/bottles/b-bar.webp', abv: 42,
      sizes: [Volume('0.5 L', 7200), Volume('0.7 L', 8100), Volume('1 L', 10500)],
      text:
          'The first personalisable gin in Armenia. Grain alpha spirit and juniper, distilled to 75% and brought down to 42%, then finished with selected botanicals and rested two to four weeks. Its matte surface is made to be written on — names, drawings, wishes, dates.',
    ),
    Product(
      id: 'mandarin', name: 'Mandarin Gin', familyId: 'gin', image: 'assets/bottles/b-mandarin.webp', abv: 38,
      sizes: [Volume('0.5 L', 12500), Volume('0.7 L', 14000), Volume('1 L', 15500)],
      text:
          'Made from 70% grain-based alpha spirit with added juniper. After two weeks the mixture develops a tea-like colour and is distilled to 75%, then diluted to 38%. Finished with mandarin and unique botanicals, it rests two to four weeks to develop its distinctive flavour and aroma.',
    ),
    Product(
      id: 'christmas', name: 'Christmas Gin', familyId: 'gin', image: 'assets/bottles/b-christmas.webp', abv: 38,
      sizes: [Volume('0.7 L', 12000), Volume('1 L', 13200)],
      text:
          'Grain alpha spirit infused with juniper for two weeks, distilled into a 75% spirit and diluted with filtered water to 38%. Premium botanicals shape its festive character. Bottles can be personalised with a name or logo — an exclusive personal or corporate gift.',
    ),
    edition,
    Product(
      id: 'wheat', name: 'Wheat Malt', familyId: 'vodka', image: 'assets/bottles/b-wheat.webp', abv: 40,
      sizes: [Volume('0.5 L', 6100), Volume('0.75 L', 9000), Volume('1 L', 11750)],
      text:
          'Crafted from high-quality wheat malt. Naturally fermented, copper-rectified to 96.6% alpha spirit, filtered and diluted with spring water to 40%.',
    ),
    Product(
      id: 'barley', name: 'Barley Malt', familyId: 'vodka', image: 'assets/bottles/b-barley.webp', abv: 40,
      sizes: [Volume('0.5 L', 6800), Volume('0.75 L', 10000), Volume('1 L', 12500)],
      text:
          'A premium vodka of barley malt, for rich flavour and exceptional purity. The mash ferments naturally for 3–5 days, is distilled in copper rectification stills to 96.6% alpha spirit, then passes through seven-stage charcoal filtration before spring water brings it to 40%.',
    ),
    Product(
      id: 'maltmix', name: 'Malt Mix', familyId: 'vodka', image: 'assets/bottles/b-maltmix.webp', abv: 40,
      sizes: [Volume('0.5 L', 7900), Volume('1 L', 15500)],
      text:
          'A blend of wheat and barley malts for a balanced, layered flavour. The cooled mash ferments naturally for 3–5 days, is distilled in copper stills to 96.6%, purified by three-stage charcoal filtration and diluted with spring water to 40%.',
    ),
    Product(
      id: 'nightlife', name: 'Night Life', familyId: 'vodka', image: 'assets/bottles/b-nightlife.webp', abv: 40,
      sizes: [Volume('1 L', 22500)],
      text:
          'Wheat malt, naturally fermented for 3–5 days and distilled in copper rectification stills to 96.6% alpha spirit. Seven-stage charcoal filtration; spring water to 40%.',
    ),
    Product(
      id: 'vsop', name: 'Sharlie VSOP', familyId: 'brandy', image: 'assets/bottles/b-vsop.webp', abv: 40,
      sizes: [Volume('0.7 L', 14500)],
      text:
          'Made from high-quality Armenian apples. Freshly pressed juice ferments naturally for 3 to 5 days, then is double-distilled in copper stills to 70–77%. The spirit is aged in oak barrels in a special cellar and brought to 40% with crystal-clear spring water.',
    ),
    Product(
      id: 'xo', name: 'Sharlie XO', familyId: 'brandy', image: 'assets/bottles/b-xo.webp', abv: 40,
      sizes: [Volume('0.7 L', 19900)],
      text:
          'Crafted from high-quality Armenian apples. Natural fermentation, double distillation in copper to 70–77%, long maturation in oak in a special cellar, finally softened with spring water to the ideal 40%.',
    ),
  ];

  static const cocktails = [
    Cocktail('Yerevan Sunset', 'The sour one', 'assets/cocktails/c-sour.webp', '202 Mandarin Gin',
        [['50 ml', '202 Mandarin Gin'], ['15 ml', 'Orange liqueur'], ['15 ml', 'Fresh lime'], ['100 ml', 'Grapefruit tonic']],
        'Build over ice in a mixing glass, stir well and strain into a narrow glass.'),
    Cocktail('Stress Detox', 'Jasmine & lemongrass', 'assets/cocktails/c-spritz.webp', '202 Botanical Gin',
        [['50 ml', '202 Botanical Gin'], ['100 ml', 'Jasmine tea'], ['30 ml', 'Fresh lime'], ['20 ml', 'Lemongrass soda']],
        'Pour everything into a mixing glass with ice cubes. Stir well, then strain into a prepared narrow glass.'),
    Cocktail('Passion Light', 'A caipirinha, re-cut', 'assets/cocktails/c-caipirinha.webp', 'Istak Barley Malt',
        [['50 ml', 'Istak Barley Malt'], ['30 ml', 'Fresh lime'], ['20 ml', 'Passion fruit purée'], ['10 ml', 'Simple syrup']],
        'Pour all ingredients into a mixing glass with ice. Stir well and strain.'),
    Cocktail('Eastern Fizz', 'Long, bright, dry', 'assets/cocktails/c-fizz.webp', 'Istak Barley Malt',
        [['50 ml', 'Istak Barley Malt'], ['15 ml', 'Fresh lime'], ['100 ml', 'Lemongrass soda']],
        'Pour over ice, stir well and serve long.'),
    Cocktail('Old Sharlie', 'Apple brandy, slowly', 'assets/cocktails/c-oldsharlie.webp', 'Sharlie VSOP',
        [['50 ml', 'Sharlie VSOP'], ['4 dash', 'Angostura bitters'], ['2 tbsp', 'Maraschino']],
        'Stir with ice in a mixing glass and strain over a single large cube.'),
  ];

  static Family family(String id) => families.firstWhere((f) => f.id == id);
  static Product product(String id) => products.firstWhere((p) => p.id == id);
  static List<Product> inFamily(String id) => products.where((p) => p.familyId == id).toList();
}

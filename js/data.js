// Content for the Istak exhibition site. Edit here — the collection and cocktail list render from this file.
window.ISTAK = {
  contact: {
    address: 'Republic Square 1, Yerevan, Armenia',
    email: 'sales@istakdistillery.net',
    phone: '+374 44 166 446',
    phoneHref: '+37444166446',
    hours: [
      ['Mon — Thu', '09:00 — 22:00'],
      ['Friday', '09:00 — 23:00'],
      ['Saturday', '10:00 — 23:00'],
      ['Sunday', '12:00 — 20:00'],
    ],
  },

  families: [
    {
      id: 'gin',
      name: '202 Dry Gin',
      medium: 'Juniper · grain alpha spirit · botanicals',
      intro:
        'Seventy percent grain-derived alpha spirit meets juniper for two weeks, until it turns the colour of tea. Distilled to 75%, softened with filtered water, then finished with selected botanicals and rested for two to four weeks.',
      products: [
        {
          id: 'botanical', name: 'Botanical Gin', img: 'media/b-botanical.webp', abv: 42,
          sizes: [['0.5 L', 13000], ['0.7 L', 16000], ['1 L', 19000]],
          text: 'The base of 202 Botanical Gin is 70% grain-derived alpha spirit, to which juniper is added. After two weeks the mixture takes on a tea-like hue and is distilled into a 75% spirit, then diluted with filtered water to 42% — the foundation of 202. In the final stage, carefully selected botanicals are added.',
        },
        {
          id: 'bar', name: 'Bar Edition', img: 'media/b-bar.webp', abv: 42,
          sizes: [['0.5 L', 7200], ['0.7 L', 8100], ['1 L', 10500]],
          text: 'The first personalisable gin in Armenia. Grain alpha spirit and juniper, distilled to 75% and brought down to 42%, then finished with selected botanicals and rested two to four weeks. Its matte surface is made to be written on — names, drawings, wishes, dates.',
        },
        {
          id: 'mandarin', name: 'Mandarin Gin', img: 'media/b-mandarin.webp', abv: 38,
          sizes: [['0.5 L', 12500], ['0.7 L', 14000], ['1 L', 15500]],
          text: 'Made from 70% grain-based alpha spirit with added juniper. After two weeks the mixture develops a tea-like colour and is distilled to 75%, then diluted to 38%. Finished with mandarin and unique botanicals, it rests two to four weeks to develop its distinctive flavour and aroma.',
        },
        {
          id: 'christmas', name: 'Christmas Gin', img: 'media/b-christmas.webp', abv: 38,
          sizes: [['0.7 L', 12000], ['1 L', 13200]],
          text: 'Grain alpha spirit infused with juniper for two weeks, distilled into a 75% spirit and diluted with filtered water to 38%. Premium botanicals shape its festive character. Bottles can be personalised with a name or logo — an exclusive personal or corporate gift.',
        },
      ],
    },
    {
      id: 'vodka',
      name: 'Istak Vodka',
      medium: 'Wheat & barley malt · spring water',
      video: 'media/grain.mp4',
      intro:
        'Malted grain mash ferments naturally for three to five days, is distilled in copper rectification stills to 96.6% alpha spirit, filtered through charcoal and brought to 40% with spring water.',
      products: [
        {
          id: 'wheat', name: 'Wheat Malt', img: 'media/b-wheat.webp', abv: 40,
          sizes: [['0.5 L', 6100], ['0.75 L', 9000], ['1 L', 11750]],
          text: 'Crafted from high-quality wheat malt. Naturally fermented, copper-rectified to 96.6% alpha spirit, filtered and diluted with spring water to 40%.',
        },
        {
          id: 'barley', name: 'Barley Malt', img: 'media/b-barley.webp', abv: 40,
          sizes: [['0.5 L', 6800], ['0.75 L', 10000], ['1 L', 12500]],
          text: 'A premium vodka of barley malt, for rich flavour and exceptional purity. The mash ferments naturally for 3–5 days, is distilled in copper rectification stills to 96.6% alpha spirit, then passes through seven-stage charcoal filtration before spring water brings it to 40%.',
        },
        {
          id: 'maltmix', name: 'Malt Mix', img: 'media/b-maltmix.webp', abv: 40,
          sizes: [['0.5 L', 7900], ['1 L', 15500]],
          text: 'A blend of wheat and barley malts for a balanced, layered flavour. The cooled mash ferments naturally for 3–5 days, is distilled in copper stills to 96.6%, purified by three-stage charcoal filtration and diluted with spring water to 40%.',
        },
        {
          id: 'nightlife', name: 'Night Life', img: 'media/b-nightlife.webp', abv: 40,
          sizes: [['1 L', 22500]],
          text: 'Wheat malt, naturally fermented for 3–5 days and distilled in copper rectification stills to 96.6% alpha spirit. Seven-stage charcoal filtration; spring water to 40%.',
        },
      ],
    },
    {
      id: 'brandy',
      name: 'Sharlie Apple Brandy',
      medium: 'Armenian apples · oak · cellar time',
      image: 'media/p-cellar.webp',
      intro:
        'Where Istak began, in 2015. Freshly pressed Armenian apple juice ferments for three to five days, is double-distilled in copper, then rests in oak in a dedicated cellar.',
      products: [
        {
          id: 'vsop', name: 'Sharlie VSOP', img: 'media/b-vsop.webp', abv: 40,
          sizes: [['0.7 L', 14500]],
          text: 'Made from high-quality Armenian apples. Freshly pressed juice ferments naturally for 3 to 5 days, then is double-distilled in copper stills to 70–77%. The spirit is aged in oak barrels in a special cellar and brought to 40% with crystal-clear spring water.',
        },
        {
          id: 'xo', name: 'Sharlie XO', img: 'media/b-xo.webp', abv: 40,
          sizes: [['0.7 L', 19900]],
          text: 'Crafted from high-quality Armenian apples. Natural fermentation, double distillation in copper to 70–77%, long maturation in oak in a special cellar, finally softened with spring water to the ideal 40%.',
        },
      ],
    },
  ],

  edition: {
    id: 'tigran', name: '202 × Tigran Tsitoghtsyan', img: 'media/b-tigran.webp', abv: 38,
    sizes: [['0.5 L', 26500]],
    text: 'A limited edition of 202 Dry Gin dressed in the work of Armenian artist Tigran Tsitoghtsyan. Grain alpha spirit and juniper, distilled to 75%, brought to 38% and finished with unique botanicals, rested two to four weeks.',
  },

  cocktails: [
    {
      name: 'Yerevan Sunset', note: 'The sour one', img: 'media/c-sour.webp', base: '202 Mandarin Gin',
      items: [['50 ml', '202 Mandarin Gin'], ['15 ml', 'Orange liqueur'], ['15 ml', 'Fresh lime'], ['100 ml', 'Grapefruit tonic']],
      method: 'Build over ice in a mixing glass, stir well and strain into a narrow glass.',
    },
    {
      name: 'Stress Detox', note: 'Jasmine & lemongrass', img: 'media/c-spritz.webp', base: '202 Botanical Gin',
      items: [['50 ml', '202 Botanical Gin'], ['100 ml', 'Jasmine tea'], ['30 ml', 'Fresh lime'], ['20 ml', 'Lemongrass soda']],
      method: 'Pour everything into a mixing glass with ice cubes. Stir well, then strain into a prepared narrow glass.',
    },
    {
      name: 'Passion Light', note: 'A caipirinha, re-cut', img: 'media/c-caipirinha.webp', base: 'Istak Barley Malt',
      items: [['50 ml', 'Istak Barley Malt'], ['30 ml', 'Fresh lime'], ['20 ml', 'Passion fruit purée'], ['10 ml', 'Simple syrup']],
      method: 'Pour all ingredients into a mixing glass with ice. Stir well and strain.',
    },
    {
      name: 'Eastern Fizz', note: 'Long, bright, dry', img: 'media/c-fizz.webp', base: 'Istak Barley Malt',
      items: [['50 ml', 'Istak Barley Malt'], ['15 ml', 'Fresh lime'], ['100 ml', 'Lemongrass soda']],
      method: 'Pour over ice, stir well and serve long.',
    },
    {
      name: 'Old Sharlie', note: 'Apple brandy, slowly', img: 'media/c-oldsharlie.webp', base: 'Sharlie VSOP',
      items: [['50 ml', 'Sharlie VSOP'], ['4 dash', 'Angostura bitters'], ['2 tbsp', 'Maraschino']],
      method: 'Stir with ice in a mixing glass and strain over a single large cube.',
    },
  ],
};

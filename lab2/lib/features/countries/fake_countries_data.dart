/// Six countries in the exact JSON shape of REST Countries v5
/// (`data.objects[]`), so the fake goes through the same Country.fromJson
/// as the real API.
const fakeCountriesJson = <Map<String, dynamic>>[
  {
    'names': {
      'common': 'Australia',
      'official': 'Commonwealth of Australia',
    },
    'codes': {
      'alpha_3': 'AUS',
    },
    'flag': {
      'url_png': 'https://flagcdn.com/w320/au.png',
      'description': 'Flag of Australia',
    },
    'region': 'Oceania',
    'subregion': 'Australia and New Zealand',
    'capitals': [
      {
        'name': 'Canberra',
      },
    ],
    'population': 25687041,
    'area': {
      'kilometers': 7692024.0,
    },
    'currencies': [
      {
        'code': 'AUD',
        'name': 'Australian dollar',
        'symbol': '\$',
      },
    ],
    'languages': [
      {
        'iso639_3': 'eng',
        'name': 'English',
      },
    ],
    'links': {
      'google_maps': 'https://goo.gl/maps/DcjaDa7UbhnZTndH6',
      'wikipedia': 'https://en.wikipedia.org/wiki/Australia',
    },
  },
  {
    'names': {
      'common': 'Brazil',
      'official': 'Federative Republic of Brazil',
    },
    'codes': {
      'alpha_3': 'BRA',
    },
    'flag': {
      'url_png': 'https://flagcdn.com/w320/br.png',
      'description': 'Flag of Brazil',
    },
    'region': 'Americas',
    'subregion': 'South America',
    'capitals': [
      {
        'name': 'Brasília',
      },
    ],
    'population': 212559409,
    'area': {
      'kilometers': 8515767.0,
    },
    'currencies': [
      {
        'code': 'BRL',
        'name': 'Brazilian real',
        'symbol': 'R\$',
      },
    ],
    'languages': [
      {
        'iso639_3': 'por',
        'name': 'Portuguese',
      },
    ],
    'links': {
      'google_maps': 'https://goo.gl/maps/waCKk21HeeqFzkNC9',
      'wikipedia': 'https://en.wikipedia.org/wiki/Brazil',
    },
  },
  {
    'names': {
      'common': 'France',
      'official': 'French Republic',
    },
    'codes': {
      'alpha_3': 'FRA',
    },
    'flag': {
      'url_png': 'https://flagcdn.com/w320/fr.png',
      'description': 'Flag of France',
    },
    'region': 'Europe',
    'subregion': 'Western Europe',
    'capitals': [
      {
        'name': 'Paris',
      },
    ],
    'population': 67391582,
    'area': {
      'kilometers': 551695.0,
    },
    'currencies': [
      {
        'code': 'EUR',
        'name': 'Euro',
        'symbol': '€',
      },
    ],
    'languages': [
      {
        'iso639_3': 'fra',
        'name': 'French',
      },
    ],
    'links': {
      'google_maps': 'https://goo.gl/maps/g7QxxSFsWyTPKuzd7',
      'wikipedia': 'https://en.wikipedia.org/wiki/France',
    },
  },
  {
    'names': {
      'common': 'Japan',
      'official': 'Japan',
    },
    'codes': {
      'alpha_3': 'JPN',
    },
    'flag': {
      'url_png': 'https://flagcdn.com/w320/jp.png',
      'description': 'Flag of Japan',
    },
    'region': 'Asia',
    'subregion': 'Eastern Asia',
    'capitals': [
      {
        'name': 'Tokyo',
      },
    ],
    'population': 125836021,
    'area': {
      'kilometers': 377930.0,
    },
    'currencies': [
      {
        'code': 'JPY',
        'name': 'Japanese yen',
        'symbol': '¥',
      },
    ],
    'languages': [
      {
        'iso639_3': 'jpn',
        'name': 'Japanese',
      },
    ],
    'links': {
      'google_maps': 'https://goo.gl/maps/NGTLSCSrA8bMrvnX9',
      'wikipedia': 'https://en.wikipedia.org/wiki/Japan',
    },
  },
  {
    'names': {
      'common': 'Kazakhstan',
      'official': 'Republic of Kazakhstan',
    },
    'codes': {
      'alpha_3': 'KAZ',
    },
    'flag': {
      'url_png': 'https://flagcdn.com/w320/kz.png',
      'description': 'Flag of Kazakhstan',
    },
    'region': 'Asia',
    'subregion': 'Central Asia',
    'capitals': [
      {
        'name': 'Astana',
      },
    ],
    'population': 18754440,
    'area': {
      'kilometers': 2724900.0,
    },
    'currencies': [
      {
        'code': 'KZT',
        'name': 'Kazakhstani tenge',
        'symbol': '₸',
      },
    ],
    'languages': [
      {
        'iso639_3': 'kaz',
        'name': 'Kazakh',
      },
      {
        'iso639_3': 'rus',
        'name': 'Russian',
      },
    ],
    'links': {
      'google_maps': 'https://goo.gl/maps/8VohJGu7ShuzZYyeA',
      'wikipedia': 'https://en.wikipedia.org/wiki/Kazakhstan',
    },
  },
  {
    'names': {
      'common': 'Kenya',
      'official': 'Republic of Kenya',
    },
    'codes': {
      'alpha_3': 'KEN',
    },
    'flag': {
      'url_png': 'https://flagcdn.com/w320/ke.png',
      'description': 'Flag of Kenya',
    },
    'region': 'Africa',
    'subregion': 'Eastern Africa',
    'capitals': [
      {
        'name': 'Nairobi',
      },
    ],
    'population': 53771300,
    'area': {
      'kilometers': 580367.0,
    },
    'currencies': [
      {
        'code': 'KES',
        'name': 'Kenyan shilling',
        'symbol': 'Sh',
      },
    ],
    'languages': [
      {
        'iso639_3': 'eng',
        'name': 'English',
      },
      {
        'iso639_3': 'swa',
        'name': 'Swahili',
      },
    ],
    'links': {
      'google_maps': 'https://goo.gl/maps/Ni9M7wcCxf8bJHLX8',
      'wikipedia': 'https://en.wikipedia.org/wiki/Kenya',
    },
  },
];

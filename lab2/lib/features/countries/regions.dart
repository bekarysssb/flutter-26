/// The region filter. Values match restcountries.com /v3.1/region/{name}.
abstract final class Regions {
  static const all = 'All';

  static const values = [
    all,
    'Africa',
    'Americas',
    'Asia',
    'Europe',
    'Oceania',
  ];
}

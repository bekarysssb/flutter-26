import '../../core/json/json_fields.dart';

/// One entry of the `currencies` array: `{"code": "KZT", "name": "...",
/// "symbol": "₸"}`.
class Currency {
  const Currency({required this.code, required this.name, this.symbol});

  factory Currency.fromJson(Map<String, dynamic> json) => Currency(
    code: json.field<String>('code'),
    name: json.field<String>('name'),
    symbol: json.optional<String>('symbol'),
  );

  final String code;
  final String name;
  final String? symbol;

  Map<String, dynamic> toJson() => {
    'code': code,
    'name': name,
    if (symbol != null) 'symbol': symbol,
  };

  Currency copyWith({String? code, String? name, String? symbol}) => Currency(
    code: code ?? this.code,
    name: name ?? this.name,
    symbol: symbol ?? this.symbol,
  );

  String get label =>
      symbol == null ? '$name ($code)' : '$name ($code, $symbol)';
}

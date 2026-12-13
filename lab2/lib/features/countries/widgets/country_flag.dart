import 'package:flutter/material.dart';

/// A flag from the network; a neutral icon when offline or broken.
class CountryFlag extends StatelessWidget {
  const CountryFlag({
    super.key,
    required this.url,
    this.semanticLabel,
    this.width,
    this.height,
  });

  final String url;
  final String? semanticLabel;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final placeholder = SizedBox(
      width: width,
      height: height,
      child: const Icon(Icons.flag_outlined),
    );
    if (url.isEmpty) return placeholder;
    return Image.network(
      url,
      width: width,
      height: height,
      fit: BoxFit.cover,
      semanticLabel: semanticLabel,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}

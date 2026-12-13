import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../countries_model.dart';

/// Typing is debounced in the model; Done searches at once (R22).
class CountrySearchField extends StatelessWidget {
  const CountrySearchField({
    super.key,
    required this.controller,
    required this.onClear,
  });

  final TextEditingController controller;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: TextField(
        controller: controller,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Search countries',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: IconButton(
            tooltip: 'Clear',
            icon: const Icon(Icons.close),
            onPressed: onClear,
          ),
          border: const OutlineInputBorder(),
        ),
        onChanged: (value) =>
            context.read<CountriesModel>().onQueryChanged(value),
        onSubmitted: (value) =>
            context.read<CountriesModel>().submitQuery(value),
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
      ),
    );
  }
}

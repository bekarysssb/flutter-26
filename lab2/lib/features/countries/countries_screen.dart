import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'countries_model.dart';
import 'widgets/countries_body.dart';
import 'widgets/country_search_field.dart';
import 'widgets/region_chips.dart';

/// Catalogue list: search through the API, filter by region, four states.
class CountriesScreen extends StatefulWidget {
  const CountriesScreen({super.key});

  @override
  State<CountriesScreen> createState() => _CountriesScreenState();
}

class _CountriesScreenState extends State<CountriesScreen> {
  // Owned here, not in the field, so the empty state can clear it too.
  late final TextEditingController _search;

  @override
  void initState() {
    super.initState();
    // read, not watch: the starting text only (R18).
    _search = TextEditingController(text: context.read<CountriesModel>().query);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _search.clear();
    context.read<CountriesModel>().submitQuery('');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Countries')),
      body: Column(
        children: [
          CountrySearchField(controller: _search, onClear: _clearSearch),
          const RegionChips(),
          Expanded(child: CountriesBody(onClearSearch: _clearSearch)),
        ],
      ),
    );
  }
}

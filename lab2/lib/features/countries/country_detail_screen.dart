import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_error_text.dart';
import '../../core/routes.dart';
import '../trips/trip.dart';
import '../trips/trip_form_args.dart';
import 'country.dart';
import 'country_detail_model.dart';
import 'widgets/country_facts.dart';
import 'widgets/country_flag.dart';
import 'widgets/country_links.dart';

/// Everything about one country, and "Add to my trips".
class CountryDetailScreen extends StatelessWidget {
  const CountryDetailScreen({super.key});

  Future<void> _planTrip(BuildContext context, Country country) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = await Navigator.of(context).pushNamed<Trip>(
      Routes.tripForm,
      arguments: TripFormArgs.create(
        countryCode: country.code,
        countryName: country.name.common,
      ),
    );
    // The form returns the saved trip, or null on Back (R25).
    if (saved == null || !context.mounted) return;
    messenger.showSnackBar(
      SnackBar(content: Text('Trip to ${saved.countryName} saved')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<CountryDetailModel>();
    final country = model.country;
    final error = model.error;
    return Scaffold(
      appBar: AppBar(title: Text(country.name.common)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _planTrip(context, country),
        icon: const Icon(Icons.add),
        label: const Text('Add to my trips'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: AspectRatio(
              aspectRatio: 3 / 2,
              child: CountryFlag(
                url: country.flagUrl,
                semanticLabel: country.flagAlt,
              ),
            ),
          ),
          if (model.loading) const LinearProgressIndicator(),
          if (error != null)
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(apiErrorText(error)),
              trailing: TextButton(
                onPressed: () => context.read<CountryDetailModel>().load(),
                child: const Text('Retry'),
              ),
            ),
          const SizedBox(height: 12),
          Text(
            country.name.official,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          CountryFacts(country: country),
          const SizedBox(height: 8),
          CountryLinks(country: country),
        ],
      ),
    );
  }
}

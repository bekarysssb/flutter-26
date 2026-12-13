import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/state/view_state.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/stale_banner.dart';
import '../countries_model.dart';
import 'countries_list.dart';

/// The four states of the catalogue (R21), drawn with the shared views.
class CountriesBody extends StatelessWidget {
  const CountriesBody({super.key, required this.onClearSearch});

  final VoidCallback onClearSearch;

  @override
  Widget build(BuildContext context) {
    final model = context.watch<CountriesModel>();
    return switch (model.state) {
      Loading() => const LoadingView(),
      Failed(:final error) => ErrorView(
        error: error,
        onRetry: () => context.read<CountriesModel>().load(),
      ),
      Loaded(:final items) when items.isEmpty => EmptyView(
        icon: Icons.travel_explore,
        message: model.query.trim().isEmpty
            ? 'No countries in ${model.region}.'
            : 'No country matches “${model.query.trim()}”.',
        actionLabel: 'Clear the search',
        onAction: onClearSearch,
      ),
      Loaded(:final items, :final savedAt) => Column(
        children: [
          if (savedAt != null) StaleBanner(savedAt: savedAt),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () =>
                  context.read<CountriesModel>().load(showSpinner: false),
              child: CountriesList(countries: items),
            ),
          ),
        ],
      ),
    };
  }
}

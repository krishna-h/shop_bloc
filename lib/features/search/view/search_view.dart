import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:shop_bloc/core/widgets/glass.dart';

import 'package:shop_bloc/features/search/view_model/search_view_model.dart';
import 'package:shop_bloc/features/product/view/widgets/product_card.dart';

class SearchView extends StatefulWidget {
  const SearchView({super.key});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  final _controller = TextEditingController();
  static const _suggestions = [
    'Headphones',
    'Watch',
    'Sneakers',
    'Home',
    'Beauty',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search(String q) =>
      context.read<SearchViewModel>().add(SearchQueryChanged(q));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const GlassBarBackground(),
        toolbarHeight: 68,
        title: TextField(
          controller: _controller,
          onChanged: (q) {
            setState(() {});
            _search(q);
          },
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Search products, categories…',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _controller.text.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _controller.clear();
                      setState(() {});
                      _search('');
                    },
                  ),
          ),
        ),
      ),
      body: BlocBuilder<SearchViewModel, SearchState>(
        builder: (context, state) => switch (state) {
          SearchIdle() => ListView(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottom),
            children: [
              Text('Popular searches', style: theme.textTheme.titleMedium),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in _suggestions)
                    ActionChip(
                      avatar: const Icon(Icons.trending_up, size: 18),
                      label: Text(s),
                      onPressed: () {
                        _controller.text = s;
                        setState(() {});
                        _search(s);
                      },
                    ),
                ],
              ),
            ],
          ),
          SearchLoading() => const Center(child: CircularProgressIndicator()),
          SearchResults(:final query, :final products) when products.isEmpty =>
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.search_off, size: 64),
                  const SizedBox(height: 8),
                  Text('No results for "$query"'),
                ],
              ),
            ),
          SearchResults(:final products) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Text(
                  '${products.length} result(s)',
                  style: theme.textTheme.labelLarge,
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 16 + bottom),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.68,
                  ),
                  itemCount: products.length,
                  itemBuilder: (_, i) => ProductCard(product: products[i]),
                ),
              ),
            ],
          ),
        },
      ),
    );
  }
}

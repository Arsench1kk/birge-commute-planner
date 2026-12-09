part of 'locations_screen.dart';

class _LocationsScreenState extends State<LocationsScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _open(Place place) async {
    final selected = await Navigator.pushNamed<Place>(
      context,
      Routes.location,
      arguments: (place, widget.picking),
    );
    if (widget.picking && mounted && selected != null) {
      Navigator.pop(context, selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<LocationsNotifier>();
    final body = SafeArea(
      bottom: false,
      child: Column(
        children: [
          _searchField(state),
          if (state.demo)
            const ListTile(
              leading: Icon(Icons.science_outlined),
              title: Text('Офлайн-демо · ограниченный каталог'),
              subtitle: Text('Например, Абай, Достык или Тимирязева.'),
            ),
          if (state.stale)
            const ListTile(
              leading: Icon(Icons.cloud_off),
              title: Text('Без сети · показаны сохранённые места'),
            ),
          Expanded(
            child: ResourceView(
              loading: state.loading,
              error: state.error,
              empty: state.items.isEmpty,
              retry: () => state.load(),
              emptyText: state.query.length < 2
                  ? 'Введите название места в Алматы.'
                  : state.demo
                  ? 'Этого места нет в демо-каталоге.'
                  : 'Места не найдены. Попробуйте название улицы и номер дома.',
              emptyAction: () {
                _search.text = 'Abay';
                state.changeQuery('Abay');
              },
              emptyLabel: 'Найти Абай',
              child: _results(state),
            ),
          ),
        ],
      ),
    );
    return widget.picking
        ? Scaffold(
            appBar: AppBar(title: const Text('Выбор места')),
            body: body,
          )
        : body;
  }

  Widget _searchField(LocationsNotifier state) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
    child: TextField(
      controller: _search,
      onChanged: state.changeQuery,
      onSubmitted: (_) {
        if (!state.loading) state.load();
      },
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.search),
        labelText: 'Место в Алматы',
        hintText: state.query,
        suffixIcon: IconButton(
          tooltip: 'Обновить',
          onPressed: state.loading ? null : () => state.load(),
          icon: state.loading
              ? const BusyIndicator()
              : const Icon(Icons.refresh),
        ),
      ),
    ),
  );

  Widget _results(LocationsNotifier state) => LayoutBuilder(
    builder: (context, constraints) => RefreshIndicator(
      onRefresh: state.load,
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        physics: const AlwaysScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: constraints.maxWidth >= 600 ? 2 : 1,
          mainAxisExtent:
              96 + (MediaQuery.textScalerOf(context).scale(16) - 16) * 5,
          mainAxisSpacing: 8,
          crossAxisSpacing: 12,
        ),
        itemCount: state.items.length,
        itemBuilder: (context, index) {
          final place = state.items[index];
          return Card(
            child: ListTile(
              leading: const Icon(Icons.place_outlined),
              title: Text(
                place.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(place.address),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _open(place),
            ),
          );
        },
      ),
    ),
  );
}

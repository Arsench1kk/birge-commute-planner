import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ui/busy_indicator.dart';
import '../../core/ui/resource_view.dart';
import '../../core/ui/route_names.dart';
import 'commute_card.dart';
import 'commute_plan.dart';
import 'commutes_notifier.dart';
import 'trip_type.dart';

class CommutesScreen extends StatelessWidget {
  const CommutesScreen({super.key});

  Future<void> _add(BuildContext context) async {
    final saved = await Navigator.pushNamed<CommutePlan>(
      context,
      Routes.commuteForm,
    );
    if (saved == null || !context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Поездка сохранена')));
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CommutesNotifier>();
    final plans = state.visible;
    // Empty because of the chip, not because nothing is saved.
    final filteredOut = plans.isEmpty && state.items.isNotEmpty;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: state.busy ? null : () => _add(context),
              icon: state.busy ? const BusyIndicator() : const Icon(Icons.add),
              label: const Text('Новая поездка'),
            ),
          ),
        ),
        _filters(state),
        Expanded(
          child: ResourceView(
            loading: state.loading,
            error: state.error,
            empty: plans.isEmpty,
            retry: state.load,
            emptyAction: filteredOut
                ? () => state.setFilter(null)
                : () => _add(context),
            emptyText: filteredOut
                ? 'Нет поездок этого типа.'
                : 'У вас пока нет поездок. Добавьте первую.',
            emptyLabel: filteredOut ? 'Показать все' : 'Запланировать',
            child: LayoutBuilder(
              builder: (context, constraints) => RefreshIndicator(
                onRefresh: state.load,
                child: _list(context, plans, constraints.maxWidth),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _filters(CommutesNotifier state) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Align(
      alignment: Alignment.centerLeft,
      child: Wrap(
        spacing: 6,
        children: [
          ChoiceChip(
            label: const Text('Все'),
            selected: state.filter == null,
            onSelected: (_) => state.setFilter(null),
          ),
          for (final type in TripType.values)
            ChoiceChip(
              label: Text(type.label),
              selected: state.filter == type,
              onSelected: (_) => state.setFilter(type),
            ),
        ],
      ),
    ),
  );

  Widget _list(BuildContext context, List<CommutePlan> plans, double width) {
    Widget item(BuildContext context, int index) =>
        CommuteCard(plan: plans[index]);
    const padding = EdgeInsets.all(16);
    const physics = AlwaysScrollableScrollPhysics();
    if (width < 600) {
      return ListView.separated(
        padding: padding,
        physics: physics,
        itemCount: plans.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: item,
      );
    }
    return GridView.builder(
      padding: padding,
      physics: physics,
      itemCount: plans.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisExtent:
            176 + (MediaQuery.textScalerOf(context).scale(16) - 16) * 7,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemBuilder: item,
    );
  }
}

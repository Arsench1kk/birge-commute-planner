part of 'weekly_schedule_screen.dart';

class _WeeklyScheduleScreenState extends State<WeeklyScheduleScreen> {
  DateTime _day = almatyToday();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CommutesNotifier>();
    final monday = DateTime(_day.year, _day.month, _day.day - _day.weekday + 1);
    final plans = state.plansOn(_day);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(padding: const EdgeInsets.all(16), child: _week(monday)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            dateLabel(_day),
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        Expanded(
          child: ResourceView(
            loading: state.loading,
            error: state.error,
            empty: plans.isEmpty,
            retry: state.load,
            emptyText: 'На этот день поездки не запланированы.',
            emptyAction: () =>
                Navigator.pushNamed<CommutePlan>(context, Routes.commuteForm),
            emptyLabel: 'Запланировать поездку',
            child: RefreshIndicator(
              onRefresh: state.load,
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                itemCount: plans.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) =>
                    CommuteCard(plan: plans[index]),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _week(DateTime monday) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(child: Text('Неделя с ${dateLabel(monday)}')),
          IconButton(
            tooltip: 'Предыдущая неделя',
            onPressed: () => _move(-7),
            icon: const Icon(Icons.chevron_left),
          ),
          IconButton(
            tooltip: 'Следующая неделя',
            onPressed: () => _move(7),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
      Wrap(
        spacing: 6,
        children: [
          for (var index = 0; index < 7; index++)
            ChoiceChip(
              label: Text(weekdayLabels[index]),
              selected: _day.weekday == index + 1,
              onSelected: (_) => setState(
                () => _day = DateTime(
                  monday.year,
                  monday.month,
                  monday.day + index,
                ),
              ),
            ),
        ],
      ),
    ],
  );

  void _move(int days) =>
      setState(() => _day = DateTime(_day.year, _day.month, _day.day + days));
}

part of 'commute_details_screen.dart';

class _CommuteDetailsScreenState extends State<CommuteDetailsScreen> {
  late Future<CommuteDetails> _details;

  @override
  void initState() {
    super.initState();
    // Non-listening constructor access starts one read for this route.
    _details = Provider.of<CommutesNotifier>(
      context,
      listen: false,
    ).details(widget.id);
  }

  void _retry() {
    final pending = context.read<CommutesNotifier>().details(widget.id);
    setState(() {
      _details = pending;
    });
  }

  Future<void> _edit(CommuteDetails details) async {
    final saved = await Navigator.pushNamed<CommutePlan>(
      context,
      Routes.commuteForm,
      arguments: details,
    );
    if (saved != null && mounted) _retry();
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Удалить поездку?'),
        content: const Text('Она исчезнет из вашего недельного расписания.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    try {
      await context.read<CommutesNotifier>().delete(widget.id);
      if (mounted) Navigator.pop(context);
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(apiMessage(error))));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select<CommutesNotifier, bool>((state) => state.busy);
    return Scaffold(
      appBar: AppBar(title: const Text('Поездка')),
      body: FutureBuilder<CommuteDetails>(
        future: _details,
        builder: (context, snapshot) {
          final data = snapshot.data;
          final error = snapshot.error;
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (data != null) return _content(data, busy);
          return ResourceView(
            loading: false,
            error: error is ApiException
                ? error
                : const BadResponseException('commute details'),
            empty: true,
            retry: error is NotFoundException
                ? () => Navigator.maybePop(context)
                : _retry,
            retryLabel: error is NotFoundException ? 'К списку' : 'Повторить',
            emptyText: 'Поездка не найдена.',
            emptyAction: () => Navigator.maybePop(context),
            emptyLabel: 'К списку',
            child: const SizedBox.shrink(),
          );
        },
      ),
    );
  }

  Widget _content(CommuteDetails details, bool busy) {
    final plan = details.plan;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          plan.tripType.label,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              _point(
                'Откуда',
                details.origin?.label,
                plan.originSearch,
                Icons.trip_origin,
              ),
              _point(
                'Куда',
                details.destination?.label,
                plan.destinationSearch,
                Icons.location_on_outlined,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.schedule),
                title: Text('Прибытие к ${plan.arrivalTime}'),
                subtitle: Text(
                  plan.weekdays.map((day) => weekdayLabels[day - 1]).join(', '),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.event),
                title: Text('С ${dateLabel(plan.startDate)}'),
              ),
              ListTile(
                leading: const Icon(Icons.directions_walk),
                title: Text('До ${plan.maxWalkMinutes} мин пешком'),
              ),
              if (plan.note case final note?) ListTile(title: Text(note)),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (details.directionsUri case final uri?)
          OutlinedButton.icon(
            onPressed: () => openMap(context, uri),
            icon: const Icon(Icons.map_outlined),
            label: const Text('Маршрут на карте'),
          ),
        FilledButton.icon(
          onPressed: busy ? null : () => _edit(details),
          icon: busy ? const BusyIndicator() : const Icon(Icons.edit_outlined),
          label: const Text('Редактировать'),
        ),
        OutlinedButton.icon(
          onPressed: busy
              ? null
              : () => Navigator.pushNamed<CommutePlan>(
                  context,
                  Routes.commuteForm,
                  arguments: details.returnDraft(),
                ),
          icon: const Icon(Icons.swap_vert),
          label: const Text('Запланировать обратно'),
        ),
        TextButton(
          onPressed: busy ? null : _delete,
          child: const Text('Удалить поездку'),
        ),
      ],
    );
  }

  Widget _point(String role, String? label, String query, IconData icon) =>
      ListTile(
        leading: Icon(icon),
        title: Text(label ?? query),
        subtitle: Text(
          label == null ? '$role · Точка из каталога недоступна' : role,
        ),
      );
}

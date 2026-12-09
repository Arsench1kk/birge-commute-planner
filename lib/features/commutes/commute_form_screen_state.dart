part of 'commute_form_screen.dart';

class _CommuteFormScreenState extends State<CommuteFormScreen> {
  final _form = GlobalKey<FormState>();
  CommutePlan? get _initial => widget.initial?.plan;
  bool get _isReturnDraft => _initial?.id.isEmpty ?? false;
  late Place? _origin = widget.initial?.origin ?? widget.start;
  late Place? _destination = widget.initial?.destination;
  late DateTime _date = _initial?.startDate ?? almatyToday();
  late DateTime _initialDate = _date;
  late final _dateText = TextEditingController(text: dateLabel(_date));
  late final _arrival = TextEditingController(text: _initialArrival);
  late final _walk = TextEditingController(
    text: '${_initial?.maxWalkMinutes ?? 10}',
  );
  late final _note = TextEditingController(text: _initial?.note ?? '');
  late TripType _type = _initial?.tripType ?? TripType.study;
  late final Set<int> _days = {
    ..._initial?.weekdays ?? [1, 2, 3, 4, 5],
  };
  bool _saving = false;
  bool _asking = false;
  String? _error;

  String get _initialArrival =>
      _isReturnDraft ? '' : _initial?.arrivalTime ?? '08:30';

  String? get _originKey => _origin?.key ?? _initial?.originPlaceKey;
  String? get _destinationKey =>
      _destination?.key ?? _initial?.destinationPlaceKey;

  bool get _dirty {
    final initial = _initial;
    final days = initial?.weekdays ?? const [1, 2, 3, 4, 5];
    return _originKey != (initial?.originPlaceKey ?? widget.start?.key) ||
        _destinationKey != initial?.destinationPlaceKey ||
        _date != _initialDate ||
        _arrival.text != _initialArrival ||
        _walk.text != '${initial?.maxWalkMinutes ?? 10}' ||
        _note.text != (initial?.note ?? '') ||
        _type != (initial?.tripType ?? TripType.study) ||
        days.length != _days.length ||
        !days.every(_days.contains);
  }

  @override
  void initState() {
    super.initState();
    _initialDate = _date;
  }

  @override
  void dispose() {
    _dateText.dispose();
    _arrival.dispose();
    _walk.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickPlace(bool origin) async {
    final place = await Navigator.pushNamed<Place>(context, Routes.picker);
    if (!mounted || place == null) return;
    setState(() {
      if (origin) {
        _origin = place;
      } else {
        _destination = place;
      }
      _error = null;
    });
    _form.currentState?.validate();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2199, 12, 31),
    );
    if (date == null || !mounted) return;
    setState(() {
      _date = date;
      _dateText.text = dateLabel(date);
    });
  }

  Future<void> _leave(bool didPop, CommutePlan? result) async {
    if (didPop || _saving || _asking) return;
    _asking = true;
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Отменить изменения?'),
        content: const Text('Изменения в поездке ещё не сохранены.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Продолжить'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Отменить изменения'),
          ),
        ],
      ),
    );
    _asking = false;
    if (mounted && discard == true) Navigator.pop(context);
  }

  Future<void> _save() async {
    if (_saving || _form.currentState?.validate() != true) return;
    final origin = _originKey;
    final destination = _destinationKey;
    final originQuery = _origin?.query ?? _initial?.originSearch;
    final destinationQuery = _destination?.query ?? _initial?.destinationSearch;
    final walk = int.tryParse(_walk.text.trim());
    if (origin == null ||
        destination == null ||
        originQuery == null ||
        destinationQuery == null ||
        walk == null) {
      return;
    }
    FocusScope.of(context).unfocus();
    final note = _note.text.trim();
    final draft = CommutePlan(
      id: _initial?.id ?? '',
      originPlaceKey: origin,
      destinationPlaceKey: destination,
      originSearch: originQuery,
      destinationSearch: destinationQuery,
      startDate: _date,
      weekdays: _days,
      arrivalTime: _arrival.text.trim(),
      maxWalkMinutes: walk,
      tripType: _type,
      note: note.isEmpty ? null : note,
    );
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final saved = await widget.onSave(draft);
      if (mounted && saved != null) Navigator.pop(context, saved);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = apiMessage(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final repositoryBusy = context.select<CommutesNotifier, bool>(
      (state) => state.busy,
    );
    final busy = _saving || repositoryBusy;
    return PopScope<CommutePlan>(
      canPop: !_dirty && !_saving,
      onPopInvokedWithResult: _leave,
      child: Scaffold(
        appBar: AppBar(
          title: Text(switch (_initial) {
            null => 'Новая поездка',
            CommutePlan(id: '') => 'Обратная поездка',
            _ => 'Редактирование',
          }),
        ),
        body: SafeArea(
          child: Form(
            key: _form,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            onChanged: () => setState(() {}),
            child: ListView(
              padding: const EdgeInsets.all(20),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                _placeField(true, busy),
                const SizedBox(height: 8),
                _placeField(false, busy),
                const SizedBox(height: 20),
                ..._scheduleFields(busy),
                if (_error case final message?)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      message,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                FilledButton(
                  onPressed: busy ? null : _save,
                  child: busy
                      ? const BusyIndicator()
                      : const Text('Сохранить поездку'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _placeField(bool origin, bool busy) {
    final place = origin ? _origin : _destination;
    final keyValue = origin ? _originKey : _destinationKey;
    return FormField<void>(
      validator: (_) {
        if ((origin ? _originKey : _destinationKey) == null) {
          return 'Выберите место';
        }
        if (!origin &&
            (_originKey == _destinationKey ||
                (_origin != null &&
                    _origin?.geometry.latitude ==
                        _destination?.geometry.latitude &&
                    _origin?.geometry.longitude ==
                        _destination?.geometry.longitude))) {
          return 'Пункты должны отличаться';
        }
        return null;
      },
      builder: (field) => InputDecorator(
        decoration: InputDecoration(
          labelText: origin ? 'Откуда' : 'Куда',
          errorText: field.errorText,
          prefixIcon: Icon(
            origin ? Icons.trip_origin : Icons.location_on_outlined,
          ),
        ),
        child: Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: busy ? null : () => _pickPlace(origin),
            child: Text(
              place?.label ??
                  (keyValue == null ? 'Выбрать место' : 'Точка $keyValue'),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _scheduleFields(bool busy) => [
    Text('Расписание', style: Theme.of(context).textTheme.titleLarge),
    const SizedBox(height: 12),
    TextFormField(
      controller: _dateText,
      readOnly: true,
      onTap: busy ? null : _pickDate,
      decoration: const InputDecoration(
        labelText: 'Дата начала',
        suffixIcon: Icon(Icons.event),
      ),
    ),
    const SizedBox(height: 12),
    FormField<void>(
      validator: (_) => _days.isEmpty ? 'Выберите хотя бы один день' : null,
      builder: (field) => InputDecorator(
        decoration: InputDecoration(
          labelText: 'Дни недели',
          errorText: field.errorText,
        ),
        child: Wrap(
          spacing: 6,
          children: [
            for (var day = 1; day <= 7; day++)
              FilterChip(
                label: Text(weekdayLabels[day - 1]),
                selected: _days.contains(day),
                onSelected: busy
                    ? null
                    : (selected) {
                        setState(
                          () => selected ? _days.add(day) : _days.remove(day),
                        );
                        field.validate();
                      },
              ),
          ],
        ),
      ),
    ),
    const SizedBox(height: 12),
    DropdownButtonFormField<TripType>(
      initialValue: _type,
      decoration: const InputDecoration(labelText: 'Тип поездки'),
      items: [
        for (final type in TripType.values)
          DropdownMenuItem(value: type, child: Text(type.label)),
      ],
      onChanged: busy
          ? null
          : (type) {
              if (type != null) setState(() => _type = type);
            },
    ),
    const SizedBox(height: 12),
    _field(
      _arrival,
      'Желаемое прибытие',
      busy,
      validator: (value) => CommutePlan.validArrival(value)
          ? null
          : 'Введите время в формате ЧЧ:ММ',
    ),
    const SizedBox(height: 12),
    _field(
      _walk,
      'Сколько минут готовы идти пешком',
      busy,
      keyboard: TextInputType.number,
      validator: (value) {
        final number = int.tryParse(value);
        return number == null || number < 0
            ? 'Введите целое число от нуля'
            : null;
      },
    ),
    const SizedBox(height: 12),
    _field(_note, 'Заметка (необязательно)', busy, done: true),
    const SizedBox(height: 20),
  ];

  Widget _field(
    TextEditingController controller,
    String title,
    bool busy, {
    String? Function(String)? validator,
    TextInputType? keyboard,
    bool done = false,
  }) => TextFormField(
    controller: controller,
    enabled: !busy,
    decoration: InputDecoration(labelText: title),
    textInputAction: done ? TextInputAction.done : TextInputAction.next,
    keyboardType: keyboard,
    validator: validator == null
        ? null
        : (value) => validator(value?.trim() ?? ''),
    onTapOutside: (_) => FocusScope.of(context).unfocus(),
  );
}

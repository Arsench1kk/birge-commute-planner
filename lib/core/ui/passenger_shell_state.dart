part of 'passenger_shell.dart';

class _PassengerShellState extends State<PassengerShell> {
  int _tab = 1;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        const ['Расписание', 'Места Алматы', 'Мои поездки', 'Профиль'][_tab],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Image.asset(
            'assets/brand/wordmark.png',
            width: 62,
            height: 28,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    ),
    body: SafeArea(
      bottom: false,
      child: IndexedStack(
        index: _tab,
        children: const [
          WeeklyScheduleScreen(),
          LocationsScreen(),
          CommutesScreen(),
          SettingsScreen(),
        ],
      ),
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _tab,
      labelBehavior: MediaQuery.textScalerOf(context).scale(14) > 19
          ? NavigationDestinationLabelBehavior.onlyShowSelected
          : NavigationDestinationLabelBehavior.alwaysShow,
      onDestinationSelected: (tab) => setState(() => _tab = tab),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.calendar_today_outlined),
          label: 'Неделя',
        ),
        NavigationDestination(icon: Icon(Icons.place_outlined), label: 'Места'),
        NavigationDestination(icon: CommuteBadge(), label: 'Поездки'),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          label: 'Профиль',
        ),
      ],
    ),
  );
}

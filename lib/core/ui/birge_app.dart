import 'dart:async';

import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../../features/account/about_screen.dart';
import '../../features/account/account_notifier.dart';
import '../../features/account/login_screen.dart';
import '../../features/commutes/commute_details.dart';
import '../../features/commutes/commute_details_screen.dart';
import '../../features/commutes/commute_form_screen.dart';
import '../../features/commutes/commute_plan.dart';
import '../../features/commutes/commutes_notifier.dart';
import '../../features/commutes/commutes_repository.dart';
import '../../features/locations/location_details_screen.dart';
import '../../features/locations/locations_notifier.dart';
import '../../features/locations/locations_repository.dart';
import '../../features/locations/locations_screen.dart';
import '../../features/locations/place.dart';
import 'birge_theme.dart';
import 'passenger_shell.dart';
import 'route_names.dart';

class BirgeApp extends StatelessWidget {
  const BirgeApp({
    required this.locations,
    required this.commutes,
    required this.package,
    this.demoCatalogue = false,
    super.key,
  });

  final LocationsRepository locations;
  final CommutesRepository commutes;
  final PackageInfo package;
  final bool demoCatalogue;

  @override
  Widget build(BuildContext context) {
    final signedIn = context.select<AccountNotifier, bool>(
      (account) => account.signedIn,
    );
    final dark = context.select<AccountNotifier, bool>(
      (account) => account.settings.dark,
    );
    final query = context.select<AccountNotifier, String>(
      (account) => account.settings.query,
    );
    final app = MaterialApp(
      key: ValueKey(signedIn),
      title: 'BIRGE Commute Planner',
      debugShowCheckedModeBanner: false,
      theme: birgeTheme(Brightness.light),
      darkTheme: birgeTheme(Brightness.dark),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: signedIn ? const PassengerShell() : const LoginScreen(),
      onGenerateRoute: signedIn ? _route : null,
    );
    if (!signedIn) return app;
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => _locations(query)),
        ChangeNotifierProvider(
          create: (context) {
            final account = Provider.of<AccountNotifier>(
              context,
              listen: false,
            );
            final state = CommutesNotifier(
              commutes,
              locations,
              account.sessionExpired,
            );
            unawaited(state.load());
            return state;
          },
        ),
      ],
      child: app,
    );
  }

  LocationsNotifier _locations(String query) {
    final state = LocationsNotifier(locations, query, demo: demoCatalogue);
    unawaited(state.load());
    return state;
  }

  Route<Object?>? _route(RouteSettings settings) => switch (settings) {
    RouteSettings(name: Routes.picker) => MaterialPageRoute<Place>(
      settings: settings,
      builder: (context) => ChangeNotifierProvider(
        create: (_) => _locations(
          Provider.of<AccountNotifier>(context, listen: false).settings.query,
        ),
        child: const LocationsScreen(picking: true),
      ),
    ),
    RouteSettings(
      name: Routes.location,
      arguments: (final Place place, final bool picking),
    ) =>
      MaterialPageRoute<Place>(
        settings: settings,
        builder: (_) => LocationDetailsScreen(
          place: place,
          picking: picking,
          demo: demoCatalogue,
        ),
      ),
    RouteSettings(name: Routes.commuteForm, :final arguments) =>
      MaterialPageRoute<CommutePlan>(
        settings: settings,
        builder: (context) => CommuteFormScreen(
          start: arguments is Place ? arguments : null,
          initial: arguments is CommuteDetails ? arguments : null,
          onSave: (plan) => context.read<CommutesNotifier>().save(plan),
        ),
      ),
    RouteSettings(name: Routes.commuteDetails, arguments: final String id) =>
      MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => CommuteDetailsScreen(id: id),
      ),
    RouteSettings(name: Routes.about) => MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => AboutScreen(package),
    ),
    _ => null,
  };
}

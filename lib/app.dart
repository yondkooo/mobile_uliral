import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/router.dart';
import 'core/theme.dart';
import 'data/parcel_repository.dart';
import 'providers/auth_provider.dart';

class CargoApp extends StatefulWidget {
  const CargoApp({super.key, required this.auth, required this.parcels, this.initialLocation = '/login'});

  final AuthProvider auth;
  final ParcelRepository parcels;
  final String initialLocation;

  @override
  State<CargoApp> createState() => _CargoAppState();
}

class _CargoAppState extends State<CargoApp> {
  late final GoRouter _router =
      createRouter(widget.auth, initialLocation: widget.initialLocation);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: widget.auth),
        // Дэлгэц repository-г сонсохгүй, зөвхөн provider-ууд ашиглана.
        ListenableProvider.value(value: widget.parcels),
      ],
      child: MaterialApp.router(
        title: 'Карго',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        routerConfig: _router,
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../models/parcel_status.dart';

ThemeData buildTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFF0F766E), brightness: brightness);
  return ThemeData(
    colorScheme: scheme,
    inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
    ),
  );
}

extension ParcelStatusStyle on ParcelStatus {
  IconData get icon => switch (this) {
        ParcelStatus.registered => Icons.edit_note,
        ParcelStatus.arrived => Icons.warehouse_outlined,
        ParcelStatus.inTransit => Icons.local_shipping_outlined,
        ParcelStatus.inUb => Icons.location_on_outlined,
        ParcelStatus.delivered => Icons.check_circle_outline,
      };

  Color get color => switch (this) {
        ParcelStatus.registered => Colors.blueGrey,
        ParcelStatus.arrived => Colors.indigo,
        ParcelStatus.inTransit => Colors.deepOrange,
        ParcelStatus.inUb => Colors.purple,
        ParcelStatus.delivered => Colors.green,
      };
}

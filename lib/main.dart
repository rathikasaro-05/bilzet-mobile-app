import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';

void main() {
  // ProviderScope is Riverpod's container: it keeps provider state alive
  // while the user moves between screens.
  runApp(const ProviderScope(child: BilzetApp()));
}

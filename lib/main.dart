import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:shop_bloc/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Loaded before the first frame so the saved theme applies immediately.
  final prefs = await SharedPreferences.getInstance();
  runApp(ShopApp(prefs: prefs));
}

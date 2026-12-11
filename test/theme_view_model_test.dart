import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop_bloc/features/settings/view_model/theme_view_model.dart';

void main() {
  test('defaults to system, saves choice, restores it next launch', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    final vm = ThemeViewModel(prefs);
    expect(vm.state, ThemeMode.system);

    vm.setMode(ThemeMode.dark);
    expect(vm.state, ThemeMode.dark);
    await vm.close();

    // "Next launch": a new ViewModel reads the saved value.
    final restored = ThemeViewModel(prefs);
    expect(restored.state, ThemeMode.dark);
    await restored.close();
  });
}

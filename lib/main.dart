import 'package:laundry_hub/app.dart';
import 'package:laundry_hub/di/injection.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  configureDependencies();
  runApp(const LaundryHubApp());
}

import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:medi_citas/app.dart';
import 'package:medi_citas/injection_container.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es');
  initDependencies();
  runApp(const MediCitasApp());
}

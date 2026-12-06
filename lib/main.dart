import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'controllers/dashboard_controller.dart';
import 'repositories/hive_maintenance_repository.dart';
import 'repositories/hive_vehicle_repository.dart';
import 'repositories/maintenance_repository.dart';
import 'repositories/vehicle_repository.dart';
import 'screens/dashboard_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializa formatação de datas em pt-BR e o banco local Hive
  await initializeDateFormatting('pt_BR', null);
  await Hive.initFlutter();

  final maintenanceBox = await Hive.openBox<Map>('maintenance_records');
  final vehicleBox = await Hive.openBox<Map>('vehicle_profile');

  runApp(
    GarageLogApp(
      maintenanceBox: maintenanceBox,
      vehicleBox: vehicleBox,
    ),
  );
}

/// Widget raiz da aplicação GarageLog.
class GarageLogApp extends StatelessWidget {
  final Box<Map> maintenanceBox;
  final Box<Map> vehicleBox;

  const GarageLogApp({
    super.key,
    required this.maintenanceBox,
    required this.vehicleBox,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<MaintenanceRepository>(
          create: (_) => HiveMaintenanceRepository(maintenanceBox),
        ),
        Provider<VehicleRepository>(
          create: (_) => HiveVehicleRepository(vehicleBox),
        ),
        ChangeNotifierProvider<DashboardController>(
          create: (context) => DashboardController(
            maintenanceRepository: context.read<MaintenanceRepository>(),
            vehicleRepository: context.read<VehicleRepository>(),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'GarageLog',
        debugShowCheckedModeBanner: false,
        locale: const Locale('pt', 'BR'),
        supportedLocales: const [
          Locale('pt', 'BR'),
        ],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1E56A0),
            brightness: Brightness.light,
          ),
          appBarTheme: const AppBarTheme(
            centerTitle: false,
            scrolledUnderElevation: 0,
          ),
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1E56A0),
            brightness: Brightness.dark,
          ),
          appBarTheme: const AppBarTheme(
            centerTitle: false,
            scrolledUnderElevation: 0,
          ),
        ),
        themeMode: ThemeMode.system,
        home: const DashboardScreen(),
      ),
    );
  }
}

import 'package:get_it/get_it.dart';

import '../../features/auth/data/repositories/auth_repository.dart';
import '../../features/auth/presentation/bloc/auth_cubit.dart';
import '../../features/dashboard/data/dashboard_repository.dart';
import '../../features/inventory/data/repositories/inventory_repository.dart';
import '../../features/notifications/data/notification_service.dart';
import '../../features/reports/data/reports_repository.dart';
import '../../features/sales/data/repositories/sales_repository.dart';
import '../../features/settings/data/backup_service.dart';
import '../../features/settings/data/data_cleanup_service.dart';
import '../../features/workers/data/workers_repository.dart';
import '../database/app_database.dart';
import '../localization/locale_cubit.dart';
import '../storage/app_preferences_repository.dart';
import '../storage/app_storage_paths.dart';
import '../theme/theme_cubit.dart';

final GetIt sl = GetIt.instance;

/// Initializes all core and feature dependencies in [GetIt].
Future<void> configureDependencies() async {
  final AppStoragePaths storagePaths = await AppStoragePaths.initialize();
  sl.registerSingleton<AppStoragePaths>(storagePaths);

  final AppDatabase database = await AppDatabase.open(
    path: storagePaths.databaseFilePath,
  );
  sl.registerSingleton<AppDatabase>(database);

  sl.registerLazySingleton<AppPreferencesRepository>(
    () => AppPreferencesRepository(sl<AppDatabase>()),
  );

  final LocaleCubit localeCubit = LocaleCubit(sl<AppPreferencesRepository>());
  await localeCubit.loadSavedLocale();
  sl.registerSingleton<LocaleCubit>(localeCubit);

  final ThemeCubit themeCubit = ThemeCubit(sl<AppPreferencesRepository>());
  await themeCubit.loadSavedTheme();
  sl.registerSingleton<ThemeCubit>(themeCubit);

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepository(sl<AppDatabase>()),
  );

  final AuthCubit authCubit = AuthCubit(sl<AuthRepository>());
  await authCubit.initialize();
  sl.registerSingleton<AuthCubit>(authCubit);

  sl.registerLazySingleton<InventoryRepository>(
    () => InventoryRepository(sl<AppDatabase>(), sl<AppStoragePaths>()),
  );

  sl.registerLazySingleton<SalesRepository>(
    () => SalesRepository(sl<AppDatabase>()),
  );

  sl.registerLazySingleton<WorkersRepository>(
    () => WorkersRepository(sl<AppDatabase>(), sl<AppStoragePaths>()),
  );

  sl.registerLazySingleton<DashboardRepository>(
    () => DashboardRepository(sl<AppDatabase>()),
  );

  sl.registerLazySingleton<NotificationService>(
    () => NotificationService(sl<AppDatabase>()),
  );

  sl.registerLazySingleton<ReportsRepository>(
    () => ReportsRepository(sl<AppDatabase>(), sl<AppStoragePaths>()),
  );

  sl.registerLazySingleton<BackupService>(
    () => BackupService(sl<AppDatabase>(), sl<AppStoragePaths>()),
  );
  sl.registerLazySingleton<DataCleanupService>(
    () => DataCleanupService(sl<AppDatabase>()),
  );
}

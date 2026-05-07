import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/datasources/nfc_local_datasource.dart';
import 'data/repositories/nfc_repository_impl.dart';
import 'domain/repositories/nfc_repository.dart';
import 'domain/usecases/clear_scan_history.dart';
import 'domain/usecases/get_scan_history.dart';
import 'domain/usecases/is_nfc_supported.dart';
import 'domain/usecases/save_scan_log.dart';
import 'domain/usecases/scan_nfc_tag.dart';
import 'presentation/cubit/nfc_cubit.dart';

final sl = GetIt.instance;

Future<void> init() async {
  sl.registerFactory(
    () => NfcCubit(
      isNfcSupported: sl(),
      scanNfcTag: sl(),
      getScanHistory: sl(),
      saveScanLog: sl(),
      clearScanHistory: sl(),
    ),
  );

  sl.registerLazySingleton(() => IsNfcSupported(sl()));
  sl.registerLazySingleton(() => ScanNfcTag(sl()));
  sl.registerLazySingleton(() => GetScanHistory(sl()));
  sl.registerLazySingleton(() => SaveScanLog(sl()));
  sl.registerLazySingleton(() => ClearScanHistory(sl()));

  sl.registerLazySingleton<NFCRepository>(
    () => NFCRepositoryImpl(localDataSource: sl()),
  );

  sl.registerLazySingleton<NFCLocalDataSource>(
    () => NFCLocalDataSourceImpl(sharedPreferences: sl()),
  );

  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
}

import 'package:get_it/get_it.dart';
import 'package:event_management_system/features/maintenance/presentation/bloc/membership_bloc.dart';
import 'package:event_management_system/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:event_management_system/features/transactions/data/repositories/transaction_repository_impl.dart';
import '../../features/maintenance/domain/repositories/membership_repository.dart';
import '../../features/maintenance/domain/repositories/membership_repository_impl.dart';

final sl = GetIt.instance;

Future<void> setupDependencies() async {
  sl.registerLazySingleton<MembershipRepository>(
    () => MembershipRepositoryImpl(),
  );

  sl.registerFactory<MembershipBloc>(
    () => MembershipBloc(sl<MembershipRepository>()),
  );

  sl.registerLazySingleton<TransactionRepository>(
    () => TransactionRepositoryImpl(),
  );
}

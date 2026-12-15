import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'app.dart';
import 'core/network/api_client.dart';
import 'core/storage/token_storage.dart';
import 'features/auth/data/datasources/auth_remote_datasource.dart';
import 'features/auth/data/repositories/auth_repo_impl.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // load environment variables
  await dotenv.load(fileName: ".env");

  // Initialize API client
  final apiClient = await ApiClient.create();

  // Initialize token storage
  final tokenStorage = TokenStorage();

  // Initialize remote data source
  final remoteDataSource = AuthRemoteDataSource(apiClient);

  // Initialize auth repository
  final authRepository = AuthRepositoryImpl(
    tokenStorage: tokenStorage,
    remoteDataSource: remoteDataSource,
  );

  // Initialize auth bloc
  final authBloc = AuthBloc(authRepository: authRepository);
  runApp(VesperApp(authBloc: authBloc));
}

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:vesper/features/auth/presentation/bloc/auth_event.dart';
import 'package:vesper/features/home/data/datasources/home_remote_datasource.dart';
import 'package:vesper/features/home/data/repositories/home_repository_impl.dart';
import 'package:vesper/features/playback/data/datasources/playback_remote_datasource.dart';
import 'package:vesper/features/playback/data/repositories/playback_repository_impl.dart';
import 'package:vesper/features/upload/data/datasources/upload_remote_datasource.dart';
import 'package:vesper/features/upload/data/repositories/upload_repository_impl.dart';
import 'app.dart';
import 'core/network/api_client.dart';
import 'core/storage/token_storage.dart';
import 'features/auth/data/datasources/auth_remote_datasource.dart';
import 'features/auth/data/repositories/auth_repo_impl.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/upload/domain/repositories/upload_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // load environment variables
  await dotenv.load(fileName: ".env");

  // Initialize token storage
  final tokenStorage = TokenStorage();

  // Initialize API client
  final apiClient = await ApiClient.create(tokenStorage: tokenStorage);

  // Initialize remote data source
  final authDataSource = AuthRemoteDataSource(apiClient);

  // Initialize auth repository
  final authRepository = AuthRepositoryImpl(
    tokenStorage: tokenStorage,
    remoteDataSource: authDataSource,
  );

  // Initialize auth bloc
  final authBloc = AuthBloc(authRepository: authRepository)
    ..add(SessionRestoreRequested());

  // Home
  final homeDataSource = HomeRemoteDataSource(apiClient);
  final homeRepository = HomeRepositoryImpl(remoteDataSource: homeDataSource);

  // Video playback
  // Initialize playback repository
  final playbackDataSource = PlaybackRemoteDatasource(apiClient);
  final playbackRepository = PlaybackRepositoryImpl(
    datasource: playbackDataSource,
  );

  // Upload video
  final uploadDataSource = UploadRemoteDataSource(apiClient);

  UploadRepository createUploadRepository(String userId) {
    return UploadRepositoryImpl(
      remoteDataSource: uploadDataSource,
      draftKey: 'vesper_upload_draft_$userId',
    );
  }

  runApp(
    VesperApp(
      authBloc: authBloc,
      homeRepository: homeRepository,
      videoPlaybackRepository: playbackRepository,
      createUploadRepository: createUploadRepository,
    ),
  );
}

import 'package:hydrated_bloc/hydrated_bloc.dart';

/// {@template hydrated_storage_directory}
/// A platform-agnostic storage directory representation.
/// {@endtemplate}
class HydratedStorageDirectory {
  /// {@macro hydrated_storage_directory}
  const HydratedStorageDirectory(this.path);

  /// The path to the storage directory.
  final String path;

  /// Sentinel directory used to determine that web storage should be used
  /// when initializing [HydratedStorage].
  ///
  /// ```dart
  /// await HydratedStorage.build(
  ///   storageDirectory: HydratedStorageDirectory.web,
  /// );
  /// ```
  static const web = HydratedStorageDirectory('');
}

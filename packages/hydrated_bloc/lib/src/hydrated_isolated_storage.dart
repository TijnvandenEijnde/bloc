import 'dart:async';

import 'package:hive_ce/hive.dart';
import 'package:hydrated_bloc/src/hydrated_cipher.dart';
import 'package:hydrated_bloc/src/hydrated_storage_directory.dart';
import 'package:hydrated_bloc/src/storage.dart';
import 'package:meta/meta.dart';
import 'package:synchronized/synchronized.dart';

/// {@template hydrated_isolated_storage}
/// Implementation of [Storage] which uses [IsolatedHive] from [package:hive_ce](https://pub.dev/packages/hive_ce)
/// to persist and retrieve state changes with multi-isolate support.
/// This allows multiple isolates to safely access the same storage concurrently.
/// {@endtemplate}
class HydratedIsolatedStorage implements Storage {
  /// {@macro hydrated_isolated_storage}
  @visibleForTesting
  HydratedIsolatedStorage(this._box);

  /// Returns an instance of [HydratedIsolatedStorage].
  /// [storageDirectory] is required.
  ///
  /// ```dart
  /// import 'package:flutter/material.dart';
  /// import 'package:hydrated_bloc/hydrated_bloc.dart';
  /// import 'package:path_provider/path_provider.dart';
  ///
  /// Future<void> main() async {
  ///   WidgetsFlutterBinding.ensureInitialized();
  ///   HydratedBloc.storage = await HydratedIsolatedStorage.build(
  ///     storageDirectory: HydratedStorageDirectory(
  ///       (await getApplicationDocumentsDirectory()).path,
  ///     ),
  ///     isolateNameServer: const IsolateNameServer(),
  ///   );
  ///   runApp(App());
  /// }
  /// ```
  ///
  /// With [encryptionCipher] you can provide custom encryption.
  /// Following snippet shows how to make default one:
  /// ```dart
  /// import 'package:crypto/crypto.dart';
  /// import 'package:hydrated_bloc/hydrated_bloc.dart';
  ///
  /// const password = 'hydration';
  /// final byteskey = sha256.convert(utf8.encode(password)).bytes;
  /// return HydratedAesCipher(byteskey);
  /// ```
  static Future<HydratedIsolatedStorage> build({
    required HydratedStorageDirectory storageDirectory,
    required IsolateNameServer isolateNameServer,
    HydratedCipher? encryptionCipher,
  }) {
    return _lock.synchronized(() async {
      await IsolatedHive.init(
        storageDirectory.path,
        isolateNameServer: isolateNameServer,
      );
      final box = await IsolatedHive.openBox<dynamic>(
        'hydrated_box',
        encryptionCipher: encryptionCipher,
      );

      return HydratedIsolatedStorage(box);
    });
  }

  static final _lock = Lock();

  final IsolatedBox<dynamic> _box;

  @override
  Future<dynamic> read(String key) async =>
      _box.isOpen ? await _box.get(key) : null;

  @override
  Future<void> write(String key, dynamic value) async {
    if (_box.isOpen) {
      return _lock.synchronized(() => _box.put(key, value));
    }
  }

  @override
  Future<void> delete(String key) async {
    if (_box.isOpen) {
      return _lock.synchronized(() => _box.delete(key));
    }
  }

  @override
  Future<void> clear() async {
    if (_box.isOpen) {
      return _lock.synchronized(_box.clear);
    }
  }

  @override
  Future<void> close() async {
    if (_box.isOpen) {
      return _lock.synchronized(_box.close);
    }
  }
}

import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/study_state.dart';

class LocalStateRepository {
  LocalStateRepository({Future<Directory> Function()? directoryProvider})
    : _directoryProvider =
          directoryProvider ?? getApplicationDocumentsDirectory;

  static const _fileName = 'study_state.json';

  final Future<Directory> Function() _directoryProvider;

  Future<LocalStudyState> load() async {
    final directory = await _directoryProvider();
    final stateFile = File(
      '${directory.path}${Platform.pathSeparator}$_fileName',
    );
    final backupFile = File('${stateFile.path}.bak');
    if (!await stateFile.exists() && await backupFile.exists()) {
      await backupFile.rename(stateFile.path);
    }
    if (!await stateFile.exists()) return LocalStudyState.empty();

    final decoded = jsonDecode(await stateFile.readAsString());
    return LocalStudyState.fromJson(decoded);
  }

  Future<void> save(LocalStudyState state) async {
    final directory = await _directoryProvider();
    await directory.create(recursive: true);
    final stateFile = File(
      '${directory.path}${Platform.pathSeparator}$_fileName',
    );
    final temporaryFile = File('${stateFile.path}.tmp');
    final backupFile = File('${stateFile.path}.bak');
    await temporaryFile.writeAsString(jsonEncode(state.toJson()), flush: true);

    if (await backupFile.exists()) await backupFile.delete();
    final hadState = await stateFile.exists();
    if (hadState) await stateFile.rename(backupFile.path);
    try {
      await temporaryFile.rename(stateFile.path);
      if (await backupFile.exists()) await backupFile.delete();
    } catch (_) {
      if (!await stateFile.exists() && await backupFile.exists()) {
        await backupFile.rename(stateFile.path);
      }
      rethrow;
    } finally {
      if (await temporaryFile.exists()) await temporaryFile.delete();
    }
  }
}

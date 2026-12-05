import 'dart:io';

bool get isFlutterTestEnvironment {
  try {
    return Platform.environment.containsKey('FLUTTER_TEST');
  } catch (_) {
    return false;
  }
}

String? tryReadLocalFileSync(List<String> candidatePaths) {
  for (final p in candidatePaths) {
    try {
      final f = File(p);
      if (f.existsSync()) {
        return f.readAsStringSync();
      }
    } catch (_) {}
  }
  return null;
}

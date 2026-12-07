import 'dart:convert';
import 'dart:io';

const _requiredKeys = <String>[
  'FIREBASE_WEB_API_KEY',
  'FIREBASE_WEB_APP_ID',
  'FIREBASE_WEB_MESSAGING_SENDER_ID',
  'FIREBASE_WEB_PROJECT_ID',
  'FIREBASE_WEB_AUTH_DOMAIN',
  'FIREBASE_WEB_STORAGE_BUCKET',
  'FIREBASE_WEB_MEASUREMENT_ID',
  'FIREBASE_ANDROID_API_KEY',
  'FIREBASE_ANDROID_APP_ID',
  'FIREBASE_ANDROID_MESSAGING_SENDER_ID',
  'FIREBASE_ANDROID_PROJECT_ID',
  'FIREBASE_ANDROID_STORAGE_BUCKET',
  'FIREBASE_IOS_API_KEY',
  'FIREBASE_IOS_APP_ID',
  'FIREBASE_IOS_MESSAGING_SENDER_ID',
  'FIREBASE_IOS_PROJECT_ID',
  'FIREBASE_IOS_STORAGE_BUCKET',
  'FIREBASE_IOS_BUNDLE_ID',
];

void main() {
  final localValues = _readDotEnv();
  final environment = Platform.environment;
  final values = <String, String>{};
  final missing = <String>[];

  for (final key in _requiredKeys) {
    final value = environment[key] ?? localValues[key];
    if (value == null || value.isEmpty) {
      missing.add(key);
    } else {
      values[key] = value;
    }
  }

  if (missing.isNotEmpty) {
    stderr.writeln('Missing Firebase configuration: ${missing.join(', ')}');
    exitCode = 1;
    return;
  }

  File('lib/firebase_options.dart').writeAsStringSync(_generate(values));
  File('lib/app_config.dart').writeAsStringSync(
    _generateAppConfig(
      environment['PLANT_DISEASE_API_URL'] ??
          localValues['PLANT_DISEASE_API_URL'] ??
          '',
    ),
  );
}

Map<String, String> _readDotEnv() {
  final file = File('.env');
  if (!file.existsSync()) {
    return const {};
  }

  final values = <String, String>{};
  final lines = file.readAsLinesSync();
  for (var index = 0; index < lines.length; index++) {
    var line = lines[index].trim();
    if (line.isEmpty || line.startsWith('#')) {
      continue;
    }
    if (line.startsWith('export ')) {
      line = line.substring('export '.length);
    }

    final separator = line.indexOf('=');
    if (separator <= 0) {
      throw FormatException('Invalid .env entry on line ${index + 1}.');
    }

    final key = line.substring(0, separator).trim();
    var value = line.substring(separator + 1).trim();
    if (value.startsWith('"') && value.endsWith('"') && value.length >= 2) {
      value = jsonDecode(value) as String;
    } else if (value.startsWith("'") &&
        value.endsWith("'") &&
        value.length >= 2) {
      value = value.substring(1, value.length - 1).replaceAll(r"\'", "'");
    }
    values[key] = value;
  }
  return values;
}

String _dartString(String value) => jsonEncode(value).replaceAll(r'$', r'\$');

String _generateAppConfig(String plantDiseaseApiUrl) =>
    '''
class AppConfig {
  static const String plantDiseaseApiUrl = ${_dartString(plantDiseaseApiUrl)};
}
''';

String _generate(Map<String, String> values) {
  String value(String key) => _dartString(values[key]!);

  return '''
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: ${value('FIREBASE_WEB_API_KEY')},
    appId: ${value('FIREBASE_WEB_APP_ID')},
    messagingSenderId: ${value('FIREBASE_WEB_MESSAGING_SENDER_ID')},
    projectId: ${value('FIREBASE_WEB_PROJECT_ID')},
    authDomain: ${value('FIREBASE_WEB_AUTH_DOMAIN')},
    storageBucket: ${value('FIREBASE_WEB_STORAGE_BUCKET')},
    measurementId: ${value('FIREBASE_WEB_MEASUREMENT_ID')},
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: ${value('FIREBASE_ANDROID_API_KEY')},
    appId: ${value('FIREBASE_ANDROID_APP_ID')},
    messagingSenderId: ${value('FIREBASE_ANDROID_MESSAGING_SENDER_ID')},
    projectId: ${value('FIREBASE_ANDROID_PROJECT_ID')},
    storageBucket: ${value('FIREBASE_ANDROID_STORAGE_BUCKET')},
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: ${value('FIREBASE_IOS_API_KEY')},
    appId: ${value('FIREBASE_IOS_APP_ID')},
    messagingSenderId: ${value('FIREBASE_IOS_MESSAGING_SENDER_ID')},
    projectId: ${value('FIREBASE_IOS_PROJECT_ID')},
    storageBucket: ${value('FIREBASE_IOS_STORAGE_BUCKET')},
    iosBundleId: ${value('FIREBASE_IOS_BUNDLE_ID')},
  );
}
''';
}

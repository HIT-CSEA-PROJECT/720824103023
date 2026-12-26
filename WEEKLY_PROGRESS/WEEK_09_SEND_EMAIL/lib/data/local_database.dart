import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sembast/sembast_io.dart';
import 'package:sembast_web/sembast_web.dart';

Future<Database> openCampusEventDatabase() async {
  if (kIsWeb) {
    return databaseFactoryWeb.openDatabase('campusevent_week9.db');
  }

  final supportDirectory = await getApplicationSupportDirectory();
  await supportDirectory.create(recursive: true);
  final databasePath = path.join(supportDirectory.path, 'campusevent_week9.db');
  return databaseFactoryIo.openDatabase(databasePath);
}

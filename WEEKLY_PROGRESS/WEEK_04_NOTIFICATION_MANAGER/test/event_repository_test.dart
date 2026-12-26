import 'package:flutter_test/flutter_test.dart';
import 'package:sembast/sembast_memory.dart';
import 'package:week_04_notification_manager/data/event_repository.dart';

void main() {
  test('event records survive reopening and support CRUD operations', () async {
    final factory = newDatabaseFactoryMemory();
    var database = await factory.openDatabase('repository-test.db');
    var repository = CampusEventRepository(database);
    final eventDate = DateTime(2026, 12, 25);

    final id = await repository.insert(
      CampusEventRecord(
        name: 'Student Forum',
        description: 'Department event',
        fee: 100,
        eventDate: eventDate,
      ),
    );

    var records = await repository.readAll();
    expect(records, hasLength(1));
    expect(records.single.id, id);

    await database.close();
    database = await factory.openDatabase('repository-test.db');
    repository = CampusEventRepository(database);
    records = await repository.readAll();
    expect(records.single.name, 'Student Forum');

    await repository.update(
      CampusEventRecord(
        id: id,
        name: 'Updated Student Forum',
        description: 'Updated details',
        fee: 175,
        eventDate: eventDate,
      ),
    );
    records = await repository.readAll();
    expect(records.single.name, 'Updated Student Forum');
    expect(records.single.fee, 175);

    await repository.delete(id);
    expect(await repository.readAll(), isEmpty);
    await database.close();
  });
}

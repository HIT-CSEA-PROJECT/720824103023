import 'package:sembast/sembast.dart';

class CampusEventRecord {
  const CampusEventRecord({
    this.id,
    required this.name,
    required this.description,
    required this.fee,
    required this.eventDate,
  });

  final int? id;
  final String name;
  final String description;
  final double fee;
  final DateTime eventDate;

  Map<String, Object?> toMap() => {
    'name': name,
    'description': description,
    'fee': fee,
    'eventDate': eventDate.toIso8601String(),
  };

  factory CampusEventRecord.fromSnapshot(
    RecordSnapshot<int, Map<String, Object?>> snapshot,
  ) {
    final value = snapshot.value;
    final name = value['name'];
    final description = value['description'];
    final fee = value['fee'];
    final dateText = value['eventDate'];
    if (name is! String ||
        description is! String ||
        fee is! num ||
        dateText is! String) {
      throw const FormatException('Stored campus event has invalid fields.');
    }

    final eventDate = DateTime.tryParse(dateText);
    if (eventDate == null) {
      throw const FormatException('Stored campus event has an invalid date.');
    }

    return CampusEventRecord(
      id: snapshot.key,
      name: name,
      description: description,
      fee: fee.toDouble(),
      eventDate: eventDate,
    );
  }
}

class CampusEventRepository {
  CampusEventRepository(this.database);

  final Database database;
  final StoreRef<int, Map<String, Object?>> _events = intMapStoreFactory.store(
    'campus_events',
  );

  Future<int> insert(CampusEventRecord event) =>
      _events.add(database, event.toMap());

  Future<List<CampusEventRecord>> readAll() async {
    final snapshots = await _events.find(
      database,
      finder: Finder(sortOrders: [SortOrder('eventDate')]),
    );
    return snapshots.map(CampusEventRecord.fromSnapshot).toList();
  }

  Future<void> update(CampusEventRecord event) async {
    final id = event.id;
    if (id == null) {
      throw ArgumentError.value(id, 'event.id', 'An ID is required to update.');
    }
    final updated = await _events.record(id).update(database, event.toMap());
    if (updated == null) {
      throw StateError('Event $id no longer exists in the database.');
    }
  }

  Future<void> delete(int id) async {
    final deleted = await _events.record(id).delete(database);
    if (deleted == null) {
      throw StateError('Event $id no longer exists in the database.');
    }
  }
}

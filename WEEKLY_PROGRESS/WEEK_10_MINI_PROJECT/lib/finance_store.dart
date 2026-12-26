import 'package:flutter/foundation.dart';

import 'api_service.dart';

const academicYears = ['2nd Year', '3rd Year'];
const classesByYear = {
  '2nd Year': ['CSE-A', 'CSE-B', 'CSE-C'],
  '3rd Year': ['CSE-A', 'CSE-B', 'CSE-C'],
};

enum PaymentStatus { paid, pending, failed, verificationPending }

class Student {
  Student({
    required this.id,
    required this.name,
    required this.registerNumber,
    required this.year,
    required this.className,
    required this.classId,
    this.email,
    this.phoneNumber,
    this.isActive = true,
  });

  final int id;
  String name;
  String registerNumber;
  String year;
  String className;
  final int classId;
  String? email;
  String? phoneNumber;
  bool isActive;
}

class CampusEvent {
  CampusEvent({
    required this.id,
    required this.name,
    required this.description,
    required this.date,
    required this.year,
    required this.fee,
    required this.budget,
    required this.classes,
    this.status = 'Upcoming',
  });

  final int id;
  String name;
  String description;
  DateTime date;
  String year;
  double fee;
  double budget;
  List<String> classes;
  String status;
}

class StudentPayment {
  StudentPayment({
    this.id,
    required this.studentId,
    required this.eventId,
    required this.amount,
    required this.date,
    required this.method,
    required this.status,
    required this.receiptNumber,
  });

  final int? id;

  final int studentId;
  final int eventId;
  double amount;
  DateTime date;
  String method;
  PaymentStatus status;
  String receiptNumber;
}

class EventExpense {
  EventExpense({
    required this.id,
    required this.eventId,
    required this.category,
    required this.description,
    required this.amount,
    required this.date,
    required this.method,
    required this.receiptReference,
  });

  final int id;
  final int eventId;
  String category;
  String description;
  double amount;
  DateTime date;
  String method;
  String receiptReference;
}

class FinanceStore extends ChangeNotifier {
  final List<Student> students = [];
  final List<CampusEvent> events = [];
  final List<StudentPayment> payments = [];
  final List<EventExpense> expenses = [];

  final Map<String, int> _classIds = {};

  Future<void> initialize() async {
    final classRows = await apiService.getList('/api/classes');
    _classIds
      ..clear()
      ..addEntries(
        classRows.map((row) {
          final item = row as Map<String, dynamic>;
          return MapEntry(
            _classKey(item['academicYear'] as String, item['name'] as String),
            item['id'] as int,
          );
        }),
      );

    final rows = await Future.wait([
      apiService.getList('/api/students'),
      apiService.getList('/api/events'),
      apiService.getList('/api/payments'),
      apiService.getList('/api/expenses'),
    ]);

    students
      ..clear()
      ..addAll(
        rows[0].map((value) {
          final item = value as Map<String, dynamic>;
          return Student(
            id: item['id'] as int,
            name: item['name'] as String,
            registerNumber: item['registerNumber'] as String,
            year: item['academicYear'] as String,
            className: item['className'] as String,
            classId: item['classId'] as int,
            email: item['email'] as String?,
            phoneNumber: item['phoneNumber'] as String?,
            isActive: item['active'] as bool,
          );
        }),
      );

    events
      ..clear()
      ..addAll(
        rows[1].map((value) {
          final item = value as Map<String, dynamic>;
          final eventClasses = (item['classes'] as List<dynamic>)
              .map((value) => value as Map<String, dynamic>)
              .toList();
          return CampusEvent(
            id: item['id'] as int,
            name: item['name'] as String,
            description: item['description'] as String,
            date: DateTime.parse(item['eventDate'] as String),
            year: item['academicYear'] as String,
            fee: (item['participationFee'] as num).toDouble(),
            budget: (item['budget'] as num).toDouble(),
            classes: eventClasses
                .map((classItem) => classItem['name'] as String)
                .toList(),
            status: _eventStatusLabel(item['status'] as String),
          );
        }),
      );

    final grouped = <String, List<Map<String, dynamic>>>{};
    for (final value in rows[2]) {
      final item = value as Map<String, dynamic>;
      final key = '${item['eventId']}:${item['studentId']}';
      grouped.putIfAbsent(key, () => []).add(item);
    }
    payments
      ..clear()
      ..addAll(
        grouped.values.map((history) {
          history.sort(
            (a, b) => (a['paymentDate'] as String).compareTo(
              b['paymentDate'] as String,
            ),
          );
          final latest = history.last;
          final valid = history.where((item) => item['status'] != 'FAILED');
          final amount = valid.fold<double>(
            0,
            (sum, item) => sum + (item['amount'] as num).toDouble(),
          );
          final event = eventById(latest['eventId'] as int);
          final fee = event?.fee ?? 0;
          final hasVerificationPending = history.any(
            (item) => item['status'] == 'VERIFICATION_PENDING',
          );
          final status = amount >= fee && fee > 0
              ? PaymentStatus.paid
              : hasVerificationPending
              ? PaymentStatus.verificationPending
              : history.any((item) => item['status'] == 'FAILED')
              ? PaymentStatus.failed
              : PaymentStatus.pending;
          return StudentPayment(
            id: latest['id'] as int?,
            studentId: latest['studentId'] as int,
            eventId: latest['eventId'] as int,
            amount: amount,
            date: DateTime.parse(latest['paymentDate'] as String),
            method: latest['method'] == 'CASH' ? 'Cash' : 'Online',
            status: status,
            receiptNumber: (latest['receiptNumber'] as String?) ?? '',
          );
        }),
      );

    expenses
      ..clear()
      ..addAll(
        rows[3].map((value) {
          final item = value as Map<String, dynamic>;
          return EventExpense(
            id: item['id'] as int,
            eventId: item['eventId'] as int,
            category: _expenseCategoryLabel(item['category'] as String),
            description: item['description'] as String,
            amount: (item['amount'] as num).toDouble(),
            date: DateTime.parse(item['expenseDate'] as String),
            method: item['method'] as String,
            receiptReference: item['receiptReference'] as String,
          );
        }),
      );
    notifyListeners();
  }

  List<Student> get activeStudents =>
      students.where((student) => student.isActive).toList();

  List<Student> studentsFor(String year, String className) => activeStudents
      .where(
        (student) => student.year == year && student.className == className,
      )
      .toList();

  Student? studentById(int id) {
    for (final student in students) {
      if (student.id == id) return student;
    }
    return null;
  }

  CampusEvent? eventById(int id) {
    for (final event in events) {
      if (event.id == id) return event;
    }
    return null;
  }

  int? classIdFor(String year, String className) =>
      _classIds[_classKey(year, className)];

  Future<void> saveStudent({
    int? id,
    required String name,
    required String registerNumber,
    required String year,
    required String className,
    String? email,
    String? phoneNumber,
  }) async {
    final classId = _classIds[_classKey(year, className)];
    if (classId == null) {
      throw const ApiException('The selected class is not available.');
    }
    await apiService.sendJson(
      id == null ? 'POST' : 'PUT',
      id == null ? '/api/students' : '/api/students/$id',
      {
        'name': name.trim(),
        'registerNumber': registerNumber.trim(),
        'classId': classId,
        'email': email?.trim(),
        'phoneNumber': phoneNumber?.trim(),
      },
    );
    await initialize();
  }

  Future<void> archiveStudent(int id) async {
    await apiService.sendJson('DELETE', '/api/students/$id');
    await initialize();
  }

  Future<void> saveEvent({
    int? id,
    required String name,
    required String description,
    required DateTime date,
    required String year,
    required double fee,
    required double budget,
    required List<String> classes,
    String status = 'Upcoming',
  }) async {
    if (classes.isEmpty) {
      throw ArgumentError('Choose at least one participating class.');
    }
    final classIds = classes
        .map((name) => _classIds[_classKey(year, name)])
        .whereType<int>()
        .toList();
    if (classIds.length != classes.length) {
      throw const ApiException('One or more selected classes are unavailable.');
    }
    await apiService.sendJson(
      id == null ? 'POST' : 'PUT',
      id == null ? '/api/events' : '/api/events/$id',
      {
        'name': name.trim(),
        'description': description.trim(),
        'eventDate': _dateString(date),
        'academicYearCode': _yearCode(year),
        'participationFee': fee,
        'budget': budget,
        'classIds': classIds,
        'status': _eventStatusCode(status),
      },
    );
    await initialize();
  }

  StudentPayment? paymentFor(int eventId, int studentId) {
    for (final payment in payments) {
      if (payment.eventId == eventId && payment.studentId == studentId) {
        return payment;
      }
    }
    return null;
  }

  Future<void> recordPayment({
    required int eventId,
    required int studentId,
    required double amount,
    required DateTime date,
    required String method,
    required String classViceName,
    String? transactionReference,
  }) async {
    await apiService.sendJson('POST', '/api/payments', {
      'eventId': eventId,
      'studentId': studentId,
      'amount': amount,
      'paymentDate': _dateString(date),
      'method': method.toUpperCase(),
      'classViceName': classViceName.trim(),
      if (transactionReference != null &&
          transactionReference.trim().isNotEmpty)
        'transactionReference': transactionReference.trim(),
    });
    await initialize();
  }

  Future<void> recordExpense({
    required int eventId,
    required String category,
    required String description,
    required double amount,
    required DateTime date,
    required String method,
    required String receiptReference,
  }) async {
    await apiService.sendJson('POST', '/api/expenses', {
      'eventId': eventId,
      'category': _expenseCategoryCode(category),
      'description': description.trim(),
      'amount': amount,
      'expenseDate': _dateString(date),
      'method': method,
      'receiptReference': receiptReference.trim(),
    });
    await initialize();
  }

  Future<void> deleteEvent(int id) async {
    await apiService.sendJson('DELETE', '/api/events/$id');
    await initialize();
  }

  Future<void> deleteExpense(int id) async {
    await apiService.sendJson('DELETE', '/api/expenses/$id');
    await initialize();
  }

  Future<void> updateExpense({
    required int id,
    required int eventId,
    required String category,
    required String description,
    required double amount,
    required DateTime date,
    required String method,
    required String receiptReference,
  }) async {
    await apiService.sendJson('PUT', '/api/expenses/$id', {
      'eventId': eventId,
      'category': _expenseCategoryCode(category),
      'description': description.trim(),
      'amount': amount,
      'expenseDate': _dateString(date),
      'method': method,
      'receiptReference': receiptReference.trim(),
    });
    await initialize();
  }

  Future<void> deletePayment(int id) async {
    await apiService.sendJson('DELETE', '/api/payments/$id');
    await initialize();
  }

  double expectedFor(CampusEvent event) =>
      activeStudents
          .where(
            (student) =>
                student.year == event.year &&
                event.classes.contains(student.className),
          )
          .length *
      event.fee;

  List<Student> participantsFor(CampusEvent event) => activeStudents
      .where(
        (student) =>
            student.year == event.year &&
            event.classes.contains(student.className),
      )
      .toList();

  double collectedFor(CampusEvent event) => payments
      .where((payment) => payment.eventId == event.id && _isVerified(payment))
      .fold(0, (total, payment) => total + payment.amount);

  double expensesFor(CampusEvent event) => expenses
      .where((expense) => expense.eventId == event.id)
      .fold(0, (total, expense) => total + expense.amount);

  double get totalCollected => payments
      .where(_isVerified)
      .fold(0, (total, payment) => total + payment.amount);

  double get totalExpenses =>
      expenses.fold(0, (total, expense) => total + expense.amount);

  double get totalExpected =>
      events.fold(0, (total, event) => total + expectedFor(event));

  double get pendingAmount =>
      (totalExpected - totalCollected).clamp(0, double.infinity).toDouble();

  bool _isVerified(StudentPayment payment) =>
      payment.status == PaymentStatus.paid ||
      (payment.method == 'Cash' && payment.status == PaymentStatus.pending);

  String _classKey(String year, String name) => '$year|$name';

  String _yearCode(String year) => year == '2nd Year' ? 'YEAR_2' : 'YEAR_3';

  String _dateString(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  String _eventStatusCode(String status) => switch (status) {
    'In Progress' => 'IN_PROGRESS',
    'Completed' => 'COMPLETED',
    'Cancelled' => 'CANCELLED',
    _ => 'UPCOMING',
  };

  String _eventStatusLabel(String status) => switch (status) {
    'IN_PROGRESS' => 'In Progress',
    'COMPLETED' => 'Completed',
    'CANCELLED' => 'Cancelled',
    _ => 'Upcoming',
  };

  String _expenseCategoryCode(String category) =>
      category.toUpperCase().replaceAll(' ', '_');

  String _expenseCategoryLabel(String category) => switch (category) {
    'TRANSPORTATION' => 'Transportation',
    'PRINTING' => 'Printing',
    'EQUIPMENT' => 'Equipment',
    'CERTIFICATES' => 'Certificates',
    'OTHER_EXPENSES' => 'Other expenses',
    _ => category[0] + category.substring(1).toLowerCase(),
  };
}

final financeStore = FinanceStore();

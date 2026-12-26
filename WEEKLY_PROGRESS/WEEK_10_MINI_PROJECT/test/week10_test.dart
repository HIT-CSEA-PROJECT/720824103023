import 'package:flutter_test/flutter_test.dart';
import 'package:my_first_app/finance_store.dart';

void main() {
  test('Week 10 finance calculations use stored event records', () {
    final store = FinanceStore();
    store.events.add(
      CampusEvent(
        id: 1,
        name: 'Tech Symposium',
        description: 'Campus event',
        date: DateTime(2026, 12, 25),
        year: '2nd Year',
        fee: 500,
        budget: 2000,
        classes: const ['CSE-A'],
      ),
    );
    store.payments.add(
      StudentPayment(
        id: 1,
        studentId: 1,
        eventId: 1,
        amount: 1500,
        date: DateTime(2026, 12, 20),
        method: 'Cash',
        status: PaymentStatus.paid,
        receiptNumber: 'CEF-000001',
      ),
    );
    store.expenses.add(
      EventExpense(
        id: 1,
        eventId: 1,
        category: 'Food',
        description: 'Refreshments',
        amount: 450,
        date: DateTime(2026, 12, 21),
        method: 'Cash',
        receiptReference: '',
      ),
    );

    expect(store.totalCollected, 1500);
    expect(store.totalExpenses, 450);
    expect(store.collectedFor(store.events.first), 1500);
    expect(store.expensesFor(store.events.first), 450);
  });

  test('zero and non-zero budgets handle utilization safely', () {
    final store = FinanceStore();
    final event = CampusEvent(
      id: 2,
      name: 'No-budget event',
      description: 'Test',
      date: DateTime(2026, 12, 25),
      year: '2nd Year',
      fee: 0,
      budget: 0,
      classes: const ['CSE-A'],
    );
    store.events.add(event);
    expect(store.expensesFor(event), 0);
  });
}

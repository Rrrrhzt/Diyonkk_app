// نموذج المستخدم (لعملية تسجيل الدخول)
class AppUser {
  final int? id;
  final String username;
  final String password;

  AppUser({this.id, required this.username, required this.password});

  Map<String, dynamic> toMap() {
    return {'id': id, 'username': username, 'password': password};
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      id: map['id'],
      username: map['username'],
      password: map['password'],
    );
  }
}

// نموذج العميل
class Customer {
  final int? id;
  final String name;
  final double totalDebit; // المبالغ المدينة
  final double totalCredit; // المبالغ الدائنة

  Customer({this.id, required this.name, this.totalDebit = 0.0, this.totalCredit = 0.0});

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'total_debit': totalDebit, 'total_credit': totalCredit};
  }

  factory Customer.fromMap(Map<String, dynamic> map) {
    return Customer(
      id: map['id'],
      name: map['name'],
      totalDebit: map['total_debit']?.toDouble() ?? 0.0,
      totalCredit: map['total_credit']?.toDouble() ?? 0.0,
    );
  }
}

// نموذج الدين/العملية
class Debt {
  final int? id;
  final int customerId;
  final double amount;
  final String date;
  final String note;
  final int isPaid; // 0: غير مدفوع، 1: مدفوع
  final String type; // 'debit' or 'credit'

  Debt({
    this.id,
    required this.customerId,
    required this.amount,
    required this.date,
    required this.note,
    this.isPaid = 0,
    required this.type,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customer_id': customerId,
      'amount': amount,
      'date': date,
      'note': note,
      'is_paid': isPaid,
      'type': type,
    };
  }

  factory Debt.fromMap(Map<String, dynamic> map) {
    return Debt(
      id: map['id'],
      customerId: map['customer_id'],
      amount: map['amount']?.toDouble() ?? 0.0,
      date: map['date'],
      note: map['note'],
      isPaid: map['is_paid'] ?? 0,
      type: map['type'],
    );
  }
}

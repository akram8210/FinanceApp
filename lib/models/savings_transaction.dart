import 'package:cloud_firestore/cloud_firestore.dart';

enum TransactionType { deposit, withdraw }

class SavingsTransaction {
  final String id;
  final String goalId;
  final DateTime date;
  final double amount;
  final TransactionType type;
  final String? notes;

  SavingsTransaction({
    required this.id,
    required this.goalId,
    required this.date,
    required this.amount,
    required this.type,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'goalId': goalId,
      'date': Timestamp.fromDate(date),
      'amount': amount,
      'type': type.toString().split('.').last,
      'notes': notes,
    };
  }

  factory SavingsTransaction.fromMap(Map<String, dynamic> map, String documentId) {
    return SavingsTransaction(
      id: documentId,
      goalId: map['goalId'] ?? '',
      date: (map['date'] as Timestamp).toDate(),
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      type: map['type'] == 'withdraw' ? TransactionType.withdraw : TransactionType.deposit,
      notes: map['notes'],
    );
  }

  SavingsTransaction copyWith({
    String? id,
    String? goalId,
    DateTime? date,
    double? amount,
    TransactionType? type,
    String? notes,
  }) {
    return SavingsTransaction(
      id: id ?? this.id,
      goalId: goalId ?? this.goalId,
      date: date ?? this.date,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      notes: notes ?? this.notes,
    );
  }
}
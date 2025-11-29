import 'package:cloud_firestore/cloud_firestore.dart';

class Expense {
  final String id;
  final String userId;
  final DateTime date;
  final double amount;
  final String destinationName;
  final String? destinationTemplateId;
  final String category;
  final String? paymentMethod;
  final String? notes;
  final int month; // 1-12
  final int year; // e.g., 2023

  Expense({
    required this.id,
    required this.userId,
    required this.date,
    required this.amount,
    required this.destinationName,
    this.destinationTemplateId,
    required this.category,
    this.paymentMethod,
    this.notes,
    required this.month,
    required this.year,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'date': Timestamp.fromDate(date),
      'amount': amount,
      'destinationName': destinationName,
      'destinationTemplateId': destinationTemplateId,
      'category': category,
      'paymentMethod': paymentMethod,
      'notes': notes,
      'month': month,
      'year': year,
    };
  }

  factory Expense.fromMap(Map<String, dynamic> map, String documentId) {
    return Expense(
      id: documentId,
      userId: map['userId'] ?? '',
      date: (map['date'] as Timestamp).toDate(),
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      destinationName: map['destinationName'] ?? '',
      destinationTemplateId: map['destinationTemplateId'],
      category: map['category'] ?? '',
      paymentMethod: map['paymentMethod'],
      notes: map['notes'],
      month: map['month'] ?? 0,
      year: map['year'] ?? 0,
    );
  }

  Expense copyWith({
    String? id,
    String? userId,
    DateTime? date,
    double? amount,
    String? destinationName,
    String? destinationTemplateId,
    String? category,
    String? paymentMethod,
    String? notes,
    int? month,
    int? year,
  }) {
    return Expense(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      amount: amount ?? this.amount,
      destinationName: destinationName ?? this.destinationName,
      destinationTemplateId: destinationTemplateId ?? this.destinationTemplateId,
      category: category ?? this.category,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      notes: notes ?? this.notes,
      month: month ?? this.month,
      year: year ?? this.year,
    );
  }
}
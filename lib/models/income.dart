import 'package:cloud_firestore/cloud_firestore.dart';

class Income {
  final String id;
  final String userId;
  final DateTime date;
  final double amount;
  final String sourceName;
  final String? sourceTemplateId;
  final String category;
  final String? notes;
  final int month; // 1-12
  final int year; // e.g., 2023

  Income({
    required this.id,
    required this.userId,
    required this.date,
    required this.amount,
    required this.sourceName,
    this.sourceTemplateId,
    required this.category,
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
      'sourceName': sourceName,
      'sourceTemplateId': sourceTemplateId,
      'category': category,
      'notes': notes,
      'month': month,
      'year': year,
    };
  }

  factory Income.fromMap(Map<String, dynamic> map, String documentId) {
    return Income(
      id: documentId,
      userId: map['userId'] ?? '',
      date: (map['date'] as Timestamp).toDate(),
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      sourceName: map['sourceName'] ?? '',
      sourceTemplateId: map['sourceTemplateId'],
      category: map['category'] ?? '',
      notes: map['notes'],
      month: map['month'] ?? 0,
      year: map['year'] ?? 0,
    );
  }

  Income copyWith({
    String? id,
    String? userId,
    DateTime? date,
    double? amount,
    String? sourceName,
    String? sourceTemplateId,
    String? category,
    String? notes,
    int? month,
    int? year,
  }) {
    return Income(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      amount: amount ?? this.amount,
      sourceName: sourceName ?? this.sourceName,
      sourceTemplateId: sourceTemplateId ?? this.sourceTemplateId,
      category: category ?? this.category,
      notes: notes ?? this.notes,
      month: month ?? this.month,
      year: year ?? this.year,
    );
  }
}
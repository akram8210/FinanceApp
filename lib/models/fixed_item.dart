import 'package:cloud_firestore/cloud_firestore.dart';

enum FixedItemType { income, expense }

class FixedItem {
  final String id;
  final String userId;
  final FixedItemType type;
  final String name;
  final double amount;
  final String category;
  final String frequency; // 'monthly', 'weekly', 'yearly'
  final DateTime startDate;
  final DateTime? endDate;
  final bool isActive;
  final String? notes;

  FixedItem({
    required this.id,
    required this.userId,
    required this.type,
    required this.name,
    required this.amount,
    required this.category,
    required this.frequency,
    required this.startDate,
    this.endDate,
    this.isActive = true,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'type': type.toString().split('.').last,
      'name': name,
      'amount': amount,
      'category': category,
      'frequency': frequency,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': endDate != null ? Timestamp.fromDate(endDate!) : null,
      'isActive': isActive,
      'notes': notes,
    };
  }

  factory FixedItem.fromMap(Map<String, dynamic> map, String documentId) {
    return FixedItem(
      id: documentId,
      userId: map['userId'] ?? '',
      type: map['type'] == 'expense' ? FixedItemType.expense : FixedItemType.income,
      name: map['name'] ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      category: map['category'] ?? '',
      frequency: map['frequency'] ?? 'monthly',
      startDate: (map['startDate'] as Timestamp).toDate(),
      endDate: map['endDate'] != null ? (map['endDate'] as Timestamp).toDate() : null,
      isActive: map['isActive'] ?? true,
      notes: map['notes'],
    );
  }

  FixedItem copyWith({
    String? id,
    String? userId,
    FixedItemType? type,
    String? name,
    double? amount,
    String? category,
    String? frequency,
    DateTime? startDate,
    DateTime? endDate,
    bool? isActive,
    String? notes,
  }) {
    return FixedItem(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      frequency: frequency ?? this.frequency,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isActive: isActive ?? this.isActive,
      notes: notes ?? this.notes,
    );
  }
}
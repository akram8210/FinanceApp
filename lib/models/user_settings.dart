class UserSettings {
  final String userId;
  final String languageCode;
  final String themeMode; // 'light', 'dark', 'system'
  final String currency;
  final double lowMoneyThreshold;
  final List<String> defaultIncomeCategories;
  final List<String> defaultExpenseCategories;

  UserSettings({
    required this.userId,
    required this.languageCode,
    required this.themeMode,
    required this.currency,
    required this.lowMoneyThreshold,
    required this.defaultIncomeCategories,
    required this.defaultExpenseCategories,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'languageCode': languageCode,
      'themeMode': themeMode,
      'currency': currency,
      'lowMoneyThreshold': lowMoneyThreshold,
      'defaultIncomeCategories': defaultIncomeCategories,
      'defaultExpenseCategories': defaultExpenseCategories,
    };
  }

  factory UserSettings.fromMap(Map<String, dynamic> map) {
    return UserSettings(
      userId: map['userId'] ?? '',
      languageCode: map['languageCode'] ?? 'en',
      themeMode: map['themeMode'] ?? 'system',
      currency: map['currency'] ?? 'USD',
      lowMoneyThreshold: (map['lowMoneyThreshold'] as num?)?.toDouble() ?? 0.0,
      defaultIncomeCategories: List<String>.from(map['defaultIncomeCategories'] ?? []),
      defaultExpenseCategories: List<String>.from(map['defaultExpenseCategories'] ?? []),
    );
  }

  UserSettings copyWith({
    String? userId,
    String? languageCode,
    String? themeMode,
    String? currency,
    double? lowMoneyThreshold,
    List<String>? defaultIncomeCategories,
    List<String>? defaultExpenseCategories,
  }) {
    return UserSettings(
      userId: userId ?? this.userId,
      languageCode: languageCode ?? this.languageCode,
      themeMode: themeMode ?? this.themeMode,
      currency: currency ?? this.currency,
      lowMoneyThreshold: lowMoneyThreshold ?? this.lowMoneyThreshold,
      defaultIncomeCategories: defaultIncomeCategories ?? this.defaultIncomeCategories,
      defaultExpenseCategories: defaultExpenseCategories ?? this.defaultExpenseCategories,
    );
  }
}
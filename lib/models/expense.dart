import 'package:flutter/material.dart';

enum SplitMethod { equal, amount, percent }

extension SplitMethodX on SplitMethod {
  String get label {
    switch (this) {
      case SplitMethod.equal:
        return 'Partes iguales';
      case SplitMethod.amount:
        return 'Por cantidad';
      case SplitMethod.percent:
        return 'Por porcentaje';
    }
  }
}

enum ExpenseCategory { comida, transporte, hospedaje, ocio, otros }

extension ExpenseCategoryX on ExpenseCategory {
  String get label {
    switch (this) {
      case ExpenseCategory.comida:
        return 'Comida';
      case ExpenseCategory.transporte:
        return 'Transporte';
      case ExpenseCategory.hospedaje:
        return 'Hospedaje';
      case ExpenseCategory.ocio:
        return 'Ocio';
      case ExpenseCategory.otros:
        return 'Otros';
    }
  }

  IconData get icon {
    switch (this) {
      case ExpenseCategory.comida:
        return Icons.restaurant_rounded;
      case ExpenseCategory.transporte:
        return Icons.directions_car_rounded;
      case ExpenseCategory.hospedaje:
        return Icons.hotel_rounded;
      case ExpenseCategory.ocio:
        return Icons.celebration_rounded;
      case ExpenseCategory.otros:
        return Icons.receipt_long_rounded;
    }
  }

  Color get color {
    switch (this) {
      case ExpenseCategory.comida:
        return const Color(0xFFF59E0B);
      case ExpenseCategory.transporte:
        return const Color(0xFF3B82F6);
      case ExpenseCategory.hospedaje:
        return const Color(0xFF8B5CF6);
      case ExpenseCategory.ocio:
        return const Color(0xFFEC4899);
      case ExpenseCategory.otros:
        return const Color(0xFF10B981);
    }
  }
}

class Expense {
  final String id;
  final String groupId;
  String title;
  double amount;
  String paidBy;
  SplitMethod method;
  ExpenseCategory category;
  Map<String, double> shares; // userId -> cuánto le toca pagar
  DateTime date;

  Expense({
    required this.id,
    required this.groupId,
    required this.title,
    required this.amount,
    required this.paidBy,
    required this.method,
    required this.category,
    required this.shares,
    required this.date,
  });
}

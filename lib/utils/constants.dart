import 'package:flutter/material.dart';

// ─── Semantic Colors (theme-independent) ────────────────────
class AppColors {
  // Income / Expense
  static const Color income = Color(0xFF2E7D32);      // deep green
  static const Color incomeLight = Color(0xFFE8F5E9);  // green bg
  static const Color expense = Color(0xFFC62828);      // deep red
  static const Color expenseLight = Color(0xFFFFEBEE); // red bg
  static const Color transfer = Color(0xFF1565C0);     // blue
  static const Color transferLight = Color(0xFFE3F2FD);

  // Category colors (vibrant, flat — no gradients)
  static const Color catOrange = Color(0xFFE65100);
  static const Color catBlue = Color(0xFF1565C0);
  static const Color catPurple = Color(0xFF6A1B9A);
  static const Color catYellow = Color(0xFFF9A825);
  static const Color catTeal = Color(0xFF00838F);
  static const Color catPink = Color(0xFFAD1457);
  static const Color catIndigo = Color(0xFF283593);
  static const Color catBrown = Color(0xFF4E342E);
  static const Color catGreen = Color(0xFF2E7D32);
  static const Color catGrey = Color(0xFF546E7A);

  // Account chip colors
  static const Color accountCash = Color(0xFFF9A825);
  static const Color accountBank = Color(0xFF1565C0);
  static const Color accountSavings = Color(0xFFE65100);
}

// ─── Default Categories ─────────────────────────────────────
class DefaultCategories {
  static const List<Map<String, dynamic>> expense = [
    {'name': 'Food/Drinks', 'icon': 0xe532, 'color': 0xFFE65100},
    {'name': 'Transport', 'icon': 0xe1d5, 'color': 0xFF1565C0},
    {'name': 'Shopping', 'icon': 0xef3e, 'color': 0xFF6A1B9A},
    {'name': 'Bills', 'icon': 0xef63, 'color': 0xFF2E7D32},
    {'name': 'Entertainment', 'icon': 0xe40f, 'color': 0xFFAD1457},
    {'name': 'Health', 'icon': 0xe4c1, 'color': 0xFF00838F},
    {'name': 'Education', 'icon': 0xe80c, 'color': 0xFF283593},
    {'name': 'Housing', 'icon': 0xe318, 'color': 0xFF4E342E},
    {'name': 'Groceries', 'icon': 0xf1cc, 'color': 0xFF558B2F},
    {'name': 'Vehicle', 'icon': 0xe1d5, 'color': 0xFF37474F},
    {'name': 'Phone', 'icon': 0xe325, 'color': 0xFF00695C},
    {'name': 'Internet', 'icon': 0xe894, 'color': 0xFF0277BD},
    {'name': 'Subscriptions', 'icon': 0xe63b, 'color': 0xFF7B1FA2},
    {'name': 'Leisure', 'icon': 0xe559, 'color': 0xFFC62828},
    {'name': 'Others', 'icon': 0xe39d, 'color': 0xFF546E7A},
  ];

  static const List<Map<String, dynamic>> income = [
    {'name': 'Salary', 'icon': 0xe0b0, 'color': 0xFF2E7D32},
    {'name': 'Freelance', 'icon': 0xe8f9, 'color': 0xFF1565C0},
    {'name': 'Investment', 'icon': 0xe8e5, 'color': 0xFF6A1B9A},
    {'name': 'Gift', 'icon': 0xe8f1, 'color': 0xFFC62828},
    {'name': 'Business', 'icon': 0xe0af, 'color': 0xFFE65100},
    {'name': 'Others', 'icon': 0xe39d, 'color': 0xFF546E7A},
  ];
}

// ─── Account Types ──────────────────────────────────────────
enum AccountType { cash, bank, savings }

extension AccountTypeExtension on AccountType {
  String get label {
    switch (this) {
      case AccountType.cash:
        return 'Cash';
      case AccountType.bank:
        return 'Bank';
      case AccountType.savings:
        return 'Savings';
    }
  }

  IconData get icon {
    switch (this) {
      case AccountType.cash:
        return Icons.account_balance_wallet_outlined;
      case AccountType.bank:
        return Icons.account_balance_outlined;
      case AccountType.savings:
        return Icons.savings_outlined;
    }
  }

  Color get color {
    switch (this) {
      case AccountType.cash:
        return AppColors.accountCash;
      case AccountType.bank:
        return AppColors.accountBank;
      case AccountType.savings:
        return AppColors.accountSavings;
    }
  }
}

// ─── Transaction Type ───────────────────────────────────────
enum TransactionType { income, expense, transfer }

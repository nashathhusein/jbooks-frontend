import 'package:flutter/foundation.dart';

import '../models/account_model.dart';

/// Manages Chart of Accounts state, search, and CRUD operations.
class AccountService extends ChangeNotifier {
  AccountService._internal();

  static final AccountService instance = AccountService._internal();

  final List<Account> _accounts = [];

  List<Account> get accounts {
    final sorted = List<Account>.from(_accounts)
      ..sort((a, b) => a.accountCode.compareTo(b.accountCode));
    return List.unmodifiable(sorted);
  }

  /// Searches accounts only by [accountName] or [accountCode].
  List<Account> searchAccounts(String query) {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) return accounts;

    final matched = _accounts.where((account) {
      return account.accountName.toLowerCase().contains(normalizedQuery) ||
          account.accountCode.toLowerCase().contains(normalizedQuery);
    }).toList()
      ..sort((a, b) => a.accountCode.compareTo(b.accountCode));

    return matched;
  }

  /// Returns an account by [id], or null if not found.
  Account? getById(String id) {
    for (final account in _accounts) {
      if (account.id == id) return account;
    }
    return null;
  }

  /// Checks whether an account [code] already exists, optionally excluding [excludeId].
  bool isCodeTaken(String code, {String? excludeId}) {
    final normalized = code.trim().toLowerCase();
    return _accounts.any(
      (account) =>
          account.accountCode.trim().toLowerCase() == normalized &&
          account.id != excludeId,
    );
  }

  /// Adds a new account and notifies listeners.
  void addAccount(Account account) {
    _accounts.add(account);
    notifyListeners();
  }

  /// Updates an existing account matching [updated.id] and notifies listeners.
  void updateAccount(Account updated) {
    final index = _accounts.indexWhere((a) => a.id == updated.id);
    if (index != -1) {
      _accounts[index] = updated;
      notifyListeners();
    }
  }

  /// Deletes an account by [id] and notifies listeners.
  void deleteAccount(String id) {
    _accounts.removeWhere((a) => a.id == id);
    notifyListeners();
  }

  /// Generates a unique ID for new accounts.
  String generateId() {
    return 'acc_${DateTime.now().microsecondsSinceEpoch}';
  }
}

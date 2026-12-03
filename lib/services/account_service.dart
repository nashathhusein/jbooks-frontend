import 'package:flutter/foundation.dart';

import '../models/account_model.dart';
import 'api_service.dart';

/// Manages Chart of Accounts state and CRUD operations via [ApiService].
class AccountService extends ChangeNotifier {
  AccountService._internal();

  static final AccountService instance = AccountService._internal();

  final List<Account> _accounts = [];
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get errorMessage => _errorMessage;

  List<Account> get accounts {
    final sorted = List<Account>.from(_accounts)
      ..sort((a, b) => a.accountCode.compareTo(b.accountCode));
    return List.unmodifiable(sorted);
  }

  /// Fetches all accounts from `GET /chart-of-accounts`.
  Future<void> fetchAccounts({bool forceRefresh = false}) async {
    if (_isLoading) return;
    if (_hasLoaded && !forceRefresh) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await ApiService.get('/chart-of-accounts');
      final list = ApiService.extractList(response)
          .map(Account.fromJson)
          .where((a) => a.id.isNotEmpty)
          .toList();

      _accounts
        ..clear()
        ..addAll(list);
      _hasLoaded = true;
    } catch (error) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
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

  /// Creates an account via `POST /chart-of-accounts` and refreshes from backend.
  Future<Account> addAccount(Account account) async {
    final response =
        await ApiService.post('/chart-of-accounts', account.toJson());
    final map = ApiService.extractMap(response);
    final created = map.isNotEmpty ? Account.fromJson(map) : account;
    await fetchAccounts(forceRefresh: true);
    return created;
  }

  /// Updates an existing account via `PUT /chart-of-accounts/{id}` and refreshes.
  Future<Account> updateAccount(Account updated) async {
    final response = await ApiService.put(
      '/chart-of-accounts/${updated.id}',
      updated.toJson(),
    );
    final map = ApiService.extractMap(response);
    final saved = map.isNotEmpty ? Account.fromJson(map) : updated;
    await fetchAccounts(forceRefresh: true);
    return saved;
  }

  /// Deletes an account via `DELETE /chart-of-accounts/{id}` and refreshes.
  Future<void> deleteAccount(String id) async {
    await ApiService.delete('/chart-of-accounts/$id');
    await fetchAccounts(forceRefresh: true);
  }

  /// Seeds default Chart of Accounts via `POST /chart-of-accounts/seed-defaults`.
  Future<void> seedDefaults() async {
    await ApiService.post('/chart-of-accounts/seed-defaults', {});
    await fetchAccounts(forceRefresh: true);
  }

  /// Requests a suggested account code via `POST /chart-of-accounts/suggest-code`.
  Future<String?> suggestCode(String accountType) async {
    final response = await ApiService.post(
      '/chart-of-accounts/suggest-code',
      {'type': accountType.trim().toLowerCase()},
    );
    final map = ApiService.extractMap(response);
    final code = map['code'] ?? map['account_code'];
    return code?.toString();
  }
}

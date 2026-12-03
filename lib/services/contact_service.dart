import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/contact_model.dart';

/// Manages persistent Customer and Supplier contacts using [SharedPreferences].
class ContactService extends ChangeNotifier {
  ContactService._internal();

  static final ContactService instance = ContactService._internal();

  static const String _customersKey = 'jbooks_customers_v1';
  static const String _suppliersKey = 'jbooks_suppliers_v1';

  final List<Contact> _customers = [];
  final List<Contact> _suppliers = [];

  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get errorMessage => _errorMessage;

  List<Contact> _listForRole(ContactRole role) {
    return switch (role) {
      ContactRole.customer => _customers,
      ContactRole.supplier => _suppliers,
    };
  }

  String _storageKeyForRole(ContactRole role) {
    return switch (role) {
      ContactRole.customer => _customersKey,
      ContactRole.supplier => _suppliersKey,
    };
  }

  /// Loads persisted Customers and Suppliers once, unless [forceRefresh] is true.
  Future<void> ensureLoaded({bool forceRefresh = false}) async {
    if (_isLoading) return;
    if (_hasLoaded && !forceRefresh) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final loadedCustomers = _decodeList(
        prefs.getString(_customersKey),
        ContactRole.customer,
      );
      final loadedSuppliers = _decodeList(
        prefs.getString(_suppliersKey),
        ContactRole.supplier,
      );

      _customers
        ..clear()
        ..addAll(loadedCustomers);
      _suppliers
        ..clear()
        ..addAll(loadedSuppliers);
      _hasLoaded = true;
    } catch (error) {
      _errorMessage = 'Failed to load contacts. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<Contact> _decodeList(String? rawJson, ContactRole expectedRole) {
    if (rawJson == null || rawJson.trim().isEmpty) {
      return const [];
    }
    final decoded = jsonDecode(rawJson);
    if (decoded is! List) {
      return const [];
    }
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(Contact.fromJson)
        .where((c) => c.id.isNotEmpty && c.role == expectedRole)
        .toList();
  }

  Future<void> _persistRole(ContactRole role) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      _listForRole(role).map((c) => c.toJson()).toList(),
    );
    await prefs.setString(_storageKeyForRole(role), encoded);
  }

  /// Returns contacts for [role] filtered by [filter], sorted by name.
  List<Contact> getContacts({
    required ContactRole role,
    required ContactStatusFilter filter,
  }) {
    final source = _listForRole(role);
    final filtered =
        source.where((contact) {
          return switch (filter) {
            ContactStatusFilter.active => contact.isActive,
            ContactStatusFilter.inactive => !contact.isActive,
            ContactStatusFilter.all => true,
          };
        }).toList()..sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );

    return List.unmodifiable(filtered);
  }

  /// Checks for duplicate contacts within the same [role] by email or name+phone.
  bool isDuplicate({
    required ContactRole role,
    required String name,
    required String phone,
    required String email,
    String? excludeId,
  }) {
    final normalizedEmail = email.trim().toLowerCase();
    final normalizedName = name.trim().toLowerCase();
    final normalizedPhone = phone.trim().toLowerCase();

    return _listForRole(role).any((existing) {
      if (existing.id == excludeId) return false;
      if (normalizedEmail.isNotEmpty &&
          existing.email.trim().toLowerCase() == normalizedEmail) {
        return true;
      }
      return existing.name.trim().toLowerCase() == normalizedName &&
          existing.phone.trim().toLowerCase() == normalizedPhone;
    });
  }

  /// Adds a new [contact] and persists it to storage.
  Future<void> addContact(Contact contact) async {
    _listForRole(contact.role).add(contact);
    _errorMessage = null;
    notifyListeners();
    try {
      await _persistRole(contact.role);
    } catch (_) {
      _errorMessage = 'Contact saved in memory, but failed to persist.';
      notifyListeners();
    }
  }

  /// Updates an existing [contact] and persists the change.
  Future<void> updateContact(Contact updated) async {
    final list = _listForRole(updated.role);
    final index = list.indexWhere((c) => c.id == updated.id);
    if (index == -1) return;

    list[index] = updated;
    _errorMessage = null;
    notifyListeners();
    try {
      await _persistRole(updated.role);
    } catch (_) {
      _errorMessage = 'Contact updated in memory, but failed to persist.';
      notifyListeners();
    }
  }

  /// Toggles the active/inactive status of [contact].
  Future<void> toggleStatus(Contact contact) {
    return updateContact(contact.copyWith(isActive: !contact.isActive));
  }

  /// Deletes a contact by [id] within [role] and persists the change.
  Future<void> deleteContact(ContactRole role, String id) async {
    _listForRole(role).removeWhere((c) => c.id == id);
    _errorMessage = null;
    notifyListeners();
    try {
      await _persistRole(role);
    } catch (_) {
      _errorMessage = 'Failed to persist deletion.';
      notifyListeners();
    }
  }

  /// Generates a unique contact ID.
  String generateId(ContactRole role) {
    return '${role.name}_${DateTime.now().microsecondsSinceEpoch}';
  }
}

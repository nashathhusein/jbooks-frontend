import 'package:flutter/foundation.dart';

import '../models/contact_model.dart';
import 'api_service.dart';

/// Manages Customer and Supplier contacts via Laravel REST API endpoints.
class ContactService extends ChangeNotifier {
  ContactService._internal();

  static final ContactService instance = ContactService._internal();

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

  String _endpointForRole(ContactRole role) {
    return switch (role) {
      ContactRole.customer => '/customers',
      ContactRole.supplier => '/suppliers',
    };
  }

  /// Loads Customers (`GET /customers`) and Suppliers (`GET /suppliers`).
  Future<void> ensureLoaded({bool forceRefresh = false}) async {
    if (_isLoading) return;
    if (_hasLoaded && !forceRefresh) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        ApiService.get('/customers'),
        ApiService.get('/suppliers'),
      ]);

      final loadedCustomers = ApiService.extractList(results[0])
          .map((j) => Contact.fromJson(j, fallbackRole: ContactRole.customer))
          .where((c) => c.id.isNotEmpty)
          .toList();

      final loadedSuppliers = ApiService.extractList(results[1])
          .map((j) => Contact.fromJson(j, fallbackRole: ContactRole.supplier))
          .where((c) => c.id.isNotEmpty)
          .toList();

      _customers
        ..clear()
        ..addAll(loadedCustomers);
      _suppliers
        ..clear()
        ..addAll(loadedSuppliers);
      _hasLoaded = true;
    } catch (error) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Returns contacts for [role] filtered by [filter], sorted by name.
  List<Contact> getContacts({
    required ContactRole role,
    required ContactStatusFilter filter,
  }) {
    final source = _listForRole(role);
    final filtered = source.where((contact) {
      return switch (filter) {
        ContactStatusFilter.active => contact.isActive,
        ContactStatusFilter.inactive => !contact.isActive,
        ContactStatusFilter.all => true,
      };
    }).toList()
      ..sort(
        (a, b) =>
            a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase()),
      );

    return List.unmodifiable(filtered);
  }

  /// Creates a contact via `POST /customers` or `POST /suppliers` and refreshes.
  Future<Contact> addContact(Contact contact) async {
    final response = await ApiService.post(
      _endpointForRole(contact.role),
      contact.toJson(),
    );
    final map = ApiService.extractMap(response);
    final created = map.isNotEmpty
        ? Contact.fromJson(map, fallbackRole: contact.role)
        : contact;

    await ensureLoaded(forceRefresh: true);
    return created;
  }

  /// Updates a contact via `PUT /customers/{id}` or `PUT /suppliers/{id}` and refreshes.
  Future<Contact> updateContact(Contact updated) async {
    final response = await ApiService.put(
      '${_endpointForRole(updated.role)}/${updated.id}',
      updated.toJson(),
    );
    final map = ApiService.extractMap(response);
    final saved = map.isNotEmpty
        ? Contact.fromJson(map, fallbackRole: updated.role)
        : updated;

    await ensureLoaded(forceRefresh: true);
    return saved;
  }

  /// Deletes a contact via `DELETE /customers/{id}` or `DELETE /suppliers/{id}` and refreshes.
  Future<void> deleteContact(ContactRole role, String id) async {
    await ApiService.delete('${_endpointForRole(role)}/$id');
    await ensureLoaded(forceRefresh: true);
  }
}

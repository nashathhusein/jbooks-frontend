/// Distinguishes whether a contact record belongs to Customers or Suppliers.
enum ContactRole {
  customer('Customer', 'Customers'),
  supplier('Supplier', 'Suppliers');

  const ContactRole(this.singularLabel, this.pluralLabel);

  final String singularLabel;
  final String pluralLabel;
}

/// Status filter options for Customers and Suppliers lists.
enum ContactStatusFilter {
  active('Active'),
  inactive('Inactive'),
  all('All Status');

  const ContactStatusFilter(this.label);

  final String label;
}

/// Null-safe model representing a Customer or Supplier contact record.
class Contact {
  const Contact({
    required this.id,
    required this.role,
    required this.displayName,
    this.firstName = '',
    this.lastName = '',
    this.openingBalance = 0.0,
    this.companyName = '',
    this.email = '',
    this.phone = '',
    this.nic = '',
    this.passportNo = '',
    this.address = '',
    this.assignedLocation,
    this.isActive = true,
  });

  final String id;
  final ContactRole role;
  final String firstName;
  final String lastName;
  final String displayName;
  final double openingBalance;
  final String companyName;
  final String email;
  final String phone;
  final String nic;
  final String passportNo;
  final String address;
  final String? assignedLocation;
  final bool isActive;

  String get name => displayName;

  Contact copyWith({
    String? id,
    ContactRole? role,
    String? firstName,
    String? lastName,
    String? displayName,
    double? openingBalance,
    String? companyName,
    String? email,
    String? phone,
    String? nic,
    String? passportNo,
    String? address,
    String? assignedLocation,
    bool? isActive,
  }) {
    return Contact(
      id: id ?? this.id,
      role: role ?? this.role,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      displayName: displayName ?? this.displayName,
      openingBalance: openingBalance ?? this.openingBalance,
      companyName: companyName ?? this.companyName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      nic: nic ?? this.nic,
      passportNo: passportNo ?? this.passportNo,
      address: address ?? this.address,
      assignedLocation: assignedLocation ?? this.assignedLocation,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'role': role.name,
      'firstName': firstName,
      'lastName': lastName,
      'displayName': displayName,
      'openingBalance': openingBalance,
      'companyName': companyName,
      'email': email,
      'phone': phone,
      'nic': nic,
      'passportNo': passportNo,
      'address': address,
      'assignedLocation': assignedLocation,
      'isActive': isActive,
    };
  }

  factory Contact.fromJson(Map<String, dynamic> json) {
    final roleName = json['role'] as String?;
    final role = roleName == ContactRole.supplier.name
        ? ContactRole.supplier
        : ContactRole.customer;

    final rawBalance = json['openingBalance'];
    final openingBalance = rawBalance is num ? rawBalance.toDouble() : 0.0;

    return Contact(
      id: (json['id'] as String?) ?? '',
      role: role,
      firstName: (json['firstName'] as String?) ?? '',
      lastName: (json['lastName'] as String?) ?? '',
      displayName: (json['displayName'] as String?) ??
          (json['name'] as String?) ??
          '',
      openingBalance: openingBalance,
      companyName: (json['companyName'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      phone: (json['phone'] as String?) ?? '',
      nic: (json['nic'] as String?) ?? '',
      passportNo: (json['passportNo'] as String?) ?? '',
      address: (json['address'] as String?) ?? '',
      assignedLocation: json['assignedLocation'] as String?,
      isActive: (json['isActive'] as bool?) ?? true,
    );
  }
}

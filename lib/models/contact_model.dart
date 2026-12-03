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
      'name': displayName,
      'first_name': firstName,
      'last_name': lastName,
      'display_name': displayName,
      'opening_balance': openingBalance,
      'company_name': companyName,
      'email': email,
      'phone': phone,
      'nic': nic,
      'passport_no': passportNo,
      'address': address,
      if (assignedLocation != null) 'city': assignedLocation,
      if (assignedLocation != null) 'assigned_location': assignedLocation,
      'is_active': isActive,
      'status': isActive ? 'active' : 'inactive',
    };
  }

  factory Contact.fromJson(
    Map<String, dynamic> json, {
    ContactRole? fallbackRole,
  }) {
    final roleName = json['role']?.toString().toLowerCase();
    final role = roleName == ContactRole.supplier.name
        ? ContactRole.supplier
        : (roleName == ContactRole.customer.name
            ? ContactRole.customer
            : (fallbackRole ?? ContactRole.customer));

    final rawBalance = json['opening_balance'] ?? json['openingBalance'];
    final openingBalance = rawBalance is num
        ? rawBalance.toDouble()
        : (double.tryParse(rawBalance?.toString() ?? '') ?? 0.0);

    final rawActive = json['is_active'] ?? json['isActive'];
    final rawStatus = json['status']?.toString().toLowerCase();
    final isActive = rawActive is bool
        ? rawActive
        : (rawActive is num
            ? rawActive != 0
            : (rawStatus != null ? rawStatus == 'active' : true));

    return Contact(
      id: (json['id'] ?? '').toString(),
      role: role,
      firstName: (json['first_name'] ?? json['firstName'] ?? '').toString(),
      lastName: (json['last_name'] ?? json['lastName'] ?? '').toString(),
      displayName: (json['display_name'] ??
              json['displayName'] ??
              json['name'] ??
              '')
          .toString(),
      openingBalance: openingBalance,
      companyName:
          (json['company_name'] ?? json['companyName'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      nic: (json['nic'] ?? '').toString(),
      passportNo:
          (json['passport_no'] ?? json['passportNo'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      assignedLocation: (json['assigned_location'] ??
              json['assignedLocation'] ??
              json['city'])
          ?.toString(),
      isActive: isActive,
    );
  }
}

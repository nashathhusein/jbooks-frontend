/// Null-safe model representing an account with only the 4 required fields
/// plus an internal identifier.
class Account {
  const Account({
    required this.id,
    required this.accountType,
    required this.detailType,
    required this.accountCode,
    required this.accountName,
  });

  final String id;
  final String accountType;
  final String detailType;
  final String accountCode;
  final String accountName;

  static String _normalizeAccountType(String raw) {
    final lower = raw.trim().toLowerCase();
    for (final option in kAccountTypeOptions) {
      if (option.toLowerCase() == lower) {
        return option;
      }
    }
    return raw.trim();
  }

  factory Account.fromJson(Map<String, dynamic> json) {
    final rawType =
        (json['type'] ?? json['account_type'] ?? json['accountType'] ?? '')
            .toString();

    return Account(
      id: (json['id'] ?? '').toString(),
      accountType: _normalizeAccountType(rawType),
      detailType: (json['sub_type'] ??
              json['detail_type'] ??
              json['detailType'] ??
              json['subType'] ??
              '')
          .toString(),
      accountCode:
          (json['code'] ?? json['account_code'] ?? json['accountCode'] ?? '')
              .toString(),
      accountName:
          (json['name'] ?? json['account_name'] ?? json['accountName'] ?? '')
              .toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': accountType.trim().toLowerCase(),
      'sub_type': detailType.trim(),
      'code': accountCode.trim(),
      'name': accountName.trim(),
    };
  }
}

/// Exact dropdown options for Account Type*.
const List<String> kAccountTypeOptions = [
  'Asset',
  'Liability',
  'Equity',
  'Income',
  'Expense',
];

/// Exact dynamic mapping from Account Type* to Detail Type* options.
const Map<String, List<String>> kDetailTypesByAccountType = {
  'Asset': [
    'Cash and cash equivalents',
    'Bank',
    'Account receivable (A/R)',
    'Current assets',
    'Fixed assets',
    'Non-current assets',
    'Inventory',
  ],
  'Liability': [
    'Credit Card',
    'Account Payable (A/P)',
    'Current liabilities',
    'Non-current liabilities',
  ],
  'Equity': [
    'Owner\'s equity',
  ],
  'Income': [
    'Income',
    'Other income',
  ],
  'Expense': [
    'Expense',
    'Cost of Goods Sold (COGS)',
  ],
};

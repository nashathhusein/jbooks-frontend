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

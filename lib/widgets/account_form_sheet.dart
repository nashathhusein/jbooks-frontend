import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../components/components.dart';
import '../config/app_colors.dart';
import '../models/account_model.dart';
import '../services/account_service.dart';

/// Modal bottom sheet form with a 2x2 grid layout for creating or editing an [Account].
class AccountFormSheet extends StatefulWidget {
  const AccountFormSheet({super.key, this.existingAccount});

  final Account? existingAccount;

  /// Opens the modal bottom sheet and returns the saved [Account] if submitted.
  static Future<Account?> show(
    BuildContext context, {
    Account? existingAccount,
  }) {
    return showModalBottomSheet<Account>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => AccountFormSheet(existingAccount: existingAccount),
    );
  }

  @override
  State<AccountFormSheet> createState() => _AccountFormSheetState();
}

class _AccountFormSheetState extends State<AccountFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _codeController;
  late final TextEditingController _nameController;

  String? _selectedAccountType;
  String? _selectedDetailType;
  bool _isSaving = false;
  String? _errorMessage;

  bool get _isEditing => widget.existingAccount != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingAccount;
    _codeController = TextEditingController(text: existing?.accountCode ?? '');
    _nameController = TextEditingController(text: existing?.accountName ?? '');
    _selectedAccountType = existing?.accountType;
    _selectedDetailType = existing?.detailType;
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    final service = AccountService.instance;
    final account = Account(
      id: widget.existingAccount?.id ?? '',
      accountType: _selectedAccountType!,
      detailType: _selectedDetailType!,
      accountCode: _codeController.text.trim(),
      accountName: _nameController.text.trim(),
    );

    try {
      final saved = _isEditing
          ? await service.updateAccount(account)
          : await service.addAccount(account);

      if (!mounted) return;
      Navigator.of(context).pop(saved);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Updated ${saved.accountCode} • ${saved.accountName}'
                : 'Added ${saved.accountCode} • ${saved.accountName}',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      final message = error.toString().replaceFirst('Exception: ', '');
      setState(() => _errorMessage = message);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final detailOptions = _selectedAccountType == null
        ? const <String>[]
        : (kDetailTypesByAccountType[_selectedAccountType!] ??
              const <String>[]);

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _isEditing ? 'Edit Account' : 'Add Account',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.slate800,
                ),
              ),
              const SizedBox(height: 14),
              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.danger.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: AppColors.danger,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],
              // Row 1: Account Type* (Left) | Detail Type* (Right)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AppDropdownInput<String>(
                      label: 'Account Type*',
                      hintText: 'Select Account Type',
                      value: _selectedAccountType,
                      items: kAccountTypeOptions
                          .map(
                            (type) => DropdownMenuItem(
                              value: type,
                              child: Text(
                                type,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedAccountType = value;
                          _selectedDetailType = null;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Required';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppDropdownInput<String>(
                      dropdownKey: ValueKey(_selectedAccountType),
                      label: 'Detail Type*',
                      hintText: 'Select Detail Type',
                      value: detailOptions.contains(_selectedDetailType)
                          ? _selectedDetailType
                          : null,
                      items: detailOptions
                          .map(
                            (detail) => DropdownMenuItem(
                              value: detail,
                              child: Text(
                                detail,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: _selectedAccountType == null
                          ? null
                          : (value) {
                              setState(() => _selectedDetailType = value);
                            },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Required';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Row 2: Account Code* (Left) | Account Name* (Right)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AppTextInput(
                      controller: _codeController,
                      label: 'Account Code*',
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(5),
                      ],
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        final trimmed = value?.trim() ?? '';
                        if (trimmed.isEmpty) {
                          return 'Required';
                        }
                        if (!RegExp(r'^\d{1,5}$').hasMatch(trimmed)) {
                          return 'Max 5 digits';
                        }
                        if (AccountService.instance.isCodeTaken(
                          trimmed,
                          excludeId: widget.existingAccount?.id,
                        )) {
                          return 'Code in use';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextInput(
                      controller: _nameController,
                      label: 'Account Name*',
                      keyboardType: TextInputType.text,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,
                      validator: (value) {
                        final trimmed = value?.trim() ?? '';
                        if (trimmed.isEmpty) {
                          return 'Required';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: 'Cancel',
                      variant: ButtonVariant.secondary,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: AppButton(
                      label: _isSaving
                          ? 'Saving...'
                          : (_isEditing ? 'Save Changes' : 'Save Account'),
                      variant: ButtonVariant.primary,
                      onPressed: _isSaving ? null : _submit,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../components/components.dart';
import '../config/app_colors.dart';
import '../models/account_model.dart';
import '../services/account_service.dart';
import '../widgets/account_form_sheet.dart';

/// Displays ONLY the 4 account fields (Account Type, Detail Type,
/// Account Code, Account Name) with Edit and Delete options.
class AccountDetailScreen extends StatelessWidget {
  const AccountDetailScreen({
    super.key,
    required this.accountId,
  });

  final String accountId;

  Future<void> _confirmDelete(BuildContext context, Account account) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.white,
        title: const Text('Delete Account'),
        content: Text(
          'Delete ${account.accountCode} • ${account.accountName}?',
        ),
        actions: [
          AppButton(
            label: 'Cancel',
            variant: ButtonVariant.secondary,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          AppButton(
            label: 'Delete',
            variant: ButtonVariant.danger,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await AccountService.instance.deleteAccount(account.id);
      if (!context.mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Deleted ${account.accountCode} • ${account.accountName}',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = AccountService.instance;

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final account = service.getById(accountId);
        if (account == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Account Details')),
            body: const Center(child: Text('Account not found.')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Account Details'),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'Edit Account',
                onPressed: () => AccountFormSheet.show(
                  context,
                  existingAccount: account,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded),
                tooltip: 'Delete Account',
                onPressed: () => _confirmDelete(context, account),
              ),
            ],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _DetailRow(
                          label: 'Account Type',
                          value: account.accountType,
                          accentColor: AppColors.brandPrimary,
                        ),
                        const Divider(height: 24),
                        _DetailRow(
                          label: 'Detail Type',
                          value: account.detailType,
                        ),
                        const Divider(height: 24),
                        _DetailRow(
                          label: 'Account Code',
                          value: account.accountCode,
                        ),
                        const Divider(height: 24),
                        _DetailRow(
                          label: 'Account Name',
                          value: account.accountName,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: 'Delete',
                          variant: ButtonVariant.danger,
                          icon: Icons.delete_outline_rounded,
                          onPressed: () => _confirmDelete(context, account),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppButton(
                          label: 'Edit',
                          variant: ButtonVariant.primary,
                          icon: Icons.edit_outlined,
                          onPressed: () => AccountFormSheet.show(
                            context,
                            existingAccount: account,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.accentColor,
  });

  final String label;
  final String value;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.slate500,
          ),
        ),
        const SizedBox(width: 16),
        Flexible(
          child: Text(
            value,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: accentColor ?? AppColors.slate800,
            ),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}

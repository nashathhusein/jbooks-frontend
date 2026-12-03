import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../components/components.dart';
import '../config/app_colors.dart';
import '../models/contact_model.dart';
import '../services/contact_service.dart';
import '../widgets/app_drawer.dart';

/// Unified Contacts screen with Customers and Suppliers segmented tabs.
class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  int _activeTab = 0; // 0 = Customers, 1 = Suppliers

  @override
  void initState() {
    super.initState();
    ContactService.instance.ensureLoaded();
  }

  ContactRole get _currentRole =>
      _activeTab == 0 ? ContactRole.customer : ContactRole.supplier;

  Future<void> _openContactForm({Contact? existingContact}) {
    final role = existingContact?.role ?? _currentRole;
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: AppColors.white,
      constraints: const BoxConstraints(maxWidth: 560),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) =>
          _ContactFormSheet(role: role, existingContact: existingContact),
    );
  }

  Future<void> _confirmDelete(Contact contact) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.white,
        title: Text('Delete ${contact.role.singularLabel}'),
        content: Text('Delete ${contact.displayName}?'),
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

    if (confirmed != true || !mounted) return;
    await ContactService.instance.deleteContact(contact.role, contact.id);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final service = ContactService.instance;
    final isCustomer = _activeTab == 0;
    final fabLabel = isCustomer ? 'Add Customer' : 'Add Supplier';
    final emptyMessage = isCustomer
        ? 'No customers added yet. Tap + Add Customer to create one.'
        : 'No suppliers added yet. Tap + Add Supplier to create one.';

    return Scaffold(
      appBar: AppBar(title: const Text('Contacts')),
      drawer: const AppDrawer(currentItem: DrawerItem.contacts),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.brandPrimary,
        foregroundColor: AppColors.white,
        onPressed: () => _openContactForm(),
        icon: const Icon(Icons.add_rounded),
        label: Text(fabLabel),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: AppSegmentedTab(
                tabs: const ['Customers', 'Suppliers'],
                selectedIndex: _activeTab,
                onTabChanged: (index) => setState(() => _activeTab = index),
              ),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: service,
                builder: (context, _) {
                  if (service.isLoading && !service.hasLoaded) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.brandPrimary,
                      ),
                    );
                  }

                  final contacts = service.getContacts(
                    role: _currentRole,
                    filter: ContactStatusFilter.all,
                  );

                  if (contacts.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.people_outline_rounded,
                              size: 52,
                              color: AppColors.slate400,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              emptyMessage,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: AppColors.slate500,
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 96),
                    itemCount: contacts.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final contact = contacts[index];
                      final subtitleParts = <String>[
                        if (contact.companyName.isNotEmpty) contact.companyName,
                        if (contact.phone.isNotEmpty) contact.phone,
                      ];

                      return AppCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    contact.displayName,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.slate800,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  if (subtitleParts.isNotEmpty) ...[
                                    const SizedBox(height: 3),
                                    Text(
                                      subtitleParts.join(' • '),
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(color: AppColors.slate500),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.edit_outlined,
                                color: AppColors.brandPrimary,
                              ),
                              tooltip: 'Edit',
                              onPressed: () =>
                                  _openContactForm(existingContact: contact),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: AppColors.danger,
                              ),
                              tooltip: 'Delete',
                              onPressed: () => _confirmDelete(contact),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactFormSheet extends StatefulWidget {
  const _ContactFormSheet({required this.role, this.existingContact});

  final ContactRole role;
  final Contact? existingContact;

  @override
  State<_ContactFormSheet> createState() => _ContactFormSheetState();
}

class _ContactFormSheetState extends State<_ContactFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _displayNameController;
  late final TextEditingController _openingBalanceController;
  late final TextEditingController _companyNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _nicController;
  late final TextEditingController _passportNoController;
  late final TextEditingController _addressController;

  String? _selectedLocation;
  static const List<String> _locations = [];

  bool _isSaving = false;
  String? _errorMessage;

  bool get _isEditing => widget.existingContact != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingContact;
    _firstNameController = TextEditingController(
      text: existing?.firstName ?? '',
    );
    _lastNameController = TextEditingController(text: existing?.lastName ?? '');
    _displayNameController = TextEditingController(
      text: existing?.displayName ?? '',
    );
    _openingBalanceController = TextEditingController(
      text: existing != null && existing.openingBalance != 0
          ? existing.openingBalance.toStringAsFixed(2)
          : '',
    );
    _companyNameController = TextEditingController(
      text: existing?.companyName ?? '',
    );
    _emailController = TextEditingController(text: existing?.email ?? '');
    _phoneController = TextEditingController(text: existing?.phone ?? '');
    _nicController = TextEditingController(text: existing?.nic ?? '');
    _passportNoController = TextEditingController(
      text: existing?.passportNo ?? '',
    );
    _addressController = TextEditingController(text: existing?.address ?? '');
    _selectedLocation = existing?.assignedLocation;
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _displayNameController.dispose();
    _openingBalanceController.dispose();
    _companyNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _nicController.dispose();
    _passportNoController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    final service = ContactService.instance;
    final balanceText = _openingBalanceController.text.trim();
    final openingBalance = balanceText.isEmpty
        ? 0.0
        : (double.tryParse(balanceText) ?? 0.0);

    final contact = Contact(
      id: widget.existingContact?.id ?? '',
      role: widget.role,
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      displayName: _displayNameController.text.trim(),
      openingBalance: openingBalance,
      companyName: _companyNameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      nic: _nicController.text.trim(),
      passportNo: _passportNoController.text.trim(),
      address: _addressController.text.trim(),
      assignedLocation: _locations.contains(_selectedLocation)
          ? _selectedLocation
          : null,
      isActive: widget.existingContact?.isActive ?? true,
    );

    try {
      if (_isEditing) {
        await service.updateContact(contact);
      } else {
        await service.addContact(contact);
      }

      if (!mounted) return;
      Navigator.of(context).pop();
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
    final isCustomer = widget.role == ContactRole.customer;
    final modalTitle = _isEditing
        ? (isCustomer ? 'EDIT CUSTOMER' : 'EDIT SUPPLIER')
        : (isCustomer ? 'NEW CUSTOMER' : 'NEW SUPPLIER');
    final saveLabel = isCustomer ? 'SAVE CUSTOMER' : 'SAVE SUPPLIER';

    return StatefulBuilder(
      builder: (context, setModalState) {
        final bottomInset = MediaQuery.of(context).viewInsets.bottom;
        final safeLocation = _locations.contains(_selectedLocation)
            ? _selectedLocation
            : null;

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
                    modalTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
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

                  // 1. PRIMARY INFO
                  const _SectionHeader('PRIMARY INFO'),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: AppTextInput(
                          controller: _firstNameController,
                          label: 'First Name',
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppTextInput(
                          controller: _lastNameController,
                          label: 'Last Name',
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AppTextInput(
                    controller: _displayNameController,
                    label: 'Display Name (REQUIRED)*',
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Display Name is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),

                  // 2. OPENING BALANCE
                  const _SectionHeader('OPENING BALANCE'),
                  const SizedBox(height: 10),
                  AppTextInput(
                    controller: _openingBalanceController,
                    label: 'Opening Balance',
                    hintText: 'Rs.',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^\d*\.?\d{0,2}'),
                      ),
                    ],
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 20),

                  // 3. BUSINESS DETAILS
                  const _SectionHeader('BUSINESS DETAILS'),
                  const SizedBox(height: 10),
                  AppTextInput(
                    controller: _companyNameController,
                    label: 'Company Name',
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: AppTextInput(
                          controller: _emailController,
                          label: 'Email Address',
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppTextInput(
                          controller: _phoneController,
                          label: 'Phone Number',
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // 4. LEGAL / IDENTIFICATION
                  const _SectionHeader('LEGAL / IDENTIFICATION'),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: AppTextInput(
                          controller: _nicController,
                          label: 'NIC',
                          textInputAction: TextInputAction.next,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppTextInput(
                          controller: _passportNoController,
                          label: 'Passport No.',
                          textInputAction: TextInputAction.next,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // 5. ADDRESS
                  const _SectionHeader('ADDRESS'),
                  const SizedBox(height: 10),
                  AppTextInput(
                    controller: _addressController,
                    label: 'Address',
                    maxLines: 3,
                    keyboardType: TextInputType.multiline,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.done,
                  ),
                  const SizedBox(height: 20),

                  // 6. LOCATION
                  const _SectionHeader('LOCATION'),
                  const SizedBox(height: 10),
                  AppDropdownInput<String>(
                    label: 'ASSIGNED LOCATION',
                    hintText: 'Select Location',
                    value: safeLocation,
                    items: _locations
                        .map(
                          (location) => DropdownMenuItem(
                            value: location,
                            child: Text(
                              location,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: _locations.isEmpty
                        ? null
                        : (value) {
                            setModalState(() => _selectedLocation = value);
                          },
                  ),
                  const SizedBox(height: 24),

                  // Bottom Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: 'CANCEL',
                          variant: ButtonVariant.secondary,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppButton(
                          label: _isSaving ? 'Saving...' : saveLabel,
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
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.slate400,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.8,
      ),
    );
  }
}

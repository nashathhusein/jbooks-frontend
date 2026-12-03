import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../components/components.dart';
import '../config/app_colors.dart';
import '../services/account_service.dart';
import '../widgets/app_drawer.dart';

class _ProductItem {
  const _ProductItem({
    required this.name,
    this.sku = '',
    this.category,
    this.imagePath,
    this.salesPrice,
    this.incomeAccount,
    this.purchaseCost,
    this.expenseAccount,
  });

  final String name;
  final String sku;
  final String? category;
  final String? imagePath;
  final double? salesPrice;
  final String? incomeAccount;
  final double? purchaseCost;
  final String? expenseAccount;
}

/// Shared cross-platform product image preview with placeholder fallback.
class _ProductImagePreview extends StatelessWidget {
  const _ProductImagePreview({
    required this.imagePath,
    required this.width,
    required this.height,
    required this.borderRadius,
    this.placeholderIconSize = 24,
  });

  final String? imagePath;
  final double width;
  final double height;
  final double borderRadius;
  final double placeholderIconSize;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.brandPrimaryLight,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Icon(
        Icons.inventory_2_outlined,
        color: AppColors.brandPrimary,
        size: placeholderIconSize,
      ),
    );

    if (imagePath == null || imagePath!.isEmpty) {
      return fallback;
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        width: width,
        height: height,
        child: kIsWeb
            ? Image.network(
                imagePath!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
              )
            : Image.file(
                File(imagePath!),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
              ),
      ),
    );
  }
}

/// Products & Services screen using a 2-step segmented switcher (Categories / Products).
class NewCategoryScreen extends StatefulWidget {
  const NewCategoryScreen({super.key});

  @override
  State<NewCategoryScreen> createState() => _NewCategoryScreenState();
}

class _NewCategoryScreenState extends State<NewCategoryScreen> {
  int _activeStep = 0; // 0 = Categories, 1 = Products
  final List<String> _categories = [];
  final List<_ProductItem> _products = [];
  final Random _random = Random();

  void _addCategory(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    setState(() {
      if (!_categories.contains(trimmed)) {
        _categories.add(trimmed);
      }
    });
  }

  void _updateCategory(int index, String updatedName) {
    final trimmed = updatedName.trim();
    if (trimmed.isEmpty) return;
    setState(() {
      final oldName = _categories[index];
      _categories[index] = trimmed;
      for (var i = 0; i < _products.length; i++) {
        if (_products[i].category == oldName) {
          final p = _products[i];
          _products[i] = _ProductItem(
            name: p.name,
            sku: p.sku,
            category: trimmed,
            imagePath: p.imagePath,
            salesPrice: p.salesPrice,
            incomeAccount: p.incomeAccount,
            purchaseCost: p.purchaseCost,
            expenseAccount: p.expenseAccount,
          );
        }
      }
    });
  }

  void _deleteCategory(int index) {
    setState(() {
      _categories.removeAt(index);
    });
  }

  void _addProduct(_ProductItem item) {
    setState(() {
      _products.add(item);
    });
  }

  void _updateProduct(int index, _ProductItem item) {
    setState(() {
      _products[index] = item;
    });
  }

  void _deleteProduct(int index) {
    setState(() {
      _products.removeAt(index);
    });
  }

  String _generateUniqueSku() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    String candidate;
    do {
      candidate = List.generate(
        6,
        (_) => chars[_random.nextInt(chars.length)],
      ).join();
    } while (_products.any((p) => p.sku == candidate));
    return candidate;
  }

  Future<void> _openCategorySheet({int? editIndex}) {
    final initialName = editIndex != null ? _categories[editIndex] : null;
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _CategoryFormSheet(
        initialName: initialName,
        onSave: (name) {
          if (editIndex != null) {
            _updateCategory(editIndex, name);
          } else {
            _addCategory(name);
          }
        },
      ),
    );
  }

  Future<void> _openProductSheet({int? editIndex}) {
    final existingProduct = editIndex != null ? _products[editIndex] : null;
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _ProductFormSheet(
        existingProduct: existingProduct,
        categories: _categories,
        onGenerateSku: _generateUniqueSku,
        onCreateCategory: _addCategory,
        onSaveProduct: (item) {
          if (editIndex != null) {
            _updateProduct(editIndex, item);
          } else {
            _addProduct(item);
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCategoriesTab = _activeStep == 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Products & Services')),
      drawer: const AppDrawer(currentItem: DrawerItem.productAndServices),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.brandPrimary,
        foregroundColor: AppColors.white,
        onPressed: isCategoriesTab
            ? () => _openCategorySheet()
            : () => _openProductSheet(),
        icon: const Icon(Icons.add_rounded),
        label: Text(isCategoriesTab ? 'Add Category' : 'Add Product'),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: AppSegmentedTab(
                tabs: const ['Categories', 'Products'],
                selectedIndex: _activeStep,
                onTabChanged: (index) => setState(() => _activeStep = index),
              ),
            ),
            Expanded(
              child: isCategoriesTab
                  ? _CategoriesListView(
                      categories: _categories,
                      onEdit: (index) => _openCategorySheet(editIndex: index),
                      onDelete: _deleteCategory,
                    )
                  : _ProductsListView(
                      products: _products,
                      onEdit: (index) => _openProductSheet(editIndex: index),
                      onDelete: _deleteProduct,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoriesListView extends StatelessWidget {
  const _CategoriesListView({
    required this.categories,
    required this.onEdit,
    required this.onDelete,
  });

  final List<String> categories;
  final ValueChanged<int> onEdit;
  final ValueChanged<int> onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (categories.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.category_outlined,
                size: 52,
                color: AppColors.slate400,
              ),
              const SizedBox(height: 12),
              Text(
                'No categories added yet. Tap + Add Category to create one.',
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
      itemCount: categories.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final category = categories[index];
        return AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  category,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.slate800,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.edit_outlined,
                  color: AppColors.brandPrimary,
                ),
                tooltip: 'Edit Category',
                onPressed: () => onEdit(index),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: AppColors.danger),
                tooltip: 'Delete Category',
                onPressed: () => onDelete(index),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProductsListView extends StatelessWidget {
  const _ProductsListView({
    required this.products,
    required this.onEdit,
    required this.onDelete,
  });

  final List<_ProductItem> products;
  final ValueChanged<int> onEdit;
  final ValueChanged<int> onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (products.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.inventory_2_outlined,
                size: 52,
                color: AppColors.slate400,
              ),
              const SizedBox(height: 12),
              Text(
                'No products added yet. Tap + Add Product to create one.',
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
      itemCount: products.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final product = products[index];
        final hasMetadata =
            product.sku.isNotEmpty ||
            product.category != null ||
            product.salesPrice != null;

        return AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              _ProductImagePreview(
                imagePath: product.imagePath,
                width: 50,
                height: 50,
                borderRadius: 8,
                placeholderIconSize: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.slate800,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (hasMetadata) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (product.sku.isNotEmpty)
                            Text(
                              'SKU: ${product.sku}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.slate500,
                              ),
                            ),
                          if (product.salesPrice != null)
                            Text(
                              'Rs. ${product.salesPrice!.toStringAsFixed(2)}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.slate700,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          if (product.category != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.brandPrimaryLight,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                product.category!,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: AppColors.brandPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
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
                tooltip: 'Edit Product',
                onPressed: () => onEdit(index),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: AppColors.danger),
                tooltip: 'Delete Product',
                onPressed: () => onDelete(index),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CategoryFormSheet extends StatefulWidget {
  const _CategoryFormSheet({this.initialName, required this.onSave});

  final String? initialName;
  final ValueChanged<String> onSave;

  @override
  State<_CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends State<_CategoryFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  bool get _isEditing => widget.initialName != null;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    widget.onSave(_controller.text.trim());
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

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
                _isEditing ? 'EDIT CATEGORY' : 'NEW CATEGORY',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.slate800,
                ),
              ),
              const SizedBox(height: 16),
              AppTextInput(
                controller: _controller,
                label: 'Category Name*',
                hintText: 'Enter category name',
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Category Name is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              AppButton(
                label: 'Save Category',
                variant: ButtonVariant.primary,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductFormSheet extends StatefulWidget {
  const _ProductFormSheet({
    this.existingProduct,
    required this.categories,
    required this.onGenerateSku,
    required this.onCreateCategory,
    required this.onSaveProduct,
  });

  final _ProductItem? existingProduct;
  final List<String> categories;
  final String Function() onGenerateSku;
  final ValueChanged<String> onCreateCategory;
  final ValueChanged<_ProductItem> onSaveProduct;

  @override
  State<_ProductFormSheet> createState() => _ProductFormSheetState();
}

class _ProductFormSheetState extends State<_ProductFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _skuController;
  late final TextEditingController _salesPriceController;
  late final TextEditingController _purchaseCostController;

  late List<String> _localCategories;
  String? _imagePath;
  String? _selectedCategory;
  String? _selectedIncomeAccount;
  String? _selectedExpenseAccount;

  final ImagePicker _imagePicker = ImagePicker();

  bool get _isEditing => widget.existingProduct != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingProduct;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _skuController = TextEditingController(text: existing?.sku ?? '');
    _salesPriceController = TextEditingController(
      text: existing?.salesPrice != null
          ? existing!.salesPrice!.toStringAsFixed(2)
          : '',
    );
    _purchaseCostController = TextEditingController(
      text: existing?.purchaseCost != null
          ? existing!.purchaseCost!.toStringAsFixed(2)
          : '',
    );

    _localCategories = List<String>.from(widget.categories);
    _imagePath = existing?.imagePath;
    _selectedCategory = existing?.category;
    _selectedIncomeAccount = existing?.incomeAccount;
    _selectedExpenseAccount = existing?.expenseAccount;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _skuController.dispose();
    _salesPriceController.dispose();
    _purchaseCostController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1200,
        imageQuality: 85,
      );
      if (picked != null && mounted) {
        setState(() => _imagePath = picked.path);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to access selected image source.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _showImageSourceOptions() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppColors.white,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: AppColors.brandPrimary,
                ),
                title: const Text('Gallery'),
                onTap: () =>
                    Navigator.of(sheetContext).pop(ImageSource.gallery),
              ),
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_outlined,
                  color: AppColors.brandPrimary,
                ),
                title: const Text('Camera'),
                onTap: () => Navigator.of(sheetContext).pop(ImageSource.camera),
              ),
            ],
          ),
        ),
      ),
    );

    if (source != null) {
      await _pickImage(source);
    }
  }

  Future<void> _openQuickCategoryDialog() async {
    final dialogFormKey = GlobalKey<FormState>();
    final controller = TextEditingController();

    final createdName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.white,
        title: const Text('NEW CATEGORY'),
        content: Form(
          key: dialogFormKey,
          child: AppTextInput(
            controller: controller,
            label: 'Category Name*',
            hintText: 'Enter category name',
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Category Name is required';
              }
              return null;
            },
          ),
        ),
        actions: [
          AppButton(
            label: 'Cancel',
            variant: ButtonVariant.secondary,
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
          AppButton(
            label: 'Save Category',
            variant: ButtonVariant.primary,
            onPressed: () {
              if (!dialogFormKey.currentState!.validate()) return;
              Navigator.of(dialogContext).pop(controller.text.trim());
            },
          ),
        ],
      ),
    );

    controller.dispose();

    if (createdName == null || createdName.isEmpty || !mounted) return;

    widget.onCreateCategory(createdName);
    setState(() {
      if (!_localCategories.contains(createdName)) {
        _localCategories.add(createdName);
      }
      _selectedCategory = createdName;
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final salesText = _salesPriceController.text.trim();
    final costText = _purchaseCostController.text.trim();

    widget.onSaveProduct(
      _ProductItem(
        name: _nameController.text.trim(),
        sku: _skuController.text.trim(),
        category: _localCategories.contains(_selectedCategory)
            ? _selectedCategory
            : null,
        imagePath: _imagePath,
        salesPrice: salesText.isEmpty ? null : double.tryParse(salesText),
        incomeAccount: _selectedIncomeAccount,
        purchaseCost: costText.isEmpty ? null : double.tryParse(costText),
        expenseAccount: _selectedExpenseAccount,
      ),
    );
    Navigator.of(context).pop();
  }

  static OutlineInputBorder _dropdownBorder(Color color, {double width = 1.0}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(10.0),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  String? _validateOptionalNumber(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (double.tryParse(trimmed) == null) {
      return 'Invalid amount';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return ListenableBuilder(
      listenable: AccountService.instance,
      builder: (context, _) {
        final allAccounts = AccountService.instance.accounts;
        final incomeAccounts = allAccounts
            .where((a) => a.accountType == 'Income')
            .toList();
        final expenseAccounts = allAccounts
            .where((a) => a.accountType == 'Expense')
            .toList();

        // Zero Dropdown Crash Guard for Category, Income Account, and Expense Account
        final safeCategory = _localCategories.contains(_selectedCategory)
            ? _selectedCategory
            : null;
        final safeIncomeAccount =
            incomeAccounts.any((a) => a.accountName == _selectedIncomeAccount)
            ? _selectedIncomeAccount
            : null;
        final safeExpenseAccount =
            expenseAccounts.any((a) => a.accountName == _selectedExpenseAccount)
            ? _selectedExpenseAccount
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
                    _isEditing ? 'EDIT PRODUCT' : 'NEW PRODUCT',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.slate800,
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Product Image Picker Box
                  _ProductPicturePicker(
                    imagePath: _imagePath,
                    onPick: _showImageSourceOptions,
                    onRemove: () => setState(() => _imagePath = null),
                  ),
                  const SizedBox(height: 16),
                  // Row 1: Full-width Name *
                  AppTextInput(
                    controller: _nameController,
                    label: 'Name *',
                    hintText: 'e.g. Professional Consulting',
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Name is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  // Row 2: Left = SKU (with Generate), Right = Category (with + New)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Flexible(child: InputFieldLabel('SKU')),
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _skuController.text = widget
                                          .onGenerateSku();
                                    });
                                  },
                                  child: const Text(
                                    'Generate',
                                    style: TextStyle(
                                      color: AppColors.brandPrimary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            AppTextInput(
                              controller: _skuController,
                              hintText: 'Optional',
                              textInputAction: TextInputAction.done,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Flexible(
                                  child: InputFieldLabel('Category'),
                                ),
                                GestureDetector(
                                  onTap: _openQuickCategoryDialog,
                                  child: const Text(
                                    '+ New',
                                    style: TextStyle(
                                      color: AppColors.brandPrimary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              key: ValueKey(
                                '${_localCategories.length}_$safeCategory',
                              ),
                              initialValue: safeCategory,
                              isExpanded: true,
                              hint: const Text(
                                'Select category',
                                style: TextStyle(
                                  color: AppColors.slate400,
                                  fontSize: 14,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              style: const TextStyle(
                                color: AppColors.slate800,
                                fontSize: 14,
                              ),
                              items: _localCategories
                                  .map(
                                    (category) => DropdownMenuItem(
                                      value: category,
                                      child: Text(
                                        category,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: _localCategories.isEmpty
                                  ? null
                                  : (value) {
                                      setState(() => _selectedCategory = value);
                                    },
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: AppColors.white,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 14,
                                ),
                                border: _dropdownBorder(AppColors.slate200),
                                enabledBorder: _dropdownBorder(
                                  AppColors.slate200,
                                ),
                                focusedBorder: _dropdownBorder(
                                  AppColors.brandPrimary,
                                  width: 1.6,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // 1. SALES INFORMATION
                  const Text(
                    'SALES INFORMATION',
                    style: TextStyle(
                      color: AppColors.slate400,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: AppTextInput(
                          controller: _salesPriceController,
                          label: 'Sales Price / Rate',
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
                          validator: _validateOptionalNumber,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppDropdownInput<String>(
                          dropdownKey: ValueKey(
                            'income_${incomeAccounts.length}_$safeIncomeAccount',
                          ),
                          label: 'Income Account',
                          hintText: 'Select income account',
                          value: safeIncomeAccount,
                          items: incomeAccounts
                              .map(
                                (account) => DropdownMenuItem(
                                  value: account.accountName,
                                  child: Text(
                                    '${account.accountCode} • ${account.accountName}',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: incomeAccounts.isEmpty
                              ? null
                              : (value) {
                                  setState(
                                    () => _selectedIncomeAccount = value,
                                  );
                                },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // 2. PURCHASING INFORMATION
                  const Text(
                    'PURCHASING INFORMATION',
                    style: TextStyle(
                      color: AppColors.slate400,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: AppTextInput(
                          controller: _purchaseCostController,
                          label: 'Purchase Cost',
                          hintText: 'Rs.',
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'^\d*\.?\d{0,2}'),
                            ),
                          ],
                          textInputAction: TextInputAction.done,
                          validator: _validateOptionalNumber,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppDropdownInput<String>(
                          dropdownKey: ValueKey(
                            'expense_${expenseAccounts.length}_$safeExpenseAccount',
                          ),
                          label: 'Expense Account',
                          hintText: 'Select expense account',
                          value: safeExpenseAccount,
                          items: expenseAccounts
                              .map(
                                (account) => DropdownMenuItem(
                                  value: account.accountName,
                                  child: Text(
                                    '${account.accountCode} • ${account.accountName}',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: expenseAccounts.isEmpty
                              ? null
                              : (value) {
                                  setState(
                                    () => _selectedExpenseAccount = value,
                                  );
                                },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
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
                          label: 'SAVE ITEM',
                          variant: ButtonVariant.primary,
                          onPressed: _submit,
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

class _ProductPicturePicker extends StatelessWidget {
  const _ProductPicturePicker({
    required this.imagePath,
    required this.onPick,
    required this.onRemove,
  });

  final String? imagePath;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final hasImage = imagePath != null && imagePath!.isNotEmpty;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onPick,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.slate50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.slate200),
        ),
        child: hasImage
            ? Row(
                children: [
                  _ProductImagePreview(
                    imagePath: imagePath,
                    width: 64,
                    height: 64,
                    borderRadius: 10,
                    placeholderIconSize: 28,
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Product Picture',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slate700,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.edit_outlined,
                      color: AppColors.brandPrimary,
                      size: 20,
                    ),
                    tooltip: 'Change Picture',
                    onPressed: onPick,
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: AppColors.danger,
                      size: 20,
                    ),
                    tooltip: 'Remove Picture',
                    onPressed: onRemove,
                  ),
                ],
              )
            : const Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.brandPrimaryLight,
                    child: Icon(
                      Icons.add_a_photo_outlined,
                      color: AppColors.brandPrimary,
                      size: 20,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Add Product Picture',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.slate800,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Tap to choose from Gallery or Camera',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.slate400,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

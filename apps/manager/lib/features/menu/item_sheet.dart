import 'package:core/core.dart';
import 'package:design/design.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:manager/features/menu/domain/item_validation.dart';

sealed class ItemSheetResult {}

final class SaveItem implements ItemSheetResult {
  const SaveItem({
    required this.name,
    required this.price,
    required this.category,
    this.id,
  });

  final String? id;
  final String name;
  final int price;
  final MenuCategory category;
}

final class DeleteItem implements ItemSheetResult {
  const DeleteItem();
}

class ItemSheet extends StatefulWidget {
  const ItemSheet({required this.menu, super.key, this.item});

  final List<MenuItem> menu;
  final MenuItem? item;

  @override
  State<ItemSheet> createState() => _ItemSheetState();
}

class _ItemSheetState extends State<ItemSheet> {
  static const int _nameLimit = 60;

  late final TextEditingController _name;
  late final TextEditingController _price;
  late MenuCategory _category;
  final FocusNode _nameFocus = FocusNode();
  final FocusNode _priceFocus = FocusNode();

  bool _hasTried = false;
  bool _isConfirming = false;
  bool _isLeaving = false;
  ItemError? _nameFault;
  ItemError? _priceFault;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _name = TextEditingController(text: item?.name ?? '');
    _price = TextEditingController(
      text: item == null ? '' : formatAmount(item.price),
    );
    _category = item?.category ?? MenuCategory.values.first;
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _nameFocus.dispose();
    _priceFocus.dispose();
    super.dispose();
  }

  void _validate() {
    setState(() {
      _nameFault = nameError(
        _name.text,
        menu: widget.menu,
        editingId: widget.item?.id,
      );
      _priceFault = priceError(_price.text);
    });
  }

  void _handleChanged(String _) {
    if (_hasTried) _validate();
  }

  void _submit() {
    setState(() => _hasTried = true);
    _validate();

    if (_nameFault != null) {
      _nameFocus.requestFocus();
      return;
    }
    final minorUnits = parseMoney(_price.text);
    if (minorUnits == null) {
      _priceFocus.requestFocus();
      return;
    }

    _close(
      SaveItem(
        id: widget.item?.id,
        name: _name.text.trim(),
        price: minorUnits,
        category: _category,
      ),
    );
  }

  void _close(ItemSheetResult? result) {
    if (_isLeaving) return;
    _isLeaving = true;
    Navigator.of(context).pop(result);
  }

  String? _copyFor(ItemError? error) => switch (error) {
    null => null,
    ItemError.nameMissing => t.manager.nameMissing,
    ItemError.nameTaken => t.manager.nameTaken,
    ItemError.priceInvalid => t.manager.priceInvalid,
  };

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    return PopScope(
      canPop: !_isConfirming,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _isConfirming = false);
      },
      child: _isConfirming && item != null ? _confirmation(item) : _form(item),
    );
  }

  Widget _form(MenuItem? item) {
    return Sheet(
      isPadded: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetHead(
            cancelLabel: t.common.cancel,
            onCancel: () => _close(null),
            action: Button(
              label: item == null ? t.manager.addItem : t.manager.saveChanges,
              size: ButtonSize.small,
              onPressed: _submit,
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.screenPhone.r,
                AppSpacing.s24.r,
                AppSpacing.screenPhone.r,
                AppSpacing.s40.r,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Field(
                    label: t.manager.fieldName,
                    controller: _name,
                    focusNode: _nameFocus,
                    hintText: t.manager.namePlaceholder,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(_nameLimit),
                    ],
                    errorText: _copyFor(_nameFault),
                    onChanged: _handleChanged,
                  ),
                  SizedBox(height: AppSpacing.s20.r),
                  Field(
                    label: t.manager.fieldPrice,
                    controller: _price,
                    focusNode: _priceFocus,
                    hintText: t.manager.pricePlaceholder,
                    prefix: currencySymbol,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    errorText: _copyFor(_priceFault),
                    onChanged: _handleChanged,
                  ),
                  SizedBox(height: AppSpacing.s20.r),
                  _Categories(
                    selected: _category,
                    onSelected: (category) =>
                        setState(() => _category = category),
                  ),
                  if (item != null) ...[
                    SizedBox(height: AppSpacing.s24.r),
                    const Rule(),
                    SizedBox(height: AppSpacing.s20.r),
                    Button(
                      label: t.manager.deleteItem,
                      kind: ButtonKind.blocked,
                      icon: LucideIcons.trash_2,
                      isFullWidth: true,
                      onPressed: () => setState(() => _isConfirming = true),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _confirmation(MenuItem item) {
    return Sheet(
      hasHandle: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Heading(
            t.manager.deleteConfirm(name: item.name),
            size: HeadingSize.sub,
          ),
          SizedBox(height: AppSpacing.s8.r),
          Text(
            t.manager.deleteWarning,
            style: AppTextStyles.body.r.copyWith(
              color: AppColors.inkSoft,
              height: 1.5,
            ),
          ),
          SizedBox(height: AppSpacing.s24.r),
          Button(
            label: t.common.delete,
            kind: ButtonKind.blocked,
            isFullWidth: true,
            onPressed: () => _close(const DeleteItem()),
          ),
          SizedBox(height: AppSpacing.s8.r),
          Button(
            label: t.common.cancel,
            kind: ButtonKind.ghost,
            isFullWidth: true,
            onPressed: () => setState(() => _isConfirming = false),
          ),
        ],
      ),
    );
  }
}

class _Categories extends StatelessWidget {
  const _Categories({required this.selected, required this.onSelected});

  final MenuCategory selected;
  final ValueChanged<MenuCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Label(t.manager.fieldCategory),
        SizedBox(height: AppSpacing.s8.r),
        Wrap(
          spacing: AppSpacing.s8.r,
          runSpacing: AppSpacing.s8.r,
          children: [
            for (final category in MenuCategory.values)
              AppChip(
                label: category.label,
                isSelected: category == selected,
                onPressed: () => onSelected(category),
              ),
          ],
        ),
      ],
    );
  }
}

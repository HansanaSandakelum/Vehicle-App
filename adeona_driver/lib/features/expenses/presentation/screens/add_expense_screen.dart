import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/snackbars.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../trips/data/models/trip.dart';
import '../../../trips/data/models/trip_action.dart';
import '../../../trips/presentation/providers/trips_provider.dart';
import '../../../trips/presentation/widgets/trip_info_strip.dart';
import '../../data/models/expense_entry.dart';
import '../../data/repository/expense_repository.dart';
import '../widgets/expense_form_fields.dart';
import '../widgets/receipt_photos_field.dart';

/// Add an expense (toll, parking, repair...) with up to 5 receipt photos.
class AddExpenseScreen extends ConsumerStatefulWidget {
  const AddExpenseScreen({super.key, required this.tripId});

  final String tripId;

  @override
  ConsumerState<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends ConsumerState<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _description = TextEditingController();

  ExpenseCategoryOption? _category; // null until chosen (required)
  List<XFile> _receipts = const [];
  bool _saving = false;
  double? _progress;
  bool _hasChanges = false;
  bool _showLiveErrors = false;

  @override
  void dispose() {
    _amount.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit(Trip trip) async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      setState(() => _showLiveErrors = true);
      AppSnackbar.error('Please fix the highlighted fields.');
      return;
    }
    final category = _category!; // validated above
    if (_receipts.isEmpty && category.kind.expectsReceipt) {
      final goOn = await showConfirmDialog(
        context,
        title: 'No receipt photo',
        message:
            'Save this ${category.name.toLowerCase()} expense without a receipt?',
        confirmLabel: 'Save anyway',
        cancelLabel: 'Add receipt',
      );
      if (!goOn || !mounted) return;
    }

    setState(() {
      _saving = true;
      _progress = null;
    });
    final entry = ExpenseEntry(
      tripId: trip.id,
      category: category.kind,
      categoryId: category.id,
      categoryName: category.name,
      amount: double.parse(_amount.text),
      description: _description.text.trim().isEmpty
          ? null
          : _description.text.trim(),
      receiptPaths: _receipts.map((f) => f.path).toList(),
    );
    try {
      await ref
          .read(expenseRepositoryProvider)
          .saveExpense(
            entry,
            onProgress: (p) {
              if (mounted) setState(() => _progress = p);
            },
          );
      // Reload the expense list (Trip details / Fuel & expenses screens).
      ref.invalidate(tripExpensesProvider(entry.tripId));
      if (!mounted) return;
      AppSnackbar.success(
        '${category.name} expense saved for ${trip.tripNumber}',
      );
      Navigator.of(context).pop();
    } on ApiException catch (e) {
      AppSnackbar.error(e.message);
    } catch (_) {
      AppSnackbar.error('Could not save the expense. Please try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _confirmDiscard() async {
    final discard = await showConfirmDialog(
      context,
      title: 'Discard this expense?',
      message: 'The details and photos you added will be lost.',
      confirmLabel: 'Discard',
      cancelLabel: 'Keep editing',
      destructive: true,
    );
    if (discard && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final trip = ref.watch(tripByIdProvider(widget.tripId));
    final Widget body;
    if (trip == null) {
      body = const Center(
        child: EmptyState(
          icon: Icons.search_off_rounded,
          title: 'Trip not found',
          message: 'Go back and open the trip again.',
        ),
      );
    } else if (!TripAction.allowedFor(trip.status)
        .contains(TripAction.expense)) {
      body = const Center(
        child: EmptyState(
          icon: Icons.block_rounded,
          title: 'Expenses not available',
          message: 'Expenses can only be added while a trip is In Progress.',
        ),
      );
    } else {
      // The category list comes from the server: wait for it first.
      body = ref
          .watch(expenseCategoriesProvider)
          .when(
            loading: () =>
                const LoadingView(message: 'Loading expense categories...'),
            error: (e, _) => ErrorView(
              error: e,
              onRetry: () => ref.invalidate(expenseCategoriesProvider),
            ),
            data: (categories) => _buildForm(trip, categories),
          );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Add Expense')),
      body: body,
    );
  }

  Widget _buildForm(Trip trip, List<ExpenseCategoryOption> categories) {
    final percent = ((_progress ?? 0) * 100).round();
    return PopScope(
      canPop: !_hasChanges && !_saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_saving) _confirmDiscard();
      },
      child: Form(
        key: _formKey,
        onChanged: () {
          if (!_hasChanges) setState(() => _hasChanges = true);
        },
        autovalidateMode: _showLiveErrors
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppDimens.pagePadding,
            8,
            AppDimens.pagePadding,
            40,
          ),
          children: [
            TripInfoStrip(
              items: [
                TripInfoItem(
                  Icons.confirmation_number_outlined,
                  'Trip',
                  trip.tripNumber,
                ),
                TripInfoItem(
                  Icons.directions_car_outlined,
                  'Vehicle',
                  trip.vehicle.number,
                ),
                TripInfoItem(
                  Icons.person_outline_rounded,
                  'Client',
                  trip.clientName,
                ),
              ],
            ),
            const SizedBox(height: 24),
            ExpenseFormFields(
              categories: categories,
              category: _category,
              onCategoryChanged: (c) => setState(() => _category = c),
              amount: _amount,
              description: _description,
              enabled: !_saving,
            ),
            const SizedBox(height: 24),
            ReceiptPhotosField(
              photos: _receipts,
              max: AppConfig.maxReceiptPhotos,
              enabled: !_saving,
              onChanged: (list) => setState(() {
                _receipts = list;
                _hasChanges = true;
              }),
            ),
            const SizedBox(height: 28),
            PrimaryButton(
              label: 'Save Expense',
              icon: Icons.check_rounded,
              isLoading: _saving,
              loadingLabel: _receipts.isNotEmpty && _progress != null
                  ? 'Uploading $percent%'
                  : 'Saving...',
              onPressed: () => _submit(trip),
            ),
          ],
        ),
      ),
    );
  }
}

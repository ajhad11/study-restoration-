import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../auth/cubit/auth_cubit.dart';
import '../../../auth/cubit/auth_state.dart';
import '../../../../data/models/project_model.dart';
import '../../../../data/models/supervisor_expense_model.dart';
import '../../../../data/repositories/buildtrack_repository.dart';
import '../../../../data/repositories/storage_repository.dart';

class AddExpenseScreen extends StatefulWidget {
  final VoidCallback onExpenseAdded;

  const AddExpenseScreen({
    super.key,
    required this.onExpenseAdded,
  });

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _repo = BuildTrackRepository();
  final _storageRepo = StorageRepository();
  final _picker = ImagePicker();

  bool _isLoading = true;
  bool _isSaving = false;
  List<ProjectModel> _assignedProjects = [];

  // Form Controllers
  final _itemNameCtrl = TextEditingController();
  final _quantityCtrl = TextEditingController(text: '1');
  final _unitCtrl = TextEditingController(text: 'Bags');
  final _unitPriceCtrl = TextEditingController(text: '');
  final _totalAmountCtrl = TextEditingController(text: '');
  final _supplierCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _dateCtrl = TextEditingController(text: AppDateFormatter.toIsoDate(DateTime.now()));

  String? _selectedProjectId;
  String _selectedCategory = 'Cement & Concrete';
  bool _isLaborDirectTotalMode = false;

  Uint8List? _receiptImageBytes;
  String? _receiptFileName;

  @override
  void initState() {
    super.initState();
    _loadSupervisorProjects();

    _quantityCtrl.addListener(_recalculateTotal);
    _unitPriceCtrl.addListener(_recalculateTotal);
  }

  @override
  void dispose() {
    _quantityCtrl.dispose();
    _unitPriceCtrl.dispose();
    _totalAmountCtrl.dispose();
    _itemNameCtrl.dispose();
    _supplierCtrl.dispose();
    _notesCtrl.dispose();
    _dateCtrl.dispose();
    super.dispose();
  }

  void _recalculateTotal() {
    if (_isLaborDirectTotalMode) return;
    final qty = double.tryParse(_quantityCtrl.text.trim()) ?? 0.0;
    final price = double.tryParse(_unitPriceCtrl.text.trim()) ?? 0.0;
    if (qty > 0 && price > 0) {
      final total = qty * price;
      _totalAmountCtrl.text = total.toStringAsFixed(2);
    }
  }

  Future<void> _loadSupervisorProjects() async {
    setState(() => _isLoading = true);
    final authState = context.read<AuthCubit>().state;
    String? supervisorId;
    if (authState is Authenticated) {
      supervisorId = authState.user.id;
    }

    final projects = await _repo.getProjects(supervisorId: supervisorId);
    if (mounted) {
      setState(() {
        _assignedProjects = projects;
        if (projects.isNotEmpty) {
          _selectedProjectId = projects.first.id;
        }
        _isLoading = false;
      });
    }
  }

  Future<void> _pickReceipt(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 70,
        maxWidth: 1200,
      );
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        setState(() {
          _receiptImageBytes = bytes;
          _receiptFileName = picked.name;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not access image picker: $e')),
        );
      }
    }
  }

  Future<void> _submitExpense() async {
    if (_selectedProjectId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an assigned project site.')),
      );
      return;
    }

    if (_itemNameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter material or item name.')),
      );
      return;
    }

    final totalAmount = double.tryParse(_totalAmountCtrl.text.trim()) ?? 0.0;
    if (totalAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Total amount must be greater than zero.')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final authState = context.read<AuthCubit>().state;
      String supervisorId = 'b0000000-0000-0000-0000-000000000001';
      String supervisorName = 'Vikas Patel';
      if (authState is Authenticated) {
        supervisorId = authState.user.id;
        supervisorName = authState.user.fullName;
      }

      final selectedProj = _assignedProjects.firstWhere((p) => p.id == _selectedProjectId);

      String? uploadedReceiptUrl;
      if (_receiptImageBytes != null && _receiptFileName != null) {
        uploadedReceiptUrl = await _storageRepo.uploadReceiptImage(
          bytes: _receiptImageBytes!,
          fileName: _receiptFileName!,
        );
      }

      final expense = SupervisorExpenseModel(
        id: const Uuid().v4(),
        supervisorId: supervisorId,
        supervisorName: supervisorName,
        clientId: selectedProj.clientId,
        clientName: selectedProj.clientName,
        projectId: selectedProj.id,
        projectName: selectedProj.name,
        expenseDate: _dateCtrl.text.trim(),
        category: _selectedCategory,
        itemName: _itemNameCtrl.text.trim(),
        quantity: double.tryParse(_quantityCtrl.text.trim()) ?? 1.0,
        unit: _unitCtrl.text.trim(),
        unitPrice: double.tryParse(_unitPriceCtrl.text.trim()) ?? 0.0,
        totalAmount: totalAmount,
        supplierName: _supplierCtrl.text.trim().isEmpty ? null : _supplierCtrl.text.trim(),
        receiptUrl: uploadedReceiptUrl,
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
        status: 'submitted',
      );

      await _repo.addSupervisorExpense(expense);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Site expense successfully recorded!'),
            backgroundColor: AppColors.growthGreen,
          ),
        );
        widget.onExpenseAdded();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save expense: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: LoadingIndicator(message: 'Preparing expense logger...'),
      );
    }

    final categories = _repo.getConstructionCategories();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Add Site Expense / Purchase'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Site Selector Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Construction Site / Project *', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 8),
                    if (_assignedProjects.isEmpty)
                      const Text('No assigned projects found for your supervisor account.', style: TextStyle(color: AppColors.dangerRed))
                    else
                      DropdownButtonFormField<String>(
                        value: _selectedProjectId,
                        decoration: const InputDecoration(hintText: 'Select assigned site'),
                        items: _assignedProjects.map((p) => DropdownMenuItem(
                          value: p.id,
                          child: Text('${p.name} (${p.clientName ?? 'Client'})'),
                        )).toList(),
                        onChanged: (val) => setState(() => _selectedProjectId = val),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Material & Category Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Expense Details', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      decoration: const InputDecoration(labelText: 'Category *'),
                      items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _selectedCategory = val;
                            if (val.toLowerCase().contains('labor') || val.toLowerCase().contains('wages')) {
                              _isLaborDirectTotalMode = true;
                              _itemNameCtrl.text = 'Daily Wage Labor Team';
                              _unitCtrl.text = 'Lump Sum';
                            }
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _itemNameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Item / Material Name *',
                        hintText: 'e.g. UltraTech 53 Grade Cement',
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Direct Total Toggle for Labor vs Unit-rate calculation
                    Row(
                      children: [
                        Checkbox(
                          value: _isLaborDirectTotalMode,
                          onChanged: (val) => setState(() => _isLaborDirectTotalMode = val ?? false),
                        ),
                        const Expanded(
                          child: Text(
                            'Direct lump-sum total (for labor wages, freight, or machine hire)',
                            style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    if (!_isLaborDirectTotalMode) ...[
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _quantityCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'Quantity', hintText: '40'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _unitCtrl,
                              decoration: const InputDecoration(labelText: 'Unit', hintText: 'Bags / Tons / Nos'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _unitPriceCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Unit Price (₹)',
                          prefixText: '₹ ',
                          hintText: '375',
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    TextField(
                      controller: _totalAmountCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Total Amount (₹) *',
                        prefixText: '₹ ',
                        hintText: '15000',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Vendor & Receipt Attachment Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Supplier & Receipt Photo (Optional)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _supplierCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Supplier / Shop / Contractor Name',
                        hintText: 'e.g. Kerala Builders Depot',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _dateCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Purchase Date (YYYY-MM-DD)',
                        suffixIcon: Icon(Icons.calendar_today, size: 18),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _notesCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Site Notes & Details',
                        hintText: 'e.g. Delivered to Nair Residence Villa site',
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Receipt Upload Buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.camera_alt, size: 18),
                            label: const Text('Take Photo'),
                            onPressed: () => _pickReceipt(ImageSource.camera),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.photo_library, size: 18),
                            label: const Text('Choose Photo'),
                            onPressed: () => _pickReceipt(ImageSource.gallery),
                          ),
                        ),
                      ],
                    ),
                    if (_receiptImageBytes != null) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.check_circle, color: AppColors.growthGreen, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Receipt attached: ${_receiptFileName ?? "Image"} (${(_receiptImageBytes!.length / 1024).toStringAsFixed(0)} KB)',
                              style: const TextStyle(fontSize: 12, color: AppColors.growthGreen, fontWeight: FontWeight.bold),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, size: 16),
                            onPressed: () => setState(() {
                              _receiptImageBytes = null;
                              _receiptFileName = null;
                            }),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _isSaving ? null : _submitExpense,
                child: _isSaving
                    ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                    : const Text('Submit Site Expense', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

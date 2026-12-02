class SupervisorExpenseModel {
  final String id;
  final String supervisorId;
  final String? supervisorName;
  final String clientId;
  final String? clientName;
  final String projectId;
  final String? projectName;
  final String expenseDate;
  final String category;
  final String itemName;
  final double quantity;
  final String? unit;
  final double unitPrice;
  final double totalAmount;
  final String? supplierName;
  final String? receiptUrl;
  final String? notes;
  final String status; // 'submitted', 'verified', 'flagged', 'adjusted'
  final String? flagReason;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  SupervisorExpenseModel({
    required this.id,
    required this.supervisorId,
    this.supervisorName,
    required this.clientId,
    this.clientName,
    required this.projectId,
    this.projectName,
    required this.expenseDate,
    required this.category,
    required this.itemName,
    this.quantity = 1.0,
    this.unit,
    this.unitPrice = 0.0,
    required this.totalAmount,
    this.supplierName,
    this.receiptUrl,
    this.notes,
    this.status = 'submitted',
    this.flagReason,
    this.createdAt,
    this.updatedAt,
  });

  bool get isFlagged => status == 'flagged';
  bool get isVerified => status == 'verified';

  factory SupervisorExpenseModel.fromJson(Map<String, dynamic> json) {
    String? supervisorName;
    if (json['profiles'] != null && json['profiles'] is Map) {
      supervisorName = json['profiles']['full_name']?.toString();
    } else if (json['supervisor_name'] != null) {
      supervisorName = json['supervisor_name']?.toString();
    }

    String? clientName;
    if (json['clients'] != null && json['clients'] is Map) {
      clientName = json['clients']['name']?.toString();
    } else if (json['client_name'] != null) {
      clientName = json['client_name']?.toString();
    }

    String? projectName;
    if (json['projects'] != null && json['projects'] is Map) {
      projectName = json['projects']['name']?.toString();
    } else if (json['project_name'] != null) {
      projectName = json['project_name']?.toString();
    }

    return SupervisorExpenseModel(
      id: json['id'] as String,
      supervisorId: (json['supervisor_id'] as String?) ?? '',
      supervisorName: supervisorName,
      clientId: (json['client_id'] as String?) ?? '',
      clientName: clientName,
      projectId: (json['project_id'] as String?) ?? '',
      projectName: projectName,
      expenseDate: (json['expense_date'] as String?) ?? '',
      category: (json['category'] as String?) ?? '',
      itemName: (json['item_name'] as String?) ?? '',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 1.0,
      unit: json['unit'] as String?,
      unitPrice: (json['unit_price'] as num?)?.toDouble() ?? 0.0,
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
      supplierName: json['supplier_name'] as String?,
      receiptUrl: json['receipt_url'] as String?,
      notes: json['notes'] as String?,
      status: (json['status'] as String?) ?? 'submitted',
      flagReason: json['flag_reason'] as String?,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'supervisor_id': supervisorId,
      'client_id': clientId,
      'project_id': projectId,
      'expense_date': expenseDate,
      'category': category,
      'item_name': itemName,
      'quantity': quantity,
      'unit': unit,
      'unit_price': unitPrice,
      'total_amount': totalAmount,
      'supplier_name': supplierName,
      'receipt_url': receiptUrl,
      'notes': notes,
      'status': status,
      'flag_reason': flagReason,
    };
  }
}

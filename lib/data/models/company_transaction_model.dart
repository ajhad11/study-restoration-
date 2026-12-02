class CompanyTransactionModel {
  final String id;
  final String transactionType; // 'income' | 'expense'
  final String transactionDate;
  final String category;
  final String description;
  final double amount;
  final String paymentMethod;
  final String? referenceNumber;
  final String? attachmentUrl;
  final String? projectId;
  final String? projectName;
  final String? clientId;
  final String? clientName;
  final String? recordedBy;
  final DateTime? createdAt;

  CompanyTransactionModel({
    required this.id,
    required this.transactionType,
    required this.transactionDate,
    required this.category,
    required this.description,
    required this.amount,
    this.paymentMethod = 'bank_transfer',
    this.referenceNumber,
    this.attachmentUrl,
    this.projectId,
    this.projectName,
    this.clientId,
    this.clientName,
    this.recordedBy,
    this.createdAt,
  });

  bool get isIncome => transactionType == 'income';
  bool get isExpense => transactionType == 'expense';

  factory CompanyTransactionModel.fromJson(Map<String, dynamic> json) {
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

    return CompanyTransactionModel(
      id: json['id'] as String,
      transactionType: (json['transaction_type'] as String?) ?? 'expense',
      transactionDate: (json['transaction_date'] as String?) ?? '',
      category: (json['category'] as String?) ?? 'General',
      description: (json['description'] as String?) ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      paymentMethod: (json['payment_method'] as String?) ?? 'bank_transfer',
      referenceNumber: json['reference_number'] as String?,
      attachmentUrl: json['attachment_url'] as String?,
      projectId: json['project_id'] as String?,
      projectName: projectName,
      clientId: json['client_id'] as String?,
      clientName: clientName,
      recordedBy: json['recorded_by'] as String?,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'transaction_type': transactionType,
      'transaction_date': transactionDate,
      'category': category,
      'description': description,
      'amount': amount,
      'payment_method': paymentMethod,
      'reference_number': referenceNumber,
      'attachment_url': attachmentUrl,
      if (projectId != null) 'project_id': projectId,
      if (clientId != null) 'client_id': clientId,
      if (recordedBy != null) 'recorded_by': recordedBy,
    };
  }
}

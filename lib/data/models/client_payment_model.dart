class ClientPaymentModel {
  final String id;
  final String clientId;
  final String? clientName;
  final String? projectId;
  final String? projectName;
  final String paymentDate;
  final double amount;
  final String paymentMethod; // 'cash', 'bank_transfer', 'cheque', 'upi', 'neft', 'rtgs', 'other'
  final String? referenceNumber;
  final String? notes;
  final String? recordedBy;
  final DateTime? createdAt;

  ClientPaymentModel({
    required this.id,
    required this.clientId,
    this.clientName,
    this.projectId,
    this.projectName,
    required this.paymentDate,
    required this.amount,
    this.paymentMethod = 'bank_transfer',
    this.referenceNumber,
    this.notes,
    this.recordedBy,
    this.createdAt,
  });

  factory ClientPaymentModel.fromJson(Map<String, dynamic> json) {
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

    return ClientPaymentModel(
      id: json['id'] as String,
      clientId: (json['client_id'] as String?) ?? '',
      clientName: clientName,
      projectId: json['project_id'] as String?,
      projectName: projectName,
      paymentDate: (json['payment_date'] as String?) ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      paymentMethod: (json['payment_method'] as String?) ?? 'bank_transfer',
      referenceNumber: json['reference_number'] as String?,
      notes: json['notes'] as String?,
      recordedBy: json['recorded_by'] as String?,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'client_id': clientId,
      if (projectId != null) 'project_id': projectId,
      'payment_date': paymentDate,
      'amount': amount,
      'payment_method': paymentMethod,
      'reference_number': referenceNumber,
      'notes': notes,
      if (recordedBy != null) 'recorded_by': recordedBy,
    };
  }
}

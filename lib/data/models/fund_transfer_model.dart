class FundTransferModel {
  final String id;
  final String supervisorId;
  final String? supervisorName;
  final String transferDate;
  final double amount;
  final String paymentMethod;
  final String? referenceNumber;
  final String? notes;
  final String? transferredBy;
  final DateTime? createdAt;

  FundTransferModel({
    required this.id,
    required this.supervisorId,
    this.supervisorName,
    required this.transferDate,
    required this.amount,
    this.paymentMethod = 'bank_transfer',
    this.referenceNumber,
    this.notes,
    this.transferredBy,
    this.createdAt,
  });

  factory FundTransferModel.fromJson(Map<String, dynamic> json) {
    String? supervisorName;
    if (json['profiles'] != null && json['profiles'] is Map) {
      supervisorName = json['profiles']['full_name']?.toString();
    } else if (json['supervisor_name'] != null) {
      supervisorName = json['supervisor_name']?.toString();
    }

    return FundTransferModel(
      id: json['id'] as String,
      supervisorId: (json['supervisor_id'] as String?) ?? '',
      supervisorName: supervisorName,
      transferDate: (json['transfer_date'] as String?) ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      paymentMethod: (json['payment_method'] as String?) ?? 'bank_transfer',
      referenceNumber: json['reference_number'] as String?,
      notes: json['notes'] as String?,
      transferredBy: json['transferred_by'] as String?,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'supervisor_id': supervisorId,
      'transfer_date': transferDate,
      'amount': amount,
      'payment_method': paymentMethod,
      'reference_number': referenceNumber,
      'notes': notes,
      if (transferredBy != null) 'transferred_by': transferredBy,
    };
  }
}

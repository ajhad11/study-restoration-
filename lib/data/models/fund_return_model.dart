class FundReturnModel {
  final String id;
  final String supervisorId;
  final String? supervisorName;
  final String returnDate;
  final double amount;
  final String paymentMethod;
  final String? referenceNumber;
  final String? notes;
  final String? receivedBy;
  final DateTime? createdAt;

  FundReturnModel({
    required this.id,
    required this.supervisorId,
    this.supervisorName,
    required this.returnDate,
    required this.amount,
    this.paymentMethod = 'bank_transfer',
    this.referenceNumber,
    this.notes,
    this.receivedBy,
    this.createdAt,
  });

  factory FundReturnModel.fromJson(Map<String, dynamic> json) {
    String? supervisorName;
    if (json['profiles'] != null && json['profiles'] is Map) {
      supervisorName = json['profiles']['full_name']?.toString();
    } else if (json['supervisor_name'] != null) {
      supervisorName = json['supervisor_name']?.toString();
    }

    return FundReturnModel(
      id: json['id'] as String,
      supervisorId: (json['supervisor_id'] as String?) ?? '',
      supervisorName: supervisorName,
      returnDate: (json['return_date'] as String?) ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      paymentMethod: (json['payment_method'] as String?) ?? 'bank_transfer',
      referenceNumber: json['reference_number'] as String?,
      notes: json['notes'] as String?,
      receivedBy: json['received_by'] as String?,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'supervisor_id': supervisorId,
      'return_date': returnDate,
      'amount': amount,
      'payment_method': paymentMethod,
      'reference_number': referenceNumber,
      'notes': notes,
      if (receivedBy != null) 'received_by': receivedBy,
    };
  }
}

class FundAdjustmentModel {
  final String id;
  final String supervisorId;
  final String? supervisorName;
  final String adjustmentDate;
  final double amount;
  final String reason;
  final String? adjustedBy;
  final DateTime? createdAt;

  FundAdjustmentModel({
    required this.id,
    required this.supervisorId,
    this.supervisorName,
    required this.adjustmentDate,
    required this.amount,
    required this.reason,
    this.adjustedBy,
    this.createdAt,
  });

  factory FundAdjustmentModel.fromJson(Map<String, dynamic> json) {
    String? supervisorName;
    if (json['profiles'] != null && json['profiles'] is Map) {
      supervisorName = json['profiles']['full_name']?.toString();
    } else if (json['supervisor_name'] != null) {
      supervisorName = json['supervisor_name']?.toString();
    }

    return FundAdjustmentModel(
      id: json['id'] as String,
      supervisorId: (json['supervisor_id'] as String?) ?? '',
      supervisorName: supervisorName,
      adjustmentDate: (json['adjustment_date'] as String?) ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      reason: (json['reason'] as String?) ?? '',
      adjustedBy: json['adjusted_by'] as String?,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'supervisor_id': supervisorId,
      'adjustment_date': adjustmentDate,
      'amount': amount,
      'reason': reason,
      if (adjustedBy != null) 'adjusted_by': adjustedBy,
    };
  }
}

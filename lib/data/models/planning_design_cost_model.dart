class PlanningDesignCostModel {
  final String id;
  final String clientId;
  final String? clientName;
  final String projectId;
  final String? projectName;
  final String costDate;
  final String category; // 'planning_fee', 'architectural_design', 'structural_design', 'consultation', 'sanction_approval', 'other'
  final double amount;
  final String paymentStatus; // 'pending', 'paid', 'partially_paid'
  final String? notes;
  final String? recordedBy;
  final DateTime? createdAt;

  PlanningDesignCostModel({
    required this.id,
    required this.clientId,
    this.clientName,
    required this.projectId,
    this.projectName,
    required this.costDate,
    required this.category,
    required this.amount,
    this.paymentStatus = 'pending',
    this.notes,
    this.recordedBy,
    this.createdAt,
  });

  String get categoryDisplayName {
    switch (category) {
      case 'planning_fee':
        return 'Planning Fee';
      case 'architectural_design':
        return 'Architectural Design';
      case 'structural_design':
        return 'Structural Design';
      case 'consultation':
        return 'Consultation Charges';
      case 'sanction_approval':
        return 'Municipal Sanctions';
      default:
        return category.replaceAll('_', ' ').toUpperCase();
    }
  }

  factory PlanningDesignCostModel.fromJson(Map<String, dynamic> json) {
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

    return PlanningDesignCostModel(
      id: json['id'] as String,
      clientId: (json['client_id'] as String?) ?? '',
      clientName: clientName,
      projectId: (json['project_id'] as String?) ?? '',
      projectName: projectName,
      costDate: (json['cost_date'] as String?) ?? '',
      category: (json['category'] as String?) ?? 'other',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      paymentStatus: (json['payment_status'] as String?) ?? 'pending',
      notes: json['notes'] as String?,
      recordedBy: json['recorded_by'] as String?,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'client_id': clientId,
      'project_id': projectId,
      'cost_date': costDate,
      'category': category,
      'amount': amount,
      'payment_status': paymentStatus,
      'notes': notes,
      if (recordedBy != null) 'recorded_by': recordedBy,
    };
  }
}

class ExpenseCategoryModel {
  final String id;
  final String name;
  final String type; // 'construction', 'company', 'planning_design'
  final bool isDefault;

  ExpenseCategoryModel({
    required this.id,
    required this.name,
    required this.type,
    this.isDefault = false,
  });

  factory ExpenseCategoryModel.fromJson(Map<String, dynamic> json) {
    return ExpenseCategoryModel(
      id: json['id'] as String,
      name: (json['name'] as String?) ?? '',
      type: (json['type'] as String?) ?? 'construction',
      isDefault: (json['is_default'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'is_default': isDefault,
    };
  }
}

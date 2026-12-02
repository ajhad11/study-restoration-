class ProjectModel {
  final String id;
  final String name;
  final String clientId;
  final String? clientName;
  final String? siteAddress;
  final String? startDate;
  final String? expectedCompletionDate;
  final String status; // 'planning', 'in_progress', 'on_hold', 'completed', 'archived'
  final double agreedConstructionCost;
  final double planningDesigningCharges;
  final double otherCharges;
  final String? notes;
  final bool isArchived;
  final String? createdBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<String> assignedSupervisorIds;
  final List<String> assignedSupervisorNames;

  // Real ledger computed totals
  final double totalPaymentsReceived;
  final double totalConstructionExpenses;
  final double totalPlanningCosts;

  ProjectModel({
    required this.id,
    required this.name,
    required this.clientId,
    this.clientName,
    this.siteAddress,
    this.startDate,
    this.expectedCompletionDate,
    this.status = 'in_progress',
    this.agreedConstructionCost = 0.0,
    this.planningDesigningCharges = 0.0,
    this.otherCharges = 0.0,
    this.notes,
    this.isArchived = false,
    this.createdBy,
    this.createdAt,
    this.updatedAt,
    this.assignedSupervisorIds = const [],
    this.assignedSupervisorNames = const [],
    this.totalPaymentsReceived = 0.0,
    this.totalConstructionExpenses = 0.0,
    this.totalPlanningCosts = 0.0,
  });

  /// Target Profit is 15% of agreed construction cost ONLY
  double get targetProfit15Percent => agreedConstructionCost * 0.15;

  /// Agreed Construction cost + Target Profit (excluding planning fees)
  double get constructionAmountWithTargetProfit => agreedConstructionCost + targetProfit15Percent;

  /// Total contract value including planning & other charges
  double get totalContractValue => agreedConstructionCost + planningDesigningCharges + otherCharges;

  /// Remaining construction cost balance (Budget remaining to spend)
  double get constructionCostBalance => agreedConstructionCost - totalConstructionExpenses;

  /// Realized cash margin on construction (Collected payments minus actual site expenses)
  double get realizedConstructionMargin => totalPaymentsReceived - totalConstructionExpenses;

  /// Remaining amount receivable from client
  double get remainingReceivable => (agreedConstructionCost - totalPaymentsReceived) > 0
      ? (agreedConstructionCost - totalPaymentsReceived)
      : 0.0;

  factory ProjectModel.fromJson(Map<String, dynamic> json) {
    List<String> supIds = [];
    List<String> supNames = [];

    if (json['project_supervisors'] != null && json['project_supervisors'] is List) {
      for (final item in json['project_supervisors']) {
        if (item is Map) {
          if (item['supervisor_id'] != null) supIds.add(item['supervisor_id'].toString());
          if (item['profiles'] != null && item['profiles'] is Map && item['profiles']['full_name'] != null) {
            supNames.add(item['profiles']['full_name'].toString());
          }
        }
      }
    }

    String? clientName;
    if (json['clients'] != null && json['clients'] is Map) {
      clientName = json['clients']['name']?.toString();
    } else if (json['client_name'] != null) {
      clientName = json['client_name']?.toString();
    }

    return ProjectModel(
      id: json['id'] as String,
      name: (json['name'] as String?) ?? 'Unnamed Project',
      clientId: (json['client_id'] as String?) ?? '',
      clientName: clientName,
      siteAddress: json['site_address'] as String?,
      startDate: json['start_date'] as String?,
      expectedCompletionDate: json['expected_completion_date'] as String?,
      status: (json['status'] as String?) ?? 'in_progress',
      agreedConstructionCost: (json['agreed_construction_cost'] as num?)?.toDouble() ?? 0.0,
      planningDesigningCharges: (json['planning_designing_charges'] as num?)?.toDouble() ?? 0.0,
      otherCharges: (json['other_charges'] as num?)?.toDouble() ?? 0.0,
      notes: json['notes'] as String?,
      isArchived: (json['is_archived'] as bool?) ?? false,
      createdBy: json['created_by'] as String?,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at'].toString()) : null,
      assignedSupervisorIds: supIds,
      assignedSupervisorNames: supNames,
      totalPaymentsReceived: (json['total_payments_received'] as num?)?.toDouble() ?? 0.0,
      totalConstructionExpenses: (json['total_construction_expenses'] as num?)?.toDouble() ?? 0.0,
      totalPlanningCosts: (json['total_planning_costs'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'client_id': clientId,
      'site_address': siteAddress,
      'start_date': startDate,
      'expected_completion_date': expectedCompletionDate,
      'status': status,
      'agreed_construction_cost': agreedConstructionCost,
      'planning_designing_charges': planningDesigningCharges,
      'other_charges': otherCharges,
      'notes': notes,
      'is_archived': isArchived,
      if (createdBy != null) 'created_by': createdBy,
    };
  }

  ProjectModel copyWith({
    String? id,
    String? name,
    String? clientId,
    String? clientName,
    String? siteAddress,
    String? startDate,
    String? expectedCompletionDate,
    String? status,
    double? agreedConstructionCost,
    double? planningDesigningCharges,
    double? otherCharges,
    String? notes,
    bool? isArchived,
    List<String>? assignedSupervisorIds,
    List<String>? assignedSupervisorNames,
    double? totalPaymentsReceived,
    double? totalConstructionExpenses,
    double? totalPlanningCosts,
  }) {
    return ProjectModel(
      id: id ?? this.id,
      name: name ?? this.name,
      clientId: clientId ?? this.clientId,
      clientName: clientName ?? this.clientName,
      siteAddress: siteAddress ?? this.siteAddress,
      startDate: startDate ?? this.startDate,
      expectedCompletionDate: expectedCompletionDate ?? this.expectedCompletionDate,
      status: status ?? this.status,
      agreedConstructionCost: agreedConstructionCost ?? this.agreedConstructionCost,
      planningDesigningCharges: planningDesigningCharges ?? this.planningDesigningCharges,
      otherCharges: otherCharges ?? this.otherCharges,
      notes: notes ?? this.notes,
      isArchived: isArchived ?? this.isArchived,
      createdBy: createdBy,
      createdAt: createdAt,
      updatedAt: updatedAt,
      assignedSupervisorIds: assignedSupervisorIds ?? this.assignedSupervisorIds,
      assignedSupervisorNames: assignedSupervisorNames ?? this.assignedSupervisorNames,
      totalPaymentsReceived: totalPaymentsReceived ?? this.totalPaymentsReceived,
      totalConstructionExpenses: totalConstructionExpenses ?? this.totalConstructionExpenses,
      totalPlanningCosts: totalPlanningCosts ?? this.totalPlanningCosts,
    );
  }
}

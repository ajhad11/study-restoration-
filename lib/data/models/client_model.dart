class ClientModel {
  final String id;
  final String name;
  final String? phone;
  final String? email;
  final String? address;
  final String? notes;
  final bool isArchived;
  final String? createdBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  // Computed summary fields when joined
  final double totalPaid;
  final double totalAgreedCost;
  final double totalExpenses;

  ClientModel({
    required this.id,
    required this.name,
    this.phone,
    this.email,
    this.address,
    this.notes,
    this.isArchived = false,
    this.createdBy,
    this.createdAt,
    this.updatedAt,
    this.totalPaid = 0.0,
    this.totalAgreedCost = 0.0,
    this.totalExpenses = 0.0,
  });

  double get remainingReceivable => (totalAgreedCost - totalPaid) > 0 ? (totalAgreedCost - totalPaid) : 0.0;

  factory ClientModel.fromJson(Map<String, dynamic> json) {
    return ClientModel(
      id: json['id'] as String,
      name: (json['name'] as String?) ?? 'Unnamed Client',
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      address: json['address'] as String?,
      notes: json['notes'] as String?,
      isArchived: (json['is_archived'] as bool?) ?? false,
      createdBy: json['created_by'] as String?,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at'].toString()) : null,
      totalPaid: (json['total_paid'] as num?)?.toDouble() ?? 0.0,
      totalAgreedCost: (json['total_agreed_cost'] as num?)?.toDouble() ?? 0.0,
      totalExpenses: (json['total_expenses'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'address': address,
      'notes': notes,
      'is_archived': isArchived,
      if (createdBy != null) 'created_by': createdBy,
    };
  }

  ClientModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    String? address,
    String? notes,
    bool? isArchived,
    double? totalPaid,
    double? totalAgreedCost,
    double? totalExpenses,
  }) {
    return ClientModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      notes: notes ?? this.notes,
      isArchived: isArchived ?? this.isArchived,
      createdBy: createdBy,
      createdAt: createdAt,
      updatedAt: updatedAt,
      totalPaid: totalPaid ?? this.totalPaid,
      totalAgreedCost: totalAgreedCost ?? this.totalAgreedCost,
      totalExpenses: totalExpenses ?? this.totalExpenses,
    );
  }
}

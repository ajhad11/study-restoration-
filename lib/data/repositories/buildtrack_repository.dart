import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/config/supabase_config.dart';
import '../../core/utils/debug_logger.dart';
import '../models/profile_model.dart';
import '../models/client_model.dart';
import '../models/project_model.dart';
import '../models/client_payment_model.dart';
import '../models/company_transaction_model.dart';
import '../models/fund_transfer_model.dart';
import '../models/supervisor_expense_model.dart';
import '../models/fund_return_model.dart';
import '../models/planning_design_cost_model.dart';
import '../models/supervisor_fund_summary_model.dart';
import '../models/dashboard_stats_model.dart';

class BuildTrackRepository {
  static final BuildTrackRepository _instance = BuildTrackRepository._internal();
  factory BuildTrackRepository() => _instance;
  BuildTrackRepository._internal();

  SupabaseClient? get _client => SupabaseConfig.isConfigured ? Supabase.instance.client : null;

  // Local state cache for offline/dev fallback when Supabase is not yet populated
  final List<ProfileModel> _fallbackProfiles = [
    ProfileModel(
      id: 'a0000000-0000-0000-0000-000000000001',
      email: 'admin@buildtrack.in',
      fullName: 'Ramesh Sharma (MD)',
      phone: '+91 9876500001',
      role: 'admin',
      employeeCode: 'BT-ADM-001',
      isActive: true,
      createdAt: DateTime(2026, 1, 1),
    ),
    ProfileModel(
      id: 'b0000000-0000-0000-0000-000000000001',
      email: 'supervisor1@buildtrack.in',
      fullName: 'Vikas Patel',
      phone: '+91 9876500002',
      role: 'supervisor',
      employeeCode: 'BT-SUP-001',
      isActive: true,
      createdAt: DateTime(2026, 1, 2),
    ),
    ProfileModel(
      id: 'b0000000-0000-0000-0000-000000000002',
      email: 'supervisor2@buildtrack.in',
      fullName: 'Arjun Verma',
      phone: '+91 9876500003',
      role: 'supervisor',
      employeeCode: 'BT-SUP-002',
      isActive: true,
      createdAt: DateTime(2026, 1, 3),
    ),
  ];

  final List<ClientModel> _fallbackClients = [
    ClientModel(
      id: 'c0000000-0000-0000-0000-000000000001',
      name: 'Dr. Rajan Nair',
      phone: '+91 9876543210',
      email: 'rajan.nair@example.com',
      address: 'Kadavanthra, Kochi, Kerala',
      notes: 'Residential luxury villa client',
      createdAt: DateTime(2026, 1, 10),
    ),
    ClientModel(
      id: 'c0000000-0000-0000-0000-000000000002',
      name: 'Greenfield Developers Pvt Ltd',
      phone: '+91 9845012345',
      email: 'contact@greenfield.in',
      address: 'Indiranagar, Bengaluru, Karnataka',
      notes: 'Commercial retail development client',
      createdAt: DateTime(2026, 1, 15),
    ),
    ClientModel(
      id: 'c0000000-0000-0000-0000-000000000003',
      name: 'Ananya Rao',
      phone: '+91 9712345678',
      email: 'ananya.rao@example.com',
      address: 'Jubilee Hills, Hyderabad, Telangana',
      notes: 'Modern duplex residence client',
      createdAt: DateTime(2026, 1, 20),
    ),
  ];

  final List<ProjectModel> _fallbackProjects = [
    ProjectModel(
      id: 'd0000000-0000-0000-0000-000000000001',
      name: 'Nair Residence Villa',
      clientId: 'c0000000-0000-0000-0000-000000000001',
      clientName: 'Dr. Rajan Nair',
      siteAddress: 'Plot 42, Riverview Enclave, Kochi',
      startDate: '2026-01-10',
      expectedCompletionDate: '2026-11-30',
      status: 'in_progress',
      agreedConstructionCost: 1000000.00, // ₹10,00,000 (Target profit = ₹1,50,000)
      planningDesigningCharges: 50000.00,
      otherCharges: 15000.00,
      notes: '3500 sq ft G+1 premium residential build',
      assignedSupervisorIds: ['b0000000-0000-0000-0000-000000000001'],
      assignedSupervisorNames: ['Vikas Patel'],
      createdAt: DateTime(2026, 1, 10),
    ),
    ProjectModel(
      id: 'd0000000-0000-0000-0000-000000000002',
      name: 'Greenfield Commercial Plaza',
      clientId: 'c0000000-0000-0000-0000-000000000002',
      clientName: 'Greenfield Developers Pvt Ltd',
      siteAddress: 'Main Road, Whitefield, Bengaluru',
      startDate: '2026-02-01',
      expectedCompletionDate: '2027-04-15',
      status: 'in_progress',
      agreedConstructionCost: 4500000.00,
      planningDesigningCharges: 200000.00,
      otherCharges: 50000.00,
      notes: 'Retail showroom and commercial office floors',
      assignedSupervisorIds: ['b0000000-0000-0000-0000-000000000001'],
      assignedSupervisorNames: ['Vikas Patel'],
      createdAt: DateTime(2026, 1, 15),
    ),
    ProjectModel(
      id: 'd0000000-0000-0000-0000-000000000003',
      name: 'Rao Modern Duplex',
      clientId: 'c0000000-0000-0000-0000-000000000003',
      clientName: 'Ananya Rao',
      siteAddress: 'Road No 10, Jubilee Hills, Hyderabad',
      startDate: '2026-03-01',
      expectedCompletionDate: '2026-12-20',
      status: 'in_progress',
      agreedConstructionCost: 1800000.00,
      planningDesigningCharges: 75000.00,
      otherCharges: 20000.00,
      notes: 'Contemporary architectural residence',
      assignedSupervisorIds: ['b0000000-0000-0000-0000-000000000002'],
      assignedSupervisorNames: ['Arjun Verma'],
      createdAt: DateTime(2026, 1, 20),
    ),
  ];

  final List<ClientPaymentModel> _fallbackPayments = [
    ClientPaymentModel(
      id: 'e0000000-0000-0000-0000-000000000001',
      clientId: 'c0000000-0000-0000-0000-000000000001',
      clientName: 'Dr. Rajan Nair',
      projectId: 'd0000000-0000-0000-0000-000000000001',
      projectName: 'Nair Residence Villa',
      paymentDate: '2026-01-15',
      amount: 300000.00,
      paymentMethod: 'neft',
      referenceNumber: 'NEFT-SBI-4928174',
      notes: 'Advance payment for foundation work',
      createdAt: DateTime(2026, 1, 15),
    ),
    ClientPaymentModel(
      id: 'e0000000-0000-0000-0000-000000000002',
      clientId: 'c0000000-0000-0000-0000-000000000001',
      clientName: 'Dr. Rajan Nair',
      projectId: 'd0000000-0000-0000-0000-000000000001',
      projectName: 'Nair Residence Villa',
      paymentDate: '2026-02-20',
      amount: 200000.00,
      paymentMethod: 'bank_transfer',
      referenceNumber: 'HDFC-IMPS-829104',
      notes: 'Second milestone payment for plinth level',
      createdAt: DateTime(2026, 2, 20),
    ),
    ClientPaymentModel(
      id: 'e0000000-0000-0000-0000-000000000003',
      clientId: 'c0000000-0000-0000-0000-000000000002',
      clientName: 'Greenfield Developers Pvt Ltd',
      projectId: 'd0000000-0000-0000-0000-000000000002',
      projectName: 'Greenfield Commercial Plaza',
      paymentDate: '2026-02-05',
      amount: 1000000.00,
      paymentMethod: 'rtgs',
      referenceNumber: 'ICICI-RTGS-928172',
      notes: 'Initial mobilization payment',
      createdAt: DateTime(2026, 2, 5),
    ),
  ];

  // Benchmark: Transfer ₹50,000 to Vikas Patel
  final List<FundTransferModel> _fallbackTransfers = [
    FundTransferModel(
      id: 'f0000000-0000-0000-0000-000000000001',
      supervisorId: 'b0000000-0000-0000-0000-000000000001',
      supervisorName: 'Vikas Patel',
      transferDate: '2026-02-01',
      amount: 50000.00,
      paymentMethod: 'upi',
      referenceNumber: 'UPI-REF-938210492',
      notes: 'Site operational advance for materials & labor',
      createdAt: DateTime(2026, 2, 1),
    ),
  ];

  // Benchmark: Expenses of ₹25,000 (15,000 + 10,000). Remaining balance = ₹25,000!
  final List<SupervisorExpenseModel> _fallbackExpenses = [
    SupervisorExpenseModel(
      id: 'ba000000-0000-0000-0000-000000000001',
      supervisorId: 'b0000000-0000-0000-0000-000000000001',
      supervisorName: 'Vikas Patel',
      clientId: 'c0000000-0000-0000-0000-000000000001',
      clientName: 'Dr. Rajan Nair',
      projectId: 'd0000000-0000-0000-0000-000000000001',
      projectName: 'Nair Residence Villa',
      expenseDate: '2026-02-03',
      category: 'Cement & Concrete',
      itemName: 'UltraTech 53 Grade Cement',
      quantity: 40,
      unit: 'Bags',
      unitPrice: 375.00,
      totalAmount: 15000.00,
      supplierName: 'Kerala Builders Depot',
      notes: 'Delivered to Nair Residence Villa site',
      status: 'verified',
      createdAt: DateTime(2026, 2, 3),
    ),
    SupervisorExpenseModel(
      id: 'ba000000-0000-0000-0000-000000000002',
      supervisorId: 'b0000000-0000-0000-0000-000000000001',
      supervisorName: 'Vikas Patel',
      clientId: 'c0000000-0000-0000-0000-000000000001',
      clientName: 'Dr. Rajan Nair',
      projectId: 'd0000000-0000-0000-0000-000000000001',
      projectName: 'Nair Residence Villa',
      expenseDate: '2026-02-04',
      category: 'Daily Wage Labor & Masons',
      itemName: 'Masonry & Excavation Labor (10 masons)',
      quantity: 1,
      unit: 'Lump Sum',
      unitPrice: 10000.00,
      totalAmount: 10000.00,
      supplierName: 'Direct Site Labor Team',
      notes: 'Daily wages paid in cash for foundation trenching',
      status: 'submitted',
      createdAt: DateTime(2026, 2, 4),
    ),
  ];

  final List<FundReturnModel> _fallbackReturns = [];
  final List<FundAdjustmentModel> _fallbackAdjustments = [];

  final List<PlanningDesignCostModel> _fallbackPlanningCosts = [
    PlanningDesignCostModel(
      id: 'da000000-0000-0000-0000-000000000001',
      clientId: 'c0000000-0000-0000-0000-000000000001',
      clientName: 'Dr. Rajan Nair',
      projectId: 'd0000000-0000-0000-0000-000000000001',
      projectName: 'Nair Residence Villa',
      costDate: '2026-01-05',
      category: 'architectural_design',
      amount: 30000.00,
      paymentStatus: 'paid',
      notes: 'Architectural 3D elevation and floor layout',
      createdAt: DateTime(2026, 1, 5),
    ),
    PlanningDesignCostModel(
      id: 'da000000-0000-0000-0000-000000000002',
      clientId: 'c0000000-0000-0000-0000-000000000001',
      clientName: 'Dr. Rajan Nair',
      projectId: 'd0000000-0000-0000-0000-000000000001',
      projectName: 'Nair Residence Villa',
      costDate: '2026-01-08',
      category: 'structural_design',
      amount: 20000.00,
      paymentStatus: 'pending',
      notes: 'Structural column & foundation load analysis',
      createdAt: DateTime(2026, 1, 8),
    ),
  ];

  final List<CompanyTransactionModel> _fallbackTransactions = [
    CompanyTransactionModel(
      id: 'ca000000-0000-0000-0000-000000000001',
      transactionType: 'expense',
      transactionDate: '2026-02-01',
      category: 'Office Rent & Maintenance',
      description: 'Head Office Monthly Rent - February 2026',
      amount: 25000.00,
      paymentMethod: 'bank_transfer',
      referenceNumber: 'HDFC-RENT-0291',
      createdAt: DateTime(2026, 2, 1),
    ),
    CompanyTransactionModel(
      id: 'ca000000-0000-0000-0000-000000000002',
      transactionType: 'expense',
      transactionDate: '2026-02-05',
      category: 'Utility Bills & Internet',
      description: 'Broadband and Office Electricity',
      amount: 3500.00,
      paymentMethod: 'upi',
      referenceNumber: 'UPI-BILL-382910',
      createdAt: DateTime(2026, 2, 5),
    ),
  ];

  final List<String> _defaultConstructionCategories = [
    'Cement & Concrete',
    'Steel & TMT Bars',
    'Sand, Gravel & Aggregates',
    'Bricks & Blocks',
    'Daily Wage Labor & Masons',
    'Plumbing & Sanitary',
    'Electrical & Wiring',
    'Paint, Primer & Finishes',
    'Tiles, Marble & Granite',
    'Woodwork & Carpentry',
    'Machinery & Equipment Rental',
    'Transport & Site Logistics',
    'Site Safety & Tools',
    'Other Site Purchases',
  ];

  List<String> getConstructionCategories() => List.unmodifiable(_defaultConstructionCategories);

  // ===========================================================================
  // CLIENTS
  // ===========================================================================
  Future<List<ClientModel>> getClients({bool includeArchived = false}) async {
    if (_client != null) {
      try {
        var query = _client!.from('clients').select('*, projects(id, agreed_construction_cost)');
        if (!includeArchived) {
          query = query.eq('is_archived', false);
        }
        final data = await query.order('name');
        DebugLogger.logFetch('clients', data, queryInfo: 'includeArchived: $includeArchived');

        if (data.isNotEmpty) {
          return (data as List).map((row) => ClientModel.fromJson(row)).toList();
        }
      } catch (e, st) {
        DebugLogger.logError('getClients Supabase query failed, falling back', e, st);
      }
    }

    DebugLogger.logFetch('clients (fallback/cached)', _fallbackClients);
    return _fallbackClients.where((c) => includeArchived || !c.isArchived).toList();
  }

  Future<void> addClient(ClientModel client) async {
    final payload = client.toJson();
    DebugLogger.logSend('clients', 'INSERT', payload);

    if (_client != null) {
      try {
        await _client!.from('clients').insert(payload);
        return;
      } catch (e, st) {
        DebugLogger.logError('addClient Supabase insert failed', e, st);
      }
    }
    _fallbackClients.insert(0, client);
  }

  Future<void> updateClient(ClientModel client) async {
    final payload = client.toJson();
    DebugLogger.logSend('clients', 'UPDATE', payload);

    if (_client != null) {
      try {
        await _client!.from('clients').update(payload).eq('id', client.id);
        return;
      } catch (e, st) {
        DebugLogger.logError('updateClient Supabase update failed', e, st);
      }
    }
    final index = _fallbackClients.indexWhere((c) => c.id == client.id);
    if (index != -1) {
      _fallbackClients[index] = client;
    }
  }

  Future<void> archiveClient(String id, bool archive) async {
    DebugLogger.logSend('clients', 'ARCHIVE', {'id': id, 'is_archived': archive});
    if (_client != null) {
      try {
        await _client!.from('clients').update({'is_archived': archive}).eq('id', id);
        return;
      } catch (e, st) {
        DebugLogger.logError('archiveClient failed', e, st);
      }
    }
    final index = _fallbackClients.indexWhere((c) => c.id == id);
    if (index != -1) {
      _fallbackClients[index] = _fallbackClients[index].copyWith(isArchived: archive);
    }
  }

  // ===========================================================================
  // PROJECTS
  // ===========================================================================
  Future<List<ProjectModel>> getProjects({String? supervisorId, bool includeArchived = false}) async {
    if (_client != null) {
      try {
        var query = _client!.from('projects').select('''
          *,
          clients(id, name),
          project_supervisors(supervisor_id, profiles(full_name))
        ''');

        if (!includeArchived) {
          query = query.eq('is_archived', false);
        }

        final data = await query.order('created_at', ascending: false);
        DebugLogger.logFetch('projects', data, queryInfo: 'supervisorId: $supervisorId');

        if (data.isNotEmpty) {
          var list = (data as List).map((row) => ProjectModel.fromJson(row)).toList();
          if (supervisorId != null && supervisorId.isNotEmpty) {
            list = list.where((p) => p.assignedSupervisorIds.contains(supervisorId)).toList();
          }
          return list;
        }
      } catch (e, st) {
        DebugLogger.logError('getProjects Supabase query failed, falling back', e, st);
      }
    }

    DebugLogger.logFetch('projects (fallback/cached)', _fallbackProjects);
    var list = _fallbackProjects.where((p) => includeArchived || !p.isArchived).toList();
    if (supervisorId != null && supervisorId.isNotEmpty) {
      list = list.where((p) => p.assignedSupervisorIds.contains(supervisorId)).toList();
    }
    return list;
  }

  Future<void> addProject(ProjectModel project, List<String> supervisorIds) async {
    final payload = project.toJson();
    DebugLogger.logSend('projects', 'INSERT', payload);

    if (_client != null) {
      try {
        final inserted = await _client!.from('projects').insert(payload).select().single();
        final projectId = inserted['id'] as String;

        if (supervisorIds.isNotEmpty) {
          final supRows = supervisorIds.map((sid) => {
            'project_id': projectId,
            'supervisor_id': sid,
          }).toList();
          DebugLogger.logSend('project_supervisors', 'INSERT BATCH', supRows);
          await _client!.from('project_supervisors').insert(supRows);
        }
        return;
      } catch (e, st) {
        DebugLogger.logError('addProject failed', e, st);
      }
    }

    final newProject = project.copyWith(assignedSupervisorIds: supervisorIds);
    _fallbackProjects.insert(0, newProject);
  }

  Future<void> updateProject(ProjectModel project, List<String> supervisorIds) async {
    final payload = project.toJson();
    DebugLogger.logSend('projects', 'UPDATE', payload);

    if (_client != null) {
      try {
        await _client!.from('projects').update(payload).eq('id', project.id);
        await _client!.from('project_supervisors').delete().eq('project_id', project.id);
        if (supervisorIds.isNotEmpty) {
          final supRows = supervisorIds.map((sid) => {
            'project_id': project.id,
            'supervisor_id': sid,
          }).toList();
          await _client!.from('project_supervisors').insert(supRows);
        }
        return;
      } catch (e, st) {
        DebugLogger.logError('updateProject failed', e, st);
      }
    }

    final index = _fallbackProjects.indexWhere((p) => p.id == project.id);
    if (index != -1) {
      _fallbackProjects[index] = project.copyWith(assignedSupervisorIds: supervisorIds);
    }
  }

  Future<void> archiveProject(String id, bool archive) async {
    DebugLogger.logSend('projects', 'ARCHIVE', {'id': id, 'is_archived': archive});
    if (_client != null) {
      try {
        await _client!.from('projects').update({'is_archived': archive}).eq('id', id);
        return;
      } catch (e, st) {
        DebugLogger.logError('archiveProject failed', e, st);
      }
    }
    final index = _fallbackProjects.indexWhere((p) => p.id == id);
    if (index != -1) {
      _fallbackProjects[index] = _fallbackProjects[index].copyWith(isArchived: archive);
    }
  }

  // ===========================================================================
  // SUPERVISORS
  // ===========================================================================
  Future<List<ProfileModel>> getSupervisors() async {
    if (_client != null) {
      try {
        final data = await _client!
            .from('profiles')
            .select()
            .eq('role', 'supervisor')
            .order('full_name');
        DebugLogger.logFetch('profiles (supervisors)', data);
        if (data.isNotEmpty) {
          return (data as List).map((row) => ProfileModel.fromJson(row)).toList();
        }
      } catch (e, st) {
        DebugLogger.logError('getSupervisors Supabase query failed', e, st);
      }
    }
    DebugLogger.logFetch('profiles (fallback supervisors)', _fallbackProfiles);
    return _fallbackProfiles.where((p) => p.role == 'supervisor').toList();
  }

  Future<void> addSupervisor(ProfileModel supervisor) async {
    final payload = supervisor.toJson();
    DebugLogger.logSend('profiles', 'INSERT SUPERVISOR', payload);
    if (_client != null) {
      try {
        await _client!.from('profiles').insert(payload);
        return;
      } catch (e, st) {
        DebugLogger.logError('addSupervisor Supabase insert failed', e, st);
      }
    }
    _fallbackProfiles.add(supervisor);
  }

  Future<void> updateSupervisor(ProfileModel supervisor) async {
    final payload = supervisor.toJson();
    DebugLogger.logSend('profiles', 'UPDATE SUPERVISOR', payload);
    if (_client != null) {
      try {
        await _client!.from('profiles').update(payload).eq('id', supervisor.id);
        return;
      } catch (e, st) {
        DebugLogger.logError('updateSupervisor Supabase update failed', e, st);
      }
    }
    final index = _fallbackProfiles.indexWhere((p) => p.id == supervisor.id);
    if (index != -1) {
      _fallbackProfiles[index] = supervisor;
    }
  }

  // ===========================================================================
  // CLIENT PAYMENTS
  // ===========================================================================
  Future<List<ClientPaymentModel>> getClientPayments({String? clientId, String? projectId}) async {
    if (_client != null) {
      try {
        var query = _client!.from('client_payments').select('''
          *,
          clients(id, name),
          projects(id, name)
        ''');

        if (clientId != null && clientId.isNotEmpty) {
          query = query.eq('client_id', clientId);
        }
        if (projectId != null && projectId.isNotEmpty) {
          query = query.eq('project_id', projectId);
        }

        final data = await query.order('payment_date', ascending: false);
        DebugLogger.logFetch('client_payments', data, queryInfo: 'clientId: $clientId, projectId: $projectId');
        if (data.isNotEmpty) {
          return (data as List).map((row) => ClientPaymentModel.fromJson(row)).toList();
        }
      } catch (e, st) {
        DebugLogger.logError('getClientPayments Supabase query failed', e, st);
      }
    }

    DebugLogger.logFetch('client_payments (fallback)', _fallbackPayments);
    var list = _fallbackPayments;
    if (clientId != null && clientId.isNotEmpty) {
      list = list.where((cp) => cp.clientId == clientId).toList();
    }
    if (projectId != null && projectId.isNotEmpty) {
      list = list.where((cp) => cp.projectId == projectId).toList();
    }
    return list;
  }

  Future<void> addClientPayment(ClientPaymentModel payment) async {
    final payload = payment.toJson();
    DebugLogger.logSend('client_payments', 'INSERT', payload);
    if (_client != null) {
      try {
        await _client!.from('client_payments').insert(payload);
        return;
      } catch (e, st) {
        DebugLogger.logError('addClientPayment failed', e, st);
      }
    }
    _fallbackPayments.insert(0, payment);
  }

  // ===========================================================================
  // COMPANY TRANSACTIONS (Accounts)
  // ===========================================================================
  Future<List<CompanyTransactionModel>> getCompanyTransactions() async {
    if (_client != null) {
      try {
        final data = await _client!
            .from('company_transactions')
            .select()
            .order('transaction_date', ascending: false);
        DebugLogger.logFetch('company_transactions', data);
        if (data.isNotEmpty) {
          return (data as List).map((row) => CompanyTransactionModel.fromJson(row)).toList();
        }
      } catch (e, st) {
        DebugLogger.logError('getCompanyTransactions Supabase query failed', e, st);
      }
    }
    DebugLogger.logFetch('company_transactions (fallback)', _fallbackTransactions);
    return _fallbackTransactions;
  }

  Future<void> addCompanyTransaction(CompanyTransactionModel transaction) async {
    final payload = transaction.toJson();
    DebugLogger.logSend('company_transactions', 'INSERT', payload);
    if (_client != null) {
      try {
        await _client!.from('company_transactions').insert(payload);
        return;
      } catch (e, st) {
        DebugLogger.logError('addCompanyTransaction failed', e, st);
      }
    }
    _fallbackTransactions.insert(0, transaction);
  }

  // ===========================================================================
  // SUPERVISOR FUND TRANSFERS (Treasury advance)
  // ===========================================================================
  Future<List<FundTransferModel>> getSupervisorFundTransfers({String? supervisorId}) async {
    if (_client != null) {
      try {
        var query = _client!.from('supervisor_fund_transfers').select('*, profiles(full_name)');
        if (supervisorId != null && supervisorId.isNotEmpty) {
          query = query.eq('supervisor_id', supervisorId);
        }
        final data = await query.order('transfer_date', ascending: false);
        DebugLogger.logFetch('supervisor_fund_transfers', data, queryInfo: 'supervisorId: $supervisorId');
        if (data.isNotEmpty) {
          return (data as List).map((row) => FundTransferModel.fromJson(row)).toList();
        }
      } catch (e, st) {
        DebugLogger.logError('getSupervisorFundTransfers query failed', e, st);
      }
    }
    DebugLogger.logFetch('supervisor_fund_transfers (fallback)', _fallbackTransfers);
    var list = _fallbackTransfers;
    if (supervisorId != null && supervisorId.isNotEmpty) {
      list = list.where((t) => t.supervisorId == supervisorId).toList();
    }
    return list;
  }

  Future<void> addSupervisorFundTransfer(FundTransferModel transfer) async {
    final payload = transfer.toJson();
    DebugLogger.logSend('supervisor_fund_transfers', 'INSERT', payload);
    if (_client != null) {
      try {
        await _client!.from('supervisor_fund_transfers').insert(payload);
        return;
      } catch (e, st) {
        DebugLogger.logError('addSupervisorFundTransfer failed', e, st);
      }
    }
    _fallbackTransfers.insert(0, transfer);
  }

  // ===========================================================================
  // SUPERVISOR EXPENSES & PURCHASES
  // ===========================================================================
  Future<List<SupervisorExpenseModel>> getSupervisorExpenses({
    String? supervisorId,
    String? projectId,
    String? clientId,
    String? category,
  }) async {
    if (_client != null) {
      try {
        var query = _client!.from('supervisor_expenses').select('''
          *,
          profiles(full_name),
          clients(name),
          projects(name)
        ''');

        if (supervisorId != null && supervisorId.isNotEmpty) {
          query = query.eq('supervisor_id', supervisorId);
        }
        if (projectId != null && projectId.isNotEmpty) {
          query = query.eq('project_id', projectId);
        }
        if (clientId != null && clientId.isNotEmpty) {
          query = query.eq('client_id', clientId);
        }
        if (category != null && category.isNotEmpty) {
          query = query.eq('category', category);
        }

        final data = await query.order('expense_date', ascending: false);
        DebugLogger.logFetch('supervisor_expenses', data);
        if (data.isNotEmpty) {
          return (data as List).map((row) => SupervisorExpenseModel.fromJson(row)).toList();
        }
      } catch (e, st) {
        DebugLogger.logError('getSupervisorExpenses query failed', e, st);
      }
    }

    DebugLogger.logFetch('supervisor_expenses (fallback)', _fallbackExpenses);
    var list = _fallbackExpenses;
    if (supervisorId != null && supervisorId.isNotEmpty) {
      list = list.where((e) => e.supervisorId == supervisorId).toList();
    }
    if (projectId != null && projectId.isNotEmpty) {
      list = list.where((e) => e.projectId == projectId).toList();
    }
    if (clientId != null && clientId.isNotEmpty) {
      list = list.where((e) => e.clientId == clientId).toList();
    }
    if (category != null && category.isNotEmpty) {
      list = list.where((e) => e.category == category).toList();
    }
    return list;
  }

  Future<void> addSupervisorExpense(SupervisorExpenseModel expense) async {
    final payload = expense.toJson();
    DebugLogger.logSend('supervisor_expenses', 'INSERT', payload);
    if (_client != null) {
      try {
        await _client!.from('supervisor_expenses').insert(payload);
        return;
      } catch (e, st) {
        DebugLogger.logError('addSupervisorExpense failed', e, st);
      }
    }
    _fallbackExpenses.insert(0, expense);
  }

  Future<void> updateExpenseStatus(String id, String status, {String? flagReason}) async {
    DebugLogger.logSend('supervisor_expenses', 'STATUS UPDATE', {'id': id, 'status': status, 'flag_reason': flagReason});
    if (_client != null) {
      try {
        await _client!.from('supervisor_expenses').update({
          'status': status,
          'flag_reason': flagReason,
          'updated_at': DateTime.now().toIso8601String(),
        }).eq('id', id);
        return;
      } catch (e, st) {
        DebugLogger.logError('updateExpenseStatus failed', e, st);
      }
    }
    final index = _fallbackExpenses.indexWhere((e) => e.id == id);
    if (index != -1) {
      final old = _fallbackExpenses[index];
      _fallbackExpenses[index] = SupervisorExpenseModel(
        id: old.id,
        supervisorId: old.supervisorId,
        supervisorName: old.supervisorName,
        clientId: old.clientId,
        clientName: old.clientName,
        projectId: old.projectId,
        projectName: old.projectName,
        expenseDate: old.expenseDate,
        category: old.category,
        itemName: old.itemName,
        quantity: old.quantity,
        unit: old.unit,
        unitPrice: old.unitPrice,
        totalAmount: old.totalAmount,
        supplierName: old.supplierName,
        receiptUrl: old.receiptUrl,
        notes: old.notes,
        status: status,
        flagReason: flagReason,
        createdAt: old.createdAt,
        updatedAt: DateTime.now(),
      );
    }
  }

  // ===========================================================================
  // SUPERVISOR FUND RETURNS & ADJUSTMENTS
  // ===========================================================================
  Future<List<FundReturnModel>> getSupervisorFundReturns({String? supervisorId}) async {
    if (_client != null) {
      try {
        var query = _client!.from('supervisor_fund_returns').select('*, profiles(full_name)');
        if (supervisorId != null && supervisorId.isNotEmpty) {
          query = query.eq('supervisor_id', supervisorId);
        }
        final data = await query.order('return_date', ascending: false);
        DebugLogger.logFetch('supervisor_fund_returns', data);
        if (data.isNotEmpty) {
          return (data as List).map((row) => FundReturnModel.fromJson(row)).toList();
        }
      } catch (e, st) {
        DebugLogger.logError('getSupervisorFundReturns failed', e, st);
      }
    }
    DebugLogger.logFetch('supervisor_fund_returns (fallback)', _fallbackReturns);
    return _fallbackReturns;
  }

  Future<void> addSupervisorFundReturn(FundReturnModel fundReturn) async {
    final payload = fundReturn.toJson();
    DebugLogger.logSend('supervisor_fund_returns', 'INSERT', payload);
    if (_client != null) {
      try {
        await _client!.from('supervisor_fund_returns').insert(payload);
        return;
      } catch (e, st) {
        DebugLogger.logError('addSupervisorFundReturn failed', e, st);
      }
    }
    _fallbackReturns.insert(0, fundReturn);
  }

  Future<List<FundAdjustmentModel>> getSupervisorFundAdjustments({String? supervisorId}) async {
    if (_client != null) {
      try {
        var query = _client!.from('supervisor_fund_adjustments').select('*, profiles(full_name)');
        if (supervisorId != null && supervisorId.isNotEmpty) {
          query = query.eq('supervisor_id', supervisorId);
        }
        final data = await query.order('adjustment_date', ascending: false);
        DebugLogger.logFetch('supervisor_fund_adjustments', data);
        if (data.isNotEmpty) {
          return (data as List).map((row) => FundAdjustmentModel.fromJson(row)).toList();
        }
      } catch (e, st) {
        DebugLogger.logError('getSupervisorFundAdjustments failed', e, st);
      }
    }
    DebugLogger.logFetch('supervisor_fund_adjustments (fallback)', _fallbackAdjustments);
    return _fallbackAdjustments;
  }

  Future<void> addSupervisorFundAdjustment(FundAdjustmentModel adjustment) async {
    final payload = adjustment.toJson();
    DebugLogger.logSend('supervisor_fund_adjustments', 'INSERT', payload);
    if (_client != null) {
      try {
        await _client!.from('supervisor_fund_adjustments').insert(payload);
        return;
      } catch (e, st) {
        DebugLogger.logError('addSupervisorFundAdjustment failed', e, st);
      }
    }
    _fallbackAdjustments.insert(0, adjustment);
  }

  // ===========================================================================
  // SUPERVISOR FUND SUMMARY CALCULATION
  // Formula: Balance = Transfers - Expenses - Cash Returned + Adjustments
  // ===========================================================================
  Future<List<SupervisorFundSummaryModel>> getSupervisorFundSummaries() async {
    final supervisors = await getSupervisors();
    final transfers = await getSupervisorFundTransfers();
    final expenses = await getSupervisorExpenses();
    final returns = await getSupervisorFundReturns();
    final adjustments = await getSupervisorFundAdjustments();

    final List<SupervisorFundSummaryModel> summaries = [];

    for (final sup in supervisors) {
      final supTransfers = transfers
          .where((t) => t.supervisorId == sup.id)
          .fold<double>(0.0, (sum, item) => sum + item.amount);

      final supExpenses = expenses
          .where((e) => e.supervisorId == sup.id && e.status != 'flagged')
          .fold<double>(0.0, (sum, item) => sum + item.totalAmount);

      final supReturns = returns
          .where((r) => r.supervisorId == sup.id)
          .fold<double>(0.0, (sum, item) => sum + item.amount);

      final supAdjustments = adjustments
          .where((a) => a.supervisorId == sup.id)
          .fold<double>(0.0, (sum, item) => sum + item.amount);

      summaries.add(
        SupervisorFundSummaryModel.fromData(
          supervisorId: sup.id,
          supervisorName: sup.fullName,
          employeeCode: sup.employeeCode,
          isActive: sup.isActive,
          totalTransfers: supTransfers,
          totalExpenses: supExpenses,
          totalReturns: supReturns,
          totalAdjustments: supAdjustments,
        ),
      );
    }

    DebugLogger.logFetch('supervisor_fund_summaries (computed)', summaries.map((s) => {
      'supervisor': s.supervisorName,
      'transfers': s.totalTransfers,
      'expenses': s.totalExpenses,
      'balance': s.currentBalance,
      'isNegative': s.isNegative,
    }).toList());

    return summaries;
  }

  Future<SupervisorFundSummaryModel> getSupervisorFundSummary(String supervisorId) async {
    final summaries = await getSupervisorFundSummaries();
    return summaries.firstWhere(
      (s) => s.supervisorId == supervisorId,
      orElse: () => SupervisorFundSummaryModel.fromData(
        supervisorId: supervisorId,
        supervisorName: 'Supervisor',
      ),
    );
  }

  // ===========================================================================
  // PLANNING & DESIGNING COSTS (Isolated from Construction Profit)
  // ===========================================================================
  Future<List<PlanningDesignCostModel>> getPlanningDesignCosts({String? projectId}) async {
    if (_client != null) {
      try {
        var query = _client!.from('planning_design_costs').select('''
          *,
          clients(name),
          projects(name)
        ''');

        if (projectId != null && projectId.isNotEmpty) {
          query = query.eq('project_id', projectId);
        }

        final data = await query.order('cost_date', ascending: false);
        DebugLogger.logFetch('planning_design_costs', data);
        if (data.isNotEmpty) {
          return (data as List).map((row) => PlanningDesignCostModel.fromJson(row)).toList();
        }
      } catch (e, st) {
        DebugLogger.logError('getPlanningDesignCosts query failed', e, st);
      }
    }

    DebugLogger.logFetch('planning_design_costs (fallback)', _fallbackPlanningCosts);
    var list = _fallbackPlanningCosts;
    if (projectId != null && projectId.isNotEmpty) {
      list = list.where((p) => p.projectId == projectId).toList();
    }
    return list;
  }

  Future<void> addPlanningDesignCost(PlanningDesignCostModel cost) async {
    final payload = cost.toJson();
    DebugLogger.logSend('planning_design_costs', 'INSERT', payload);
    if (_client != null) {
      try {
        await _client!.from('planning_design_costs').insert(payload);
        return;
      } catch (e, st) {
        DebugLogger.logError('addPlanningDesignCost failed', e, st);
      }
    }
    _fallbackPlanningCosts.insert(0, cost);
  }

  // ===========================================================================
  // DASHBOARD METRICS CALCULATION (Live Real Data)
  // ===========================================================================
  Future<DashboardStatsModel> getDashboardStats() async {
    final clients = await getClients();
    final projects = await getProjects();
    final payments = await getClientPayments();
    final expenses = await getSupervisorExpenses();
    final transfers = await getSupervisorFundTransfers();
    final transactions = await getCompanyTransactions();
    final planningCosts = await getPlanningDesignCosts();
    final fundSummaries = await getSupervisorFundSummaries();

    final activeProjects = projects.where((p) => p.status == 'in_progress').length;
    final totalConstructionCost = projects.fold<double>(
      0.0,
      (sum, p) => sum + p.agreedConstructionCost,
    );

    final totalPaymentsReceived = payments.fold<double>(
      0.0,
      (sum, p) => sum + p.amount,
    );

    final totalCompanyIncome = totalPaymentsReceived + transactions
        .where((t) => t.isIncome)
        .fold<double>(0.0, (sum, t) => sum + t.amount);

    final totalCompanyExpenses = transactions
        .where((t) => t.isExpense)
        .fold<double>(0.0, (sum, t) => sum + t.amount);

    final totalFundsIssued = transfers.fold<double>(
      0.0,
      (sum, t) => sum + t.amount,
    );

    final totalOutstandingSupervisorFunds = fundSummaries.fold<double>(
      0.0,
      (sum, s) => sum + s.currentBalance,
    );

    final totalPlanningCosts = planningCosts.fold<double>(
      0.0,
      (sum, c) => sum + c.amount,
    );

    // Target profit is 15% of agreed construction cost ONLY
    final estimatedProfit = totalConstructionCost * 0.15;

    // Available company cash balance = Income - Expenses - Funds with Supervisors
    final cashBalance = totalCompanyIncome - totalCompanyExpenses - totalFundsIssued;

    // Project-wise expense summary
    final List<ProjectExpenseSummaryItem> projectSummaries = [];
    for (final prj in projects) {
      final prjExpenses = expenses
          .where((e) => e.projectId == prj.id && e.status != 'flagged')
          .fold<double>(0.0, (sum, e) => sum + e.totalAmount);

      projectSummaries.add(
        ProjectExpenseSummaryItem(
          projectId: prj.id,
          projectName: prj.name,
          clientName: prj.clientName ?? 'Client',
          agreedCost: prj.agreedConstructionCost,
          totalSpent: prjExpenses,
          budgetBalance: prj.agreedConstructionCost - prjExpenses,
          targetProfit: prj.agreedConstructionCost * 0.15,
        ),
      );
    }

    final stats = DashboardStatsModel(
      totalClients: clients.length,
      activeProjects: activeProjects,
      totalConstructionCost: totalConstructionCost,
      totalClientPaymentsReceived: totalPaymentsReceived,
      totalCompanyIncome: totalCompanyIncome,
      totalCompanyExpenses: totalCompanyExpenses,
      availableCompanyCashBalance: cashBalance,
      fundsIssuedToSupervisors: totalFundsIssued,
      outstandingSupervisorFundBalances: totalOutstandingSupervisorFunds,
      totalPlanningAndDesigningCosts: totalPlanningCosts,
      estimatedConstructionProfit: estimatedProfit,
      recentTransactions: transactions.take(5).toList(),
      recentPurchases: expenses.take(5).toList(),
      projectExpenseSummaries: projectSummaries,
    );

    DebugLogger.logFetch('dashboard_stats (computed metrics)', {
      'totalClients': stats.totalClients,
      'activeProjects': stats.activeProjects,
      'totalConstructionCost': stats.totalConstructionCost,
      'totalClientPayments': stats.totalClientPaymentsReceived,
      'companyCashBalance': stats.availableCompanyCashBalance,
      'fundsIssuedToSupervisors': stats.fundsIssuedToSupervisors,
      'outstandingSupervisorFunds': stats.outstandingSupervisorFundBalances,
      'targetProfit15Percent': stats.estimatedConstructionProfit,
    });

    return stats;
  }
}

import 'package:flutter/material.dart';
import '../../core/utils/solar_calculator.dart';
import '../../domain/entities/customer.dart';
import '../../domain/entities/master_data.dart';
import '../../domain/entities/quotation.dart';
import '../../domain/repositories/master_data_repository.dart';
import '../../domain/repositories/quotation_repository.dart';
import 'package:uuid/uuid.dart';

enum QuotationStatus { initial, loading, calculated, saved, error }

class QuotationProvider extends ChangeNotifier {
  final MasterDataRepository masterDataRepository;
  final QuotationRepository quotationRepository;

  // Master Data
  List<SolarPanel> _panels = [];
  List<Inverter> _inverters = [];
  
  // Saved Quotations
  List<Quotation> _quotations = [];
  
  // Selected Customer
  Customer? _selectedCustomer;
  
  // Selection State
  SolarPanel? _selectedPanel;
  Inverter? _selectedInverter;
  double _monthlyBill = 0;
  double _recommendedSystemSize = 0;
  double _manualSystemSize = 0; // If user overrides
  
  // Additional Costs
  double _installationCost = 0;
  double _additionalCost = 0;
  bool _useCustomInstallation = false;
  
  // Calculation Result
  CalculationResult? _calculationResult;
  
  // Current Step in Flow
  int _currentStep = 0;
  
  // Status
  QuotationStatus _status = QuotationStatus.initial;
  String? _error;

  QuotationProvider({
    required this.masterDataRepository,
    required this.quotationRepository,
  });

  // Getters
  List<SolarPanel> get panels => _panels;
  List<Inverter> get inverters => _inverters;
  List<Quotation> get quotations => _quotations;
  List<Quotation> get recentQuotations => _quotations.take(5).toList();
  int get quotationCount => _quotations.length;
  List<Inverter> get compatibleInverters => _getCompatibleInverters();
  Customer? get selectedCustomer => _selectedCustomer;
  SolarPanel? get selectedPanel => _selectedPanel;
  Inverter? get selectedInverter => _selectedInverter;
  double get monthlyBill => _monthlyBill;
  double get recommendedSystemSize => _recommendedSystemSize;
  double get systemSize => _manualSystemSize > 0 ? _manualSystemSize : _recommendedSystemSize;
  double get installationCost => _installationCost;
  double get additionalCost => _additionalCost;
  bool get useCustomInstallation => _useCustomInstallation;
  CalculationResult? get calculationResult => _calculationResult;
  int get currentStep => _currentStep;
  QuotationStatus get status => _status;
  String? get error => _error;
  
  /// Returns the number of panels needed for current system size
  int get panelQuantity {
    if (_selectedPanel == null || systemSize <= 0) return 0;
    return SolarCalculator.calculatePanelQuantity(systemSize, _selectedPanel!.wattage);
  }
  
  /// Returns total panel cost based on quantity and price per watt
  double get totalPanelCost {
    if (_selectedPanel == null) return 0;
    return panelQuantity * _selectedPanel!.wattage * _selectedPanel!.pricePerWatt;
  }

  /// Filters inverters compatible with current system size
  List<Inverter> _getCompatibleInverters() {
    if (systemSize <= 0) return _inverters;
    // Filter inverters with capacity >= system size (with 10% tolerance)
    return _inverters.where((inv) => inv.capacityKw >= systemSize * 0.9).toList();
  }

  /// Reset provider state for new quotation
  void reset() {
    _selectedCustomer = null;
    _selectedPanel = null;
    _selectedInverter = null;
    _monthlyBill = 0;
    _recommendedSystemSize = 0;
    _manualSystemSize = 0;
    _installationCost = 0;
    _additionalCost = 0;
    _useCustomInstallation = false;
    _calculationResult = null;
    _currentStep = 0;
    _status = QuotationStatus.initial;
    _error = null;
    notifyListeners();
  }

  /// Set current step in flow
  void setStep(int step) {
    _currentStep = step;
    notifyListeners();
  }

  /// Go to next step
  void nextStep() {
    if (_currentStep < 4) {
      _currentStep++;
      notifyListeners();
    }
  }

  /// Go to previous step
  void previousStep() {
    if (_currentStep > 0) {
      _currentStep--;
      notifyListeners();
    }
  }

  /// Set selected customer
  void setCustomer(Customer customer) {
    _selectedCustomer = customer;
    notifyListeners();
  }

  // Initialize Master Data
  Future<void> loadMasterData() async {
    _status = QuotationStatus.loading;
    notifyListeners();

    final panelsResult = await masterDataRepository.getSolarPanels();
    final invertersResult = await masterDataRepository.getInverters();

    panelsResult.fold(
      (failure) => _error = failure.message,
      (data) => _panels = data,
    );

    invertersResult.fold(
      (failure) => _error = failure.message,
      (data) => _inverters = data,
    );
    
    // Auto-select first options if available
    if (_panels.isNotEmpty) _selectedPanel = _panels.first;
    if (_inverters.isNotEmpty) _selectedInverter = _inverters.first;

    _status = QuotationStatus.initial;
    notifyListeners();
  }
  
  // Load all quotations for a user
  Future<void> loadQuotations(String userId) async {
    _status = QuotationStatus.loading;
    notifyListeners();
    
    final result = await quotationRepository.getAllQuotationsForUser(userId);
    
    result.fold(
      (failure) {
        _error = failure.message;
        _quotations = [];
      },
      (data) {
        _quotations = data;
      },
    );
    
    _status = QuotationStatus.initial;
    notifyListeners();
  }

  // Step 1: Calculate Recommended Size based on Bill
  void calculateSystemSize(double billAmount) {
    _monthlyBill = billAmount;
    _recommendedSystemSize = SolarCalculator.calculateRecommendedSystemSize(billAmount);
    // Reset manual override and recalculate
    _manualSystemSize = 0;
    _updateInverterSelection();
    notifyListeners();
  }
  
  void updateSystemSize(double size) {
    _manualSystemSize = size;
    _updateInverterSelection();
    notifyListeners();
  }

  /// Update inverter selection based on system size
  void _updateInverterSelection() {
    final compatible = _getCompatibleInverters();
    // If current selection is not compatible, select first compatible one
    if (_selectedInverter != null && 
        !compatible.any((inv) => inv.id == _selectedInverter!.id)) {
      _selectedInverter = compatible.isNotEmpty ? compatible.first : null;
    } else if (_selectedInverter == null && compatible.isNotEmpty) {
      _selectedInverter = compatible.first;
    }
  }

  void selectPanel(SolarPanel panel) {
    _selectedPanel = panel;
    calculateFinancials();
  }

  void selectInverter(Inverter inverter) {
    _selectedInverter = inverter;
    calculateFinancials();
  }

  void updateInstallationCost(double cost, {bool useCustom = true}) {
    _installationCost = cost;
    _useCustomInstallation = useCustom;
    calculateFinancials();
  }

  void updateAdditionalCost(double cost) {
    _additionalCost = cost;
    calculateFinancials();
  }

  // Step 2: Calculate Financials
  void calculateFinancials() {
    if (_selectedPanel == null || _selectedInverter == null) return;
    
    final size = systemSize;
    if (size <= 0) return;

    _calculationResult = SolarCalculator.calculateFinancials(
      systemSizeKw: size,
      panelPrice: totalPanelCost,
      inverterPrice: _selectedInverter!.price,
      installationCost: _useCustomInstallation ? _installationCost : null,
      additionalCost: _additionalCost,
    );
    
    // Update installation cost from calculation if not custom
    if (!_useCustomInstallation) {
      _installationCost = _calculationResult!.installationCost;
    }
    
    _status = QuotationStatus.calculated;
    notifyListeners();
  }

  // Step 3: Save Quotation
  Future<bool> saveQuotation(String customerId, {String customerName = ''}) async {
    if (_calculationResult == null || _selectedPanel == null || _selectedInverter == null) {
      _error = "Incomplete quotation data";
      notifyListeners();
      return false;
    }

    _status = QuotationStatus.loading;
    notifyListeners();

    final quotation = Quotation(
      id: const Uuid().v4(),
      customerId: customerId,
      customerName: customerName.isNotEmpty 
          ? customerName 
          : (_selectedCustomer?.name ?? ''),
      monthlyBillAmount: _monthlyBill,
      systemSizeKw: systemSize,
      panelId: _selectedPanel!.id,
      panelName: _selectedPanel!.name,
      panelWattage: _selectedPanel!.wattage,
      panelQuantity: panelQuantity,
      panelUnitPrice: _selectedPanel!.pricePerWatt * _selectedPanel!.wattage,
      panelPrice: totalPanelCost,
      inverterId: _selectedInverter!.id,
      inverterName: _selectedInverter!.name,
      inverterCapacityKw: _selectedInverter!.capacityKw,
      inverterPrice: _selectedInverter!.price,
      installationCost: _calculationResult!.installationCost,
      additionalCost: _additionalCost,
      totalCost: _calculationResult!.totalCost,
      subsidyAmount: _calculationResult!.subsidyAmount,
      netCost: _calculationResult!.netCost,
      monthlySavings: _calculationResult!.monthlySavings,
      yearlySavings: _calculationResult!.yearlySavings,
      roiYears: _calculationResult!.roiYears,
      dailyGeneration: _calculationResult!.dailyGeneration,
      status: 'draft',
      createdAt: DateTime.now(),
    );

    final result = await quotationRepository.createQuotation(quotation);

    return result.fold(
      (failure) {
        _status = QuotationStatus.error;
        _error = failure.message;
        notifyListeners();
        return false;
      },
      (id) {
        _status = QuotationStatus.saved;
        notifyListeners();
        return true;
      },
    );
  }
}

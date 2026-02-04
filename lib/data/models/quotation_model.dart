import '../../domain/entities/quotation.dart';

class QuotationModel extends Quotation {
  const QuotationModel({
    required super.id,
    required super.customerId,
    super.customerName,
    required super.monthlyBillAmount,
    required super.systemSizeKw,
    required super.panelId,
    required super.panelName,
    super.panelWattage,
    super.panelQuantity,
    super.panelUnitPrice,
    required super.panelPrice,
    required super.inverterId,
    required super.inverterName,
    super.inverterCapacityKw,
    required super.inverterPrice,
    super.installationCost,
    super.additionalCost,
    required super.totalCost,
    required super.subsidyAmount,
    required super.netCost,
    required super.monthlySavings,
    super.yearlySavings,
    required super.roiYears,
    super.dailyGeneration,
    super.status,
    required super.createdAt,
    super.updatedAt,
  });

  factory QuotationModel.fromJson(Map<String, dynamic> json) {
    return QuotationModel(
      id: json['id'] as String,
      customerId: (json['customer_id'] ?? json['customerId']) as String,
      customerName: (json['customer_name'] ?? json['customerName'] ?? '') as String,
      monthlyBillAmount: (json['monthly_bill'] ?? json['monthlyBillAmount'] as num).toDouble(),
      systemSizeKw: (json['recommended_system_size'] ?? json['systemSizeKw'] as num).toDouble(),
      
      panelId: (json['panel_id'] ?? json['panelId']) as String,
      panelName: json['panel_brand'] != null 
          ? '${json['panel_brand']} ${json['panel_model'] ?? ''}' 
          : (json['panelName'] ?? 'Unknown Panel') as String,
      panelWattage: (json['panel_wattage'] ?? json['panelWattage'] ?? 0) as int,
      panelQuantity: (json['panel_quantity'] ?? json['panelQuantity'] ?? 0) as int,
      panelUnitPrice: (json['panel_unit_price'] ?? json['panelUnitPrice'] ?? 0 as num).toDouble(),
      panelPrice: (json['panel_cost'] ?? json['panelPrice'] as num).toDouble(),
      
      inverterId: (json['inverter_id'] ?? json['inverterId']) as String,
      inverterName: json['inverter_brand'] != null
          ? '${json['inverter_brand']} ${json['inverter_model'] ?? ''}'
          : (json['inverterName'] ?? 'Unknown Inverter') as String,
      inverterCapacityKw: (json['inverter_capacity'] ?? json['inverterCapacityKw'] ?? 0 as num).toDouble(),
      inverterPrice: (json['inverter_cost'] ?? json['inverterPrice'] as num).toDouble(),
      
      installationCost: (json['installation_cost'] ?? json['installationCost'] ?? 0 as num).toDouble(),
      additionalCost: (json['other_costs'] ?? json['additionalCost'] ?? 0 as num).toDouble(),
      
      totalCost: (json['total_system_cost'] ?? json['totalCost'] as num).toDouble(),
      subsidyAmount: (json['subsidy_amount'] ?? json['subsidyAmount'] as num).toDouble(),
      netCost: (json['final_payable_amount'] ?? json['netCost'] as num).toDouble(),
      monthlySavings: (json['monthly_savings'] ?? json['monthlySavings'] as num).toDouble(),
      yearlySavings: (json['yearly_savings'] ?? json['yearlySavings'] ?? 0 as num).toDouble(),
      roiYears: (json['payback_period_years'] ?? json['roiYears'] as num).toDouble(),
      dailyGeneration: (json['daily_generation_expected'] ?? json['dailyGeneration'] ?? 0 as num).toDouble(),
      
      status: (json['status'] ?? 'draft') as String,
      createdAt: json['created_at'] is int
          ? DateTime.fromMillisecondsSinceEpoch(json['created_at'] as int)
          : DateTime.parse((json['createdAt'] ?? DateTime.now().toIso8601String()) as String),
      updatedAt: json['updated_at'] != null
          ? (json['updated_at'] is int
              ? DateTime.fromMillisecondsSinceEpoch(json['updated_at'] as int)
              : DateTime.parse(json['updated_at'] as String))
          : null,
    );
  }

  factory QuotationModel.fromEntity(Quotation quotation) {
    return QuotationModel(
      id: quotation.id,
      customerId: quotation.customerId,
      customerName: quotation.customerName,
      monthlyBillAmount: quotation.monthlyBillAmount,
      systemSizeKw: quotation.systemSizeKw,
      panelId: quotation.panelId,
      panelName: quotation.panelName,
      panelWattage: quotation.panelWattage,
      panelQuantity: quotation.panelQuantity,
      panelUnitPrice: quotation.panelUnitPrice,
      panelPrice: quotation.panelPrice,
      inverterId: quotation.inverterId,
      inverterName: quotation.inverterName,
      inverterCapacityKw: quotation.inverterCapacityKw,
      inverterPrice: quotation.inverterPrice,
      installationCost: quotation.installationCost,
      additionalCost: quotation.additionalCost,
      totalCost: quotation.totalCost,
      subsidyAmount: quotation.subsidyAmount,
      netCost: quotation.netCost,
      monthlySavings: quotation.monthlySavings,
      yearlySavings: quotation.yearlySavings,
      roiYears: quotation.roiYears,
      dailyGeneration: quotation.dailyGeneration,
      status: quotation.status,
      createdAt: quotation.createdAt,
      updatedAt: quotation.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    // Parse panel name to extract brand and model
    final panelNameParts = panelName.split(' ');
    final panelBrand = panelNameParts.isNotEmpty ? panelNameParts.first : '';
    final panelModel = panelNameParts.length > 1 ? panelNameParts.sublist(1).join(' ') : '';
    
    // Parse inverter name to extract brand and model
    final inverterNameParts = inverterName.split(' ');
    final inverterBrand = inverterNameParts.isNotEmpty ? inverterNameParts.first : '';
    final inverterModel = inverterNameParts.length > 1 ? inverterNameParts.sublist(1).join(' ') : '';
    
    return {
      'id': id,
      'user_id': 'CURRENT_USER_ID_PLACEHOLDER', // Handled in Repository
      'customer_id': customerId,
      'customer_name': customerName,
      'quotation_number': 'Q-${createdAt.millisecondsSinceEpoch}',
      'monthly_bill': monthlyBillAmount,
      'monthly_units': monthlyBillAmount / 7.5, // Approximate calculation
      'units_per_kwh': 7.5,
      'recommended_system_size': systemSizeKw,
      'daily_generation_expected': dailyGeneration,
      
      'panel_id': panelId,
      'panel_brand': panelBrand,
      'panel_model': panelModel,
      'panel_wattage': panelWattage,
      'panel_quantity': panelQuantity,
      'panel_unit_price': panelUnitPrice,
      'panel_cost': panelPrice,
      
      'inverter_id': inverterId,
      'inverter_brand': inverterBrand,
      'inverter_model': inverterModel,
      'inverter_capacity': inverterCapacityKw,
      'inverter_type': 'String',
      'inverter_unit_price': inverterPrice,
      'inverter_cost': inverterPrice,
      
      'structure_cost': 0.0,
      'installation_cost': installationCost,
      'other_costs': additionalCost,
      
      'total_system_cost': totalCost,
      'subsidy_percentage': 0.0,
      'subsidy_amount': subsidyAmount,
      'final_payable_amount': netCost,
      
      'monthly_savings': monthlySavings,
      'yearly_savings': yearlySavings,
      'payback_period_years': roiYears,
      
      'status': status,
      'created_at': createdAt.millisecondsSinceEpoch,
      'updated_at': updatedAt.millisecondsSinceEpoch,
    };
  }
}

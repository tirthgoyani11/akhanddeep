import 'package:equatable/equatable.dart';

class Quotation extends Equatable {
  final String id;
  final String customerId;
  final String customerName;
  final double monthlyBillAmount;
  final double systemSizeKw;
  
  // Selected Hardware
  final String panelId;
  final String panelName;
  final int panelWattage;
  final int panelQuantity;
  final double panelUnitPrice;
  final double panelPrice; // Total for all panels
  
  final String inverterId;
  final String inverterName;
  final double inverterCapacityKw;
  final double inverterPrice;
  
  // Installation & Additional Costs
  final double installationCost;
  final double additionalCost;
  
  // Financials
  final double totalCost;
  final double subsidyAmount;
  final double netCost;
  final double monthlySavings;
  final double yearlySavings;
  final double roiYears;
  final double dailyGeneration;
  
  // Status
  final String status; // draft, sent, accepted, rejected
  
  final DateTime createdAt;
  final DateTime updatedAt;

  const Quotation({
    required this.id,
    required this.customerId,
    this.customerName = '',
    required this.monthlyBillAmount,
    required this.systemSizeKw,
    required this.panelId,
    required this.panelName,
    this.panelWattage = 0,
    this.panelQuantity = 0,
    this.panelUnitPrice = 0,
    required this.panelPrice,
    required this.inverterId,
    required this.inverterName,
    this.inverterCapacityKw = 0,
    required this.inverterPrice,
    this.installationCost = 0,
    this.additionalCost = 0,
    required this.totalCost,
    required this.subsidyAmount,
    required this.netCost,
    required this.monthlySavings,
    this.yearlySavings = 0,
    required this.roiYears,
    this.dailyGeneration = 0,
    this.status = 'draft',
    required this.createdAt,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? createdAt;

  /// Creates a copy of this quotation with optionally updated fields
  Quotation copyWith({
    String? id,
    String? customerId,
    String? customerName,
    double? monthlyBillAmount,
    double? systemSizeKw,
    String? panelId,
    String? panelName,
    int? panelWattage,
    int? panelQuantity,
    double? panelUnitPrice,
    double? panelPrice,
    String? inverterId,
    String? inverterName,
    double? inverterCapacityKw,
    double? inverterPrice,
    double? installationCost,
    double? additionalCost,
    double? totalCost,
    double? subsidyAmount,
    double? netCost,
    double? monthlySavings,
    double? yearlySavings,
    double? roiYears,
    double? dailyGeneration,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Quotation(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      monthlyBillAmount: monthlyBillAmount ?? this.monthlyBillAmount,
      systemSizeKw: systemSizeKw ?? this.systemSizeKw,
      panelId: panelId ?? this.panelId,
      panelName: panelName ?? this.panelName,
      panelWattage: panelWattage ?? this.panelWattage,
      panelQuantity: panelQuantity ?? this.panelQuantity,
      panelUnitPrice: panelUnitPrice ?? this.panelUnitPrice,
      panelPrice: panelPrice ?? this.panelPrice,
      inverterId: inverterId ?? this.inverterId,
      inverterName: inverterName ?? this.inverterName,
      inverterCapacityKw: inverterCapacityKw ?? this.inverterCapacityKw,
      inverterPrice: inverterPrice ?? this.inverterPrice,
      installationCost: installationCost ?? this.installationCost,
      additionalCost: additionalCost ?? this.additionalCost,
      totalCost: totalCost ?? this.totalCost,
      subsidyAmount: subsidyAmount ?? this.subsidyAmount,
      netCost: netCost ?? this.netCost,
      monthlySavings: monthlySavings ?? this.monthlySavings,
      yearlySavings: yearlySavings ?? this.yearlySavings,
      roiYears: roiYears ?? this.roiYears,
      dailyGeneration: dailyGeneration ?? this.dailyGeneration,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id, customerId, customerName, monthlyBillAmount, systemSizeKw,
    panelId, panelName, panelWattage, panelQuantity, panelUnitPrice, panelPrice,
    inverterId, inverterName, inverterCapacityKw, inverterPrice,
    installationCost, additionalCost,
    totalCost, subsidyAmount, netCost, monthlySavings, yearlySavings, roiYears,
    dailyGeneration, status, createdAt, updatedAt
  ];
}

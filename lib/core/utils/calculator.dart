import 'dart:math';

class SolarSystemCalculator {
  // Constants
  static const double PEAK_SUN_HOURS = 5.0;
  static const double SYSTEM_EFFICIENCY = 0.85;
  static const double AVERAGE_COST_PER_WATT = 40.0;
  
  /// Calculate recommended system size based on monthly consumption
  static double calculateSystemSize({
    required double monthlyUnits,
    double peakSunHours = PEAK_SUN_HOURS,
    double systemEfficiency = SYSTEM_EFFICIENCY,
  }) {
    final dailyUnits = monthlyUnits / 30;
    final systemSizeKw = dailyUnits / (peakSunHours * systemEfficiency);
    return (systemSizeKw * 2).round() / 2;
  }
  
  /// Calculate daily generation expected
  static double calculateDailyGeneration({
    required double systemSizeKw,
    double peakSunHours = PEAK_SUN_HOURS,
    double systemEfficiency = SYSTEM_EFFICIENCY,
  }) {
    return systemSizeKw * peakSunHours * systemEfficiency;
  }
  
  /// Calculate number of panels required
  static int calculatePanelQuantity({
    required double systemSizeKw,
    required int panelWattage,
  }) {
    final systemSizeWatt = systemSizeKw * 1000;
    return (systemSizeWatt / panelWattage).ceil();
  }
  
  /// Calculate subsidy based on rules
  static SubsidyCalculation calculateSubsidy({
    required double systemSizeKw,
    required double totalCost,
    required String propertyType,
  }) {
    // Basic implementation based on standard Indian government subsidy (old application, before PM Surya Ghar)
    // Adjust logic as per latest PM Surya Ghar Muft Bijli Yojana if needed
    if (propertyType.toLowerCase() == 'residential') {
      if (systemSizeKw <= 3.0) {
        // approx 18000 per kw up to 3kw under some schemes, or 30000/kw under new schemes?
        // Using plan values: 18000/kw
        final subsidyAmount = systemSizeKw * 18000;
        return SubsidyCalculation(
          percentage: (subsidyAmount / totalCost) * 100,
          amount: subsidyAmount,
          description: 'Central Govt. Subsidy (Up to 3 kW)',
        );
      } else if (systemSizeKw <= 10.0) {
        final subsidyAmount = (3 * 18000) + ((systemSizeKw - 3) * 9000);
        return SubsidyCalculation(
          percentage: (subsidyAmount / totalCost) * 100,
          amount: subsidyAmount,
          description: 'Central Govt. Subsidy (Above 3 kW)',
        );
      }
    }
    
    return SubsidyCalculation(
      percentage: 0,
      amount: 0,
      description: 'No subsidy applicable',
    );
  }
  
  /// Calculate savings and payback period
  static SavingsCalculation calculateSavings({
    required double systemSizeKw,
    required double monthlyBill,
    required double finalPayableAmount,
    double electricityCostPerUnit = 7.0,
  }) {
    final dailyGeneration = calculateDailyGeneration(systemSizeKw: systemSizeKw);
    final monthlyGeneration = dailyGeneration * 30;
    // Savings = Generation * Unit Rate (Avoiding paying grid)
    final monthlySavings = monthlyGeneration * electricityCostPerUnit;
    final yearlySavings = monthlySavings * 12;
    
    final paybackPeriodYears = yearlySavings > 0 ? finalPayableAmount / yearlySavings : 0.0;
    
    return SavingsCalculation(
      monthlySavings: monthlySavings,
      yearlySavings: yearlySavings,
      paybackPeriodYears: paybackPeriodYears,
    );
  }
  
  /// Calculate total system cost
  static CostBreakdown calculateSystemCost({
    required int panelQuantity,
    required double panelUnitPrice,
    required double inverterUnitPrice,
    required double systemSizeKw,
  }) {
    final panelCost = panelQuantity * panelUnitPrice;
    final inverterCost = inverterUnitPrice;
    // Structure cost approximation (e.g. 15% of panels)
    final structureCost = panelCost * 0.15;
    // Installation cost per KW
    final installationCost = systemSizeKw * 5000;
    
    final subtotal = panelCost + inverterCost + structureCost + installationCost;
    final otherCosts = subtotal * 0.10; // wiring, etc
    final totalCost = subtotal + otherCosts;
    
    return CostBreakdown(
      panelCost: panelCost,
      inverterCost: inverterCost,
      structureCost: structureCost,
      installationCost: installationCost,
      otherCosts: otherCosts,
      totalCost: totalCost,
    );
  }
}

class SubsidyCalculation {
  final double percentage;
  final double amount;
  final String description;
  
  SubsidyCalculation({
    required this.percentage,
    required this.amount,
    required this.description,
  });
}

class SavingsCalculation {
  final double monthlySavings;
  final double yearlySavings;
  final double paybackPeriodYears;
  
  SavingsCalculation({
    required this.monthlySavings,
    required this.yearlySavings,
    required this.paybackPeriodYears,
  });
}

class CostBreakdown {
  final double panelCost;
  final double inverterCost;
  final double structureCost;
  final double installationCost;
  final double otherCosts;
  final double totalCost;
  
  CostBreakdown({
    required this.panelCost,
    required this.inverterCost,
    required this.structureCost,
    required this.installationCost,
    required this.otherCosts,
    required this.totalCost,
  });
}

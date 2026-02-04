class SolarCalculator {
  // Constants based on average Gujarat/India rates
  static const double avgUnitRate = 7.5; // Rs/Unit
  static const double avgGenerationPerKw = 4.0; // Units per day per 1kW
  static const double subsidyUpto2Kw = 30000; // Rs/kW
  static const double subsidy2to3Kw = 18000; // Rs/kW for addl capacity
  static const double subsidyAbove3Kw = 78000; // Flat max subsidy (simplified)
  static const double defaultInstallationCostPerKw = 15000; // Default installation

  /// Calculates recommended system size (kW) based on monthly bill amount
  static double calculateRecommendedSystemSize(double monthlyBillAmount) {
    // 1. Calculate approximate units consumed per month
    final double monthlyUnits = monthlyBillAmount / avgUnitRate;
    
    // 2. Calculate daily units
    final double dailyUnits = monthlyUnits / 30;
    
    // 3. System Size = Daily Units / Generation per kW
    double size = dailyUnits / avgGenerationPerKw;
    
    // Round up to nearest 0.5 kW
    return (size * 2).ceil() / 2;
  }

  /// Calculates number of panels required for system size
  static int calculatePanelQuantity(double systemSizeKw, int panelWattage) {
    if (panelWattage <= 0) return 0;
    final totalWatts = systemSizeKw * 1000;
    return (totalWatts / panelWattage).ceil();
  }

  /// Calculates subsidy based on system size (PM Surya Ghar simplified)
  static double calculateSubsidy(double systemSizeKw) {
    if (systemSizeKw <= 2) {
      return systemSizeKw * subsidyUpto2Kw;
    } else if (systemSizeKw <= 3) {
      return (2 * subsidyUpto2Kw) + ((systemSizeKw - 2) * subsidy2to3Kw);
    } else {
      return subsidyAbove3Kw; // Max fixed for >3kW
    }
  }

  /// Calculates Financial estimation based on system size and hardware costs
  static CalculationResult calculateFinancials({
    required double systemSizeKw,
    required double panelPrice, // Total Cost of Panels
    required double inverterPrice, // Cost of Inverter
    double? installationCost, // Custom installation cost
    double additionalCost = 0, // Additional costs (wiring, structure, etc.)
  }) {
    // 1. Calculate installation cost
    final effectiveInstallationCost = installationCost ?? 
        (systemSizeKw * defaultInstallationCostPerKw);
    
    // 2. Total Project Cost
    final double totalCost = panelPrice + inverterPrice + 
        effectiveInstallationCost + additionalCost;
    
    // 3. Subsidy Calculation
    final double subsidy = calculateSubsidy(systemSizeKw);
    
    // 4. Net Cost
    final double netCost = totalCost - subsidy;
    
    // 5. Savings & ROI
    final double dailyGeneration = systemSizeKw * avgGenerationPerKw;
    final double monthlyGeneration = dailyGeneration * 30;
    final double monthlySavings = monthlyGeneration * avgUnitRate;
    final double yearlySavings = monthlySavings * 12;
    
    // ROI in Years = Net Cost / Yearly Savings
    final double roiYears = yearlySavings > 0 ? netCost / yearlySavings : 0;

    return CalculationResult(
      systemSizeKw: systemSizeKw,
      panelPrice: panelPrice,
      inverterPrice: inverterPrice,
      installationCost: effectiveInstallationCost,
      additionalCost: additionalCost,
      totalCost: totalCost,
      subsidyAmount: subsidy,
      netCost: netCost,
      monthlySavings: monthlySavings,
      yearlySavings: yearlySavings,
      roiYears: roiYears,
      dailyGeneration: dailyGeneration,
    );
  }
}

class CalculationResult {
  final double systemSizeKw;
  final double panelPrice;
  final double inverterPrice;
  final double installationCost;
  final double additionalCost;
  final double totalCost;
  final double subsidyAmount;
  final double netCost;
  final double monthlySavings;
  final double yearlySavings;
  final double roiYears;
  final double dailyGeneration;

  CalculationResult({
    required this.systemSizeKw,
    this.panelPrice = 0,
    this.inverterPrice = 0,
    this.installationCost = 0,
    this.additionalCost = 0,
    required this.totalCost,
    required this.subsidyAmount,
    required this.netCost,
    required this.monthlySavings,
    this.yearlySavings = 0,
    required this.roiYears,
    required this.dailyGeneration,
  });
}

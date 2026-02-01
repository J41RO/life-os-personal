class EmergencyFundStatus {
  final double currentCoverageMonths;
  final double targetMonths;
  final double monthlyAverageSpent;
  final double liquidAssets;
  final double amountNeededForTarget;
  final String? advice;
  final String levelName;
  final bool isDiscoveryPhase;

  EmergencyFundStatus({
    required this.currentCoverageMonths,
    this.targetMonths = 6.0,
    required this.monthlyAverageSpent,
    required this.liquidAssets,
    required this.amountNeededForTarget,
    this.advice,
    this.levelName = '',
    this.isDiscoveryPhase = false,
  });
}

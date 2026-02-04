import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../providers/quotation_provider.dart';

class StepFinancials extends StatefulWidget {
  const StepFinancials({super.key});

  @override
  State<StepFinancials> createState() => _StepFinancialsState();
}

class _StepFinancialsState extends State<StepFinancials> {
  final _installationController = TextEditingController();
  final _additionalController = TextEditingController();
  bool _useCustomInstallation = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeValues();
    });
  }

  void _initializeValues() {
    final provider = context.read<QuotationProvider>();
    provider.calculateFinancials();
    
    _installationController.text = provider.installationCost.toStringAsFixed(0);
    _additionalController.text = provider.additionalCost.toStringAsFixed(0);
    _useCustomInstallation = provider.useCustomInstallation;
  }

  @override
  void dispose() {
    _installationController.dispose();
    _additionalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<QuotationProvider>(
      builder: (context, provider, _) {
        final result = provider.calculationResult;
        
        if (result == null) {
          return const Center(
            child: Text('Please complete previous steps first'),
          );
        }
        
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 24),
              _buildCostBreakdown(provider, result),
              const SizedBox(height: 24),
              _buildAdditionalCosts(provider),
              const SizedBox(height: 24),
              _buildSubsidyInfo(result),
              const SizedBox(height: 24),
              _buildFinalCost(result),
              const SizedBox(height: 24),
              _buildSavingsProjection(result),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Step 4: Financial Breakdown',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Review the cost breakdown and adjust installation costs if needed.',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildCostBreakdown(QuotationProvider provider, dynamic result) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Cost Breakdown',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          _buildCostRow(
            'Solar Panels',
            '₹${_formatNumber(provider.totalPanelCost)}',
            subtitle: '${provider.panelQuantity} x ${provider.selectedPanel?.name ?? ""}',
            icon: Icons.solar_power,
            color: AppColors.primary,
          ),
          const Divider(height: 24),
          _buildCostRow(
            'Inverter',
            '₹${_formatNumber(provider.selectedInverter?.price ?? 0)}',
            subtitle: provider.selectedInverter?.name ?? '',
            icon: Icons.electric_bolt,
            color: AppColors.secondary,
          ),
          const Divider(height: 24),
          _buildCostRow(
            'Installation',
            '₹${_formatNumber(result.installationCost)}',
            subtitle: '₹${(result.installationCost / provider.systemSize).toStringAsFixed(0)}/kW',
            icon: Icons.construction,
            color: AppColors.info,
          ),
          if (provider.additionalCost > 0) ...[
            const Divider(height: 24),
            _buildCostRow(
              'Additional Costs',
              '₹${_formatNumber(provider.additionalCost)}',
              subtitle: 'Wiring, Structure, etc.',
              icon: Icons.add_circle_outline,
              color: AppColors.warning,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCostRow(
    String label,
    String amount, {
    String? subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
        Text(
          amount,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildAdditionalCosts(QuotationProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.tune, color: AppColors.textSecondary),
              const SizedBox(width: 8),
              const Text(
                'Adjust Costs',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Checkbox(
                value: _useCustomInstallation,
                onChanged: (value) {
                  setState(() {
                    _useCustomInstallation = value ?? false;
                  });
                  if (!_useCustomInstallation) {
                    provider.updateInstallationCost(0, useCustom: false);
                  }
                },
                activeColor: AppColors.primary,
              ),
              const Text('Use custom installation cost'),
            ],
          ),
          if (_useCustomInstallation) ...[
            const SizedBox(height: 8),
            TextFormField(
              controller: _installationController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Installation Cost',
                prefixText: '₹ ',
              ),
              onChanged: (value) {
                final cost = double.tryParse(value) ?? 0;
                provider.updateInstallationCost(cost, useCustom: true);
              },
            ),
          ],
          const SizedBox(height: 16),
          TextFormField(
            controller: _additionalController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              labelText: 'Additional Costs (Optional)',
              prefixText: '₹ ',
              hintText: 'Wiring, structure, etc.',
            ),
            onChanged: (value) {
              final cost = double.tryParse(value) ?? 0;
              provider.updateAdditionalCost(cost);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSubsidyInfo(dynamic result) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.success.withOpacity(0.1),
            AppColors.secondary.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.success.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.account_balance, color: AppColors.success),
              const SizedBox(width: 8),
              const Text(
                'Government Subsidy',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'PM Surya Ghar Muft Bijli Yojana',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Subsidy Amount',
                style: TextStyle(color: AppColors.textPrimary),
              ),
              Text(
                '- ₹${_formatNumber(result.subsidyAmount)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.success,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFinalCost(dynamic result) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total System Cost',
                style: TextStyle(
                  color: Colors.white70,
                ),
              ),
              Text(
                '₹${_formatNumber(result.totalCost)}',
                style: const TextStyle(
                  color: Colors.white70,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Less: Subsidy',
                style: TextStyle(
                  color: Colors.white70,
                ),
              ),
              Text(
                '- ₹${_formatNumber(result.subsidyAmount)}',
                style: const TextStyle(
                  color: Colors.white70,
                ),
              ),
            ],
          ),
          const Divider(color: Colors.white30, height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Net Payable Amount',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              Text(
                '₹${_formatNumber(result.netCost)}',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSavingsProjection(dynamic result) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Savings Projection',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildProjectionCard(
                  'Monthly Savings',
                  '₹${_formatNumber(result.monthlySavings)}',
                  Icons.calendar_today,
                  AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildProjectionCard(
                  'Yearly Savings',
                  '₹${_formatNumber(result.yearlySavings)}',
                  Icons.calendar_month,
                  AppColors.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildProjectionCard(
                  'ROI Period',
                  '${result.roiYears.toStringAsFixed(1)} Years',
                  Icons.trending_up,
                  AppColors.success,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildProjectionCard(
                  '25 Year Savings',
                  '₹${_formatNumber(result.yearlySavings * 25)}',
                  Icons.savings,
                  AppColors.info,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProjectionCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  String _formatNumber(double number) {
    if (number >= 100000) {
      return '${(number / 100000).toStringAsFixed(2)}L';
    } else if (number >= 1000) {
      return (number / 1000).toStringAsFixed(1) + 'K';
    }
    return number.toStringAsFixed(0);
  }
}

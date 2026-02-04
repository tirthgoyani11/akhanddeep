import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../domain/entities/master_data.dart';
import '../../../providers/quotation_provider.dart';

class StepHardware extends StatelessWidget {
  const StepHardware({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<QuotationProvider>(
      builder: (context, provider, _) {
        if (provider.status == QuotationStatus.loading && provider.panels.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 24),
              _buildPanelSelection(context, provider),
              const SizedBox(height: 24),
              _buildInverterSelection(context, provider),
              const SizedBox(height: 24),
              _buildHardwareSummary(provider),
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
          'Step 3: Hardware Selection',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Select the solar panels and inverter for this installation. Prices will be calculated automatically.',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildPanelSelection(BuildContext context, QuotationProvider provider) {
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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.solar_power, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              const Text(
                'Solar Panel',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<SolarPanel>(
            value: provider.selectedPanel,
            decoration: const InputDecoration(
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            isExpanded: true,
            items: provider.panels.map((panel) {
              return DropdownMenuItem(
                value: panel,
                child: Text(
                  '${panel.brand} ${panel.model}',
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
            onChanged: (panel) {
              if (panel != null) {
                provider.selectPanel(panel);
              }
            },
          ),
          if (provider.selectedPanel != null) ...[
            const SizedBox(height: 16),
            _buildPanelDetails(provider.selectedPanel!, provider),
          ],
        ],
      ),
    );
  }

  Widget _buildPanelDetails(SolarPanel panel, QuotationProvider provider) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          _buildDetailRow('Wattage', '${panel.wattage}W'),
          _buildDetailRow('Type', panel.type == PanelType.monocrystalline 
              ? 'Monocrystalline' : 'Polycrystalline'),
          _buildDetailRow('Warranty', '${panel.warrantyYears} Years'),
          _buildDetailRow('Price/Watt', '₹${panel.pricePerWatt.toStringAsFixed(1)}'),
          const Divider(height: 16),
          _buildDetailRow('Quantity Required', '${provider.panelQuantity} panels', 
              isHighlight: true),
          _buildDetailRow('Total Panel Cost', 
              '₹${_formatCurrency(provider.totalPanelCost)}', 
              isHighlight: true),
        ],
      ),
    );
  }

  Widget _buildInverterSelection(BuildContext context, QuotationProvider provider) {
    final compatibleInverters = provider.compatibleInverters;
    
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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.electric_bolt, color: AppColors.secondary),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Inverter',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (compatibleInverters.length < provider.inverters.length)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.info.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'Filtered for ${provider.systemSize.toStringAsFixed(1)}kW',
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.info,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<Inverter>(
            value: provider.selectedInverter,
            decoration: const InputDecoration(
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            isExpanded: true,
            items: compatibleInverters.map((inverter) {
              return DropdownMenuItem(
                value: inverter,
                child: Text(
                  '${inverter.brand} ${inverter.model}',
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
            onChanged: (inverter) {
              if (inverter != null) {
                provider.selectInverter(inverter);
              }
            },
          ),
          if (provider.selectedInverter != null) ...[
            const SizedBox(height: 16),
            _buildInverterDetails(provider.selectedInverter!),
          ],
        ],
      ),
    );
  }

  Widget _buildInverterDetails(Inverter inverter) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          _buildDetailRow('Capacity', '${inverter.capacityKw}kW'),
          _buildDetailRow('Type', _getInverterTypeLabel(inverter.type)),
          _buildDetailRow('Warranty', '${inverter.warrantyYears} Years'),
          const Divider(height: 16),
          _buildDetailRow('Inverter Cost', '₹${_formatCurrency(inverter.price)}', 
              isHighlight: true),
        ],
      ),
    );
  }

  Widget _buildHardwareSummary(QuotationProvider provider) {
    if (provider.selectedPanel == null || provider.selectedInverter == null) {
      return const SizedBox.shrink();
    }
    
    final hardwareCost = provider.totalPanelCost + provider.selectedInverter!.price;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withOpacity(0.1),
            AppColors.secondary.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          const Text(
            'Hardware Summary',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          _buildSummaryRow('Panels (${provider.panelQuantity}x)', 
              '₹${_formatCurrency(provider.totalPanelCost)}'),
          _buildSummaryRow('Inverter', 
              '₹${_formatCurrency(provider.selectedInverter!.price)}'),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Hardware Cost',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                '₹${_formatCurrency(hardwareCost)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isHighlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: isHighlight ? 14 : 13,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isHighlight ? FontWeight.bold : FontWeight.w500,
              color: isHighlight ? AppColors.primary : AppColors.textPrimary,
              fontSize: isHighlight ? 14 : 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: AppColors.textSecondary)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  String _getInverterTypeLabel(InverterType type) {
    switch (type) {
      case InverterType.string:
        return 'String Inverter';
      case InverterType.micro:
        return 'Micro Inverter';
      case InverterType.hybrid:
        return 'Hybrid Inverter';
    }
  }

  String _formatCurrency(double amount) {
    if (amount >= 100000) {
      return '${(amount / 100000).toStringAsFixed(2)}L';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}K';
    }
    return amount.toStringAsFixed(0);
  }
}

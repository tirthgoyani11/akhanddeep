import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../providers/quotation_provider.dart';

class StepSizing extends StatelessWidget {
  const StepSizing({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 24),
          _buildSystemSizeSelector(),
          const SizedBox(height: 24),
          _buildSizeComparison(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Step 2: System Sizing',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Adjust the system size if needed. The recommended size is based on the monthly bill entered.',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildSystemSizeSelector() {
    return Consumer<QuotationProvider>(
      builder: (context, provider, _) {
        final currentSize = provider.systemSize;
        
        return Container(
          padding: const EdgeInsets.all(20),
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
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.solar_power, color: AppColors.primary, size: 32),
                  const SizedBox(width: 12),
                  Text(
                    '${currentSize.toStringAsFixed(1)} kW',
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                currentSize == provider.recommendedSystemSize
                    ? 'Recommended Size'
                    : 'Custom Size',
                style: TextStyle(
                  fontSize: 14,
                  color: currentSize == provider.recommendedSystemSize
                      ? AppColors.success
                      : AppColors.warning,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 24),
              _buildSizeSlider(context, provider),
              const SizedBox(height: 16),
              _buildQuickSelectButtons(context, provider),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSizeSlider(BuildContext context, QuotationProvider provider) {
    return Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppColors.primary,
            inactiveTrackColor: AppColors.border,
            thumbColor: AppColors.primary,
            overlayColor: AppColors.primary.withOpacity(0.2),
            valueIndicatorColor: AppColors.primary,
            showValueIndicator: ShowValueIndicator.always,
          ),
          child: Slider(
            value: provider.systemSize.clamp(1.0, 10.0),
            min: 1.0,
            max: 10.0,
            divisions: 18,
            label: '${provider.systemSize.toStringAsFixed(1)} kW',
            onChanged: (value) {
              provider.updateSystemSize(value);
            },
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('1 kW', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            Text('10 kW', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickSelectButtons(BuildContext context, QuotationProvider provider) {
    final sizes = [2.0, 3.0, 4.0, 5.0, 6.0];
    
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: sizes.map((size) {
        final isSelected = provider.systemSize == size;
        return ChoiceChip(
          label: Text('${size.toStringAsFixed(0)} kW'),
          selected: isSelected,
          onSelected: (_) => provider.updateSystemSize(size),
          selectedColor: AppColors.primary,
          labelStyle: TextStyle(
            color: isSelected ? Colors.white : AppColors.textPrimary,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSizeComparison() {
    return Consumer<QuotationProvider>(
      builder: (context, provider, _) {
        final size = provider.systemSize;
        final dailyGeneration = size * 4.0;
        final monthlyGeneration = dailyGeneration * 30;
        final yearlySavings = monthlyGeneration * 7.5 * 12;
        
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.secondary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'System Overview',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              _buildOverviewRow(
                'Panels Required',
                '~${(size * 1000 / 540).ceil()} panels',
                Icons.grid_view,
              ),
              _buildOverviewRow(
                'Daily Generation',
                '${dailyGeneration.toStringAsFixed(1)} Units',
                Icons.wb_sunny,
              ),
              _buildOverviewRow(
                'Monthly Generation',
                '${monthlyGeneration.toStringAsFixed(0)} Units',
                Icons.calendar_month,
              ),
              _buildOverviewRow(
                'Est. Yearly Savings',
                '₹${(yearlySavings / 1000).toStringAsFixed(1)}K',
                Icons.savings,
              ),
              _buildOverviewRow(
                'Roof Space Needed',
                '~${(size * 10).toStringAsFixed(0)} sq.m',
                Icons.home,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOverviewRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: AppColors.secondary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../providers/quotation_provider.dart';

class StepUsage extends StatefulWidget {
  const StepUsage({super.key});

  @override
  State<StepUsage> createState() => _StepUsageState();
}

class _StepUsageState extends State<StepUsage> {
  final _formKey = GlobalKey<FormState>();
  final _billController = TextEditingController();
  
  @override
  void dispose() {
    _billController.dispose();
    super.dispose();
  }

  void _calculateSize() {
    if (_formKey.currentState?.validate() ?? false) {
      final bill = double.tryParse(_billController.text) ?? 0;
      context.read<QuotationProvider>().calculateSystemSize(bill);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            _buildBillInput(),
            const SizedBox(height: 24),
            _buildCalculateButton(),
            const SizedBox(height: 24),
            _buildRecommendation(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Consumer<QuotationProvider>(
      builder: (context, provider, _) {
        final customer = provider.selectedCustomer;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Step 1: Energy Usage',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Enter the customer\'s monthly electricity bill amount to calculate the recommended solar system size.',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            if (customer != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.person, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            customer.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            '${customer.propertyType} • ${customer.address}',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildBillInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Monthly Electricity Bill',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _billController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
          ],
          decoration: const InputDecoration(
            prefixText: '₹ ',
            hintText: 'Enter bill amount',
            suffixText: '/month',
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter the monthly bill amount';
            }
            final bill = double.tryParse(value);
            if (bill == null || bill <= 0) {
              return 'Please enter a valid amount';
            }
            if (bill < 500) {
              return 'Minimum bill amount should be ₹500';
            }
            return null;
          },
          onFieldSubmitted: (_) => _calculateSize(),
        ),
        const SizedBox(height: 8),
        Text(
          'Tip: Enter the average monthly bill for accurate sizing',
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  Widget _buildCalculateButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _calculateSize,
        icon: const Icon(Icons.calculate),
        label: const Text('Calculate System Size'),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          backgroundColor: AppColors.secondary,
        ),
      ),
    );
  }

  Widget _buildRecommendation() {
    return Consumer<QuotationProvider>(
      builder: (context, provider, _) {
        if (provider.recommendedSystemSize <= 0) {
          return const SizedBox.shrink();
        }
        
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
                  const Icon(Icons.wb_sunny, color: AppColors.primary, size: 28),
                  const SizedBox(width: 12),
                  const Text(
                    'Recommended System',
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
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildInfoCard(
                    'System Size',
                    '${provider.recommendedSystemSize.toStringAsFixed(1)} kW',
                    Icons.solar_power,
                  ),
                  _buildInfoCard(
                    'Daily Generation',
                    '${(provider.recommendedSystemSize * 4).toStringAsFixed(1)} Units',
                    Icons.bolt,
                  ),
                  _buildInfoCard(
                    'Monthly Bill',
                    '₹${provider.monthlyBill.toStringAsFixed(0)}',
                    Icons.receipt_long,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfoCard(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppColors.secondary, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

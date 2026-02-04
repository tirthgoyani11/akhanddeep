import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/customer.dart';
import '../../providers/quotation_provider.dart';
import 'steps/step_usage.dart';
import 'steps/step_sizing.dart';
import 'steps/step_hardware.dart';
import 'steps/step_financials.dart';
import 'steps/step_review.dart';

class QuotationFlowScreen extends StatefulWidget {
  final Customer customer;

  const QuotationFlowScreen({super.key, required this.customer});

  @override
  State<QuotationFlowScreen> createState() => _QuotationFlowScreenState();
}

class _QuotationFlowScreenState extends State<QuotationFlowScreen> {
  final PageController _pageController = PageController();
  
  final List<String> _stepTitles = [
    'Usage',
    'Sizing',
    'Hardware',
    'Financials',
    'Review',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<QuotationProvider>();
      provider.reset();
      provider.setCustomer(widget.customer);
      provider.loadMasterData();
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToStep(int step) {
    _pageController.animateToPage(
      step,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
    context.read<QuotationProvider>().setStep(step);
  }

  void _nextStep() {
    final provider = context.read<QuotationProvider>();
    if (provider.currentStep < 4) {
      _goToStep(provider.currentStep + 1);
    }
  }

  void _previousStep() {
    final provider = context.read<QuotationProvider>();
    if (provider.currentStep > 0) {
      _goToStep(provider.currentStep - 1);
    }
  }

  Future<void> _saveQuotation() async {
    final provider = context.read<QuotationProvider>();
    final success = await provider.saveQuotation(
      widget.customer.id,
      customerName: widget.customer.name,
    );
    
    if (!mounted) return;
    
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Quotation saved successfully!'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Failed to save quotation'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Quotation for ${widget.customer.name}'),
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildStepIndicator(),
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              onPageChanged: (index) {
                context.read<QuotationProvider>().setStep(index);
              },
              children: const [
                StepUsage(),
                StepSizing(),
                StepHardware(),
                StepFinancials(),
                StepReview(),
              ],
            ),
          ),
          _buildNavigationButtons(),
        ],
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Consumer<QuotationProvider>(
      builder: (context, provider, _) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(_stepTitles.length, (index) {
              final isActive = index == provider.currentStep;
              final isCompleted = index < provider.currentStep;
              
              return GestureDetector(
                onTap: isCompleted ? () => _goToStep(index) : null,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isActive
                            ? AppColors.primary
                            : isCompleted
                                ? AppColors.success
                                : AppColors.border,
                      ),
                      child: Center(
                        child: isCompleted
                            ? const Icon(Icons.check, size: 18, color: Colors.white)
                            : Text(
                                '${index + 1}',
                                style: TextStyle(
                                  color: isActive ? Colors.white : AppColors.textSecondary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _stepTitles[index],
                      style: TextStyle(
                        fontSize: 11,
                        color: isActive
                            ? AppColors.primary
                            : isCompleted
                                ? AppColors.success
                                : AppColors.textSecondary,
                        fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        );
      },
    );
  }

  Widget _buildNavigationButtons() {
    return Consumer<QuotationProvider>(
      builder: (context, provider, _) {
        final isFirstStep = provider.currentStep == 0;
        final isLastStep = provider.currentStep == 4;
        final isLoading = provider.status == QuotationStatus.loading;
        
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Row(
            children: [
              if (!isFirstStep)
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: isLoading ? null : _previousStep,
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Back'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              if (!isFirstStep) const SizedBox(width: 16),
              Expanded(
                flex: isFirstStep ? 1 : 1,
                child: ElevatedButton.icon(
                  onPressed: isLoading
                      ? null
                      : isLastStep
                          ? _saveQuotation
                          : _nextStep,
                  icon: isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(isLastStep ? Icons.save : Icons.arrow_forward),
                  label: Text(isLastStep ? 'Save Quotation' : 'Next'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

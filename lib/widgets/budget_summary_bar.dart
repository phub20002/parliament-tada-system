import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/budget_ceilings.dart';
import '../providers/budget_provider.dart';

class BudgetSummaryBar extends StatelessWidget {
  final BudgetProvider budget;

  const BudgetSummaryBar({super.key, required this.budget});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: const BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildBudgetItem(
              'MP TA/DA',
              budget.mpTADAUsed,
              BudgetCeilings.mpTADA,
              budget.mpTADAPercent,
            ),
          ),
          _buildDivider(),
          Expanded(
            child: _buildBudgetItem(
              'RA TA/DA',
              budget.raTADAUsed,
              BudgetCeilings.raTADA,
              budget.raTADAPercent,
            ),
          ),
          _buildDivider(),
          Expanded(
            child: _buildBudgetItem(
              'MP H&E',
              budget.mpHEUsed,
              BudgetCeilings.mpHE,
              budget.mpHEPercent,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetItem(
    String label,
    double used,
    double ceiling,
    double percent,
  ) {
    Color barColor = AppColors.success;
    if (percent > 0.9) {
      barColor = AppColors.danger;
    } else if (percent > 0.7) {
      barColor = AppColors.warning;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              Text(
                '${(percent * 100).toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: barColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: percent.clamp(0.0, 1.0),
              backgroundColor: AppColors.divider,
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Nu ${_fmt(used)} / Nu ${_fmt(ceiling)}',
            style: const TextStyle(fontSize: 10, color: AppColors.textLight),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(height: 40, width: 1, color: AppColors.divider);
  }

  String _fmt(double n) {
    return n
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]},',
        );
  }
}

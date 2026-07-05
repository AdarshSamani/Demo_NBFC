import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../core/theme/app_text_styles.dart';
import '../../../utils/app_events.dart';
import '../../../widgets/shared_widgets.dart';

class ApplyForLoanScreen extends StatefulWidget {
  const ApplyForLoanScreen({required this.productName, super.key});
  final String productName;

  @override
  State<ApplyForLoanScreen> createState() => _ApplyForLoanScreenState();
}

class _ApplyForLoanScreenState extends State<ApplyForLoanScreen> {
  final amountController = TextEditingController();
  String tenure = '12 months';
  String employmentType = 'Salaried';

  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Apply for ${widget.productName}', style: AppTextStyles.h3)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Loan Amount', style: AppTextStyles.body1),
            const Gap(8),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: 'Enter amount',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderSide: BorderSide.none),
              ),
            ),
            const Gap(14),
            Text('Tenure', style: AppTextStyles.body1),
            const Gap(8),
            DropdownButtonFormField<String>(
              initialValue: tenure,
              items: const ['6 months', '12 months', '24 months', '36 months']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (value) => setState(() => tenure = value ?? '12 months'),
              decoration: const InputDecoration(
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderSide: BorderSide.none),
              ),
            ),
            const Gap(14),
            Text('Employment Type', style: AppTextStyles.body1),
            const Gap(8),
            DropdownButtonFormField<String>(
              initialValue: employmentType,
              items: const ['Salaried', 'Self-Employed']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (value) => setState(() => employmentType = value ?? 'Salaried'),
              decoration: const InputDecoration(
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderSide: BorderSide.none),
              ),
            ),
            const Gap(24),
            TealPillButton(
              label: 'Apply Now',
              onTap: () {
                // TODO: Replace snackbar flow with backend loan application API call.
                AppEvents.trackEvent('apply_now_tapped', params: {'product': widget.productName});
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Application submitted for ${widget.productName}')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

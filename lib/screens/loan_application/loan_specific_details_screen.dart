import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_text_styles.dart';
import '../../models/loan_application_data.dart';
import '../../services/me_send_service.dart';
import '../../utils/app_events.dart';
import '../../widgets/shared_widgets.dart';
import 'review_screen.dart';

class LoanSpecificDetailsScreen extends StatefulWidget {
  const LoanSpecificDetailsScreen({required this.data, super.key});
  final LoanApplicationData data;

  @override
  State<LoanSpecificDetailsScreen> createState() => _LoanSpecificDetailsScreenState();
}

class _LoanSpecificDetailsScreenState extends State<LoanSpecificDetailsScreen> {
  String purpose = 'Medical';
  final notes = TextEditingController();
  String vehicleType = 'New';
  String brand = '';
  final model = TextEditingController();
  final year = TextEditingController();
  final dealer = TextEditingController();
  String propertyType = 'Owned';
  String repairPurpose = 'Painting';
  final estimated = TextEditingController();
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    if (widget.data.loanType == 'Car Loan') {
      brand = 'Maruti';
    } else if (widget.data.loanType == 'Bike Loan') {
      brand = 'Hero';
    }
  }

  @override
  void dispose() {
    notes.dispose();
    model.dispose();
    year.dispose();
    dealer.dispose();
    estimated.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (!_completed) {
          MeSendService.instance.sendEvent('loan_specific_details_page_exited', params: {'success': 'no'});
        }
      },
      child: Scaffold(
      appBar: AppBar(title: Text('${widget.data.loanType} Details', style: AppTextStyles.h3)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (widget.data.loanType == 'Personal Loan') _personalFields(),
          if (widget.data.loanType == 'Car Loan') _carFields(),
          if (widget.data.loanType == 'Bike Loan') _bikeFields(),
          if (widget.data.loanType == 'House Repair Loan') _houseFields(),
          if (!_isKnownLoanType()) _genericInsuranceOrOtherFields(),
          const Gap(20),
          TealPillButton(
            label: 'Continue',
            onTap: () {
              AppEvents.trackEvent('loan_specific__continue_tapped', params: {'loan_type': widget.data.loanType});
              final eventName = widget.data.loanType == 'Bike Loan'
                  ? 'loan_bike_details_submit_clicked'
                  : 'loan_specific_details_submit_clicked';
              MeSendService.instance.sendEvent(eventName, params: {'brand': brand, 'success': 'yes'});
              _completed = true;
              // TODO: Replace with loan-specific detail submission API.
              final next = widget.data.copyWith(
                loanPurpose: purpose,
                additionalNotes: notes.text,
                vehicleType: vehicleType,
                vehicleBrand: brand,
                vehicleModel: model.text,
                vehicleYear: year.text,
                dealerName: dealer.text,
                propertyType: propertyType,
                repairPurpose: repairPurpose,
                estimatedRepairCost: estimated.text,
              );
              Navigator.push(context, MaterialPageRoute(builder: (_) => ReviewScreen(data: next)));
            },
          ),
        ]),
      ),
    ));
  }

  Widget _personalFields() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _dropdown('Purpose of Loan', ['Medical', 'Education', 'Travel', 'Home Renovation', 'Other'], purpose, (v) => purpose = v),
        const Gap(8),
        TextField(controller: notes, decoration: const InputDecoration(labelText: 'Additional notes', filled: true, fillColor: Colors.white)),
      ]);

  Widget _carFields() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _dropdown('Vehicle Type', ['New', 'Used'], vehicleType, (v) => vehicleType = v),
        const Gap(8),
        _dropdown('Car Brand', ['Maruti', 'Hyundai', 'Tata', 'Honda', 'Other'], brand, (v) => brand = v),
        const Gap(8),
        TextField(controller: model, decoration: const InputDecoration(labelText: 'Car Model', filled: true, fillColor: Colors.white)),
        const Gap(8),
        if (vehicleType == 'Used')
          TextField(controller: year, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Year of Manufacture', filled: true, fillColor: Colors.white)),
        const Gap(8),
        TextField(controller: dealer, decoration: const InputDecoration(labelText: 'Dealer Name (optional)', filled: true, fillColor: Colors.white)),
      ]);

  Widget _bikeFields() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _dropdown('Bike Brand', ['Hero', 'Honda', 'Bajaj', 'TVS', 'Royal Enfield', 'Other'], brand, (v) => brand = v),
        const Gap(8),
        TextField(controller: model, decoration: const InputDecoration(labelText: 'Bike Model', filled: true, fillColor: Colors.white)),
        const Gap(8),
        _dropdown('Vehicle Type', ['New', 'Used'], vehicleType, (v) => vehicleType = v),
      ]);

  Widget _houseFields() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _dropdown('Property Type', ['Owned', 'Rented'], propertyType, (v) => propertyType = v),
        const Gap(8),
        _dropdown('Repair Purpose', ['Painting', 'Flooring', 'Plumbing', 'Extension', 'Full Renovation'], repairPurpose, (v) => repairPurpose = v),
        const Gap(8),
        TextField(controller: estimated, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Estimated Cost', filled: true, fillColor: Colors.white)),
      ]);

  Widget _genericInsuranceOrOtherFields() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Additional details', style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.w700)),
          const Gap(8),
          TextField(
            controller: notes,
            decoration: const InputDecoration(
              labelText: 'Please share requirement details',
              filled: true,
              fillColor: Colors.white,
            ),
          ),
        ],
      );

  bool _isKnownLoanType() {
    return widget.data.loanType == 'Personal Loan' ||
        widget.data.loanType == 'Car Loan' ||
        widget.data.loanType == 'Bike Loan' ||
        widget.data.loanType == 'House Repair Loan';
  }

  Widget _dropdown(String label, List<String> items, String value, ValueChanged<String> onPick) => DropdownButtonFormField<String>(
        initialValue: items.contains(value) ? value : null,
        items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: (v) {
          if (v == null) return;
          setState(() => onPick(v));
          MeSendService.instance.sendEvent('loan_specific_dropdown_selected');
          AppEvents.trackEvent('loan_specific__field_selected', params: {'field': label, 'value': v});
        },
        decoration: InputDecoration(labelText: label, filled: true, fillColor: Colors.white),
      );
}

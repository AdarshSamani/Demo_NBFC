import 'package:flutter/material.dart';

import 'loan_application/loan_amount_screen.dart';

class ApplyForLoanScreen extends StatelessWidget {
  const ApplyForLoanScreen({required this.productName, super.key});
  final String productName;

  @override
  Widget build(BuildContext context) => LoanAmountScreen(loanType: productName);
}

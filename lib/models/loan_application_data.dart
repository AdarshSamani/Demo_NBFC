class LoanApplicationData {
  const LoanApplicationData({
    required this.loanType,
    this.loanAmount = 100000,
    this.tenureMonths = 12,
    this.mobileNumber = '',
    this.fullName = '',
    this.dateOfBirth,
    this.panNumber = '',
    this.email = '',
    this.gender = 'Male',
    this.panVerified = false,
    this.aadhaarNumber = '',
    this.aadhaarVerified = false,
    this.selfieVerified = false,
    this.employmentType = 'Salaried',
    this.companyName = '',
    this.monthlySalary = '',
    this.workEmail = '',
    this.businessName = '',
    this.annualTurnover = '',
    this.yearsInBusiness = '',
    this.accountNumber = '',
    this.ifscCode = '',
    this.bankName = '',
    this.accountType = 'Savings',
    this.statementFileName = '',
    this.loanPurpose = '',
    this.additionalNotes = '',
    this.vehicleType = 'New',
    this.vehicleBrand = '',
    this.vehicleModel = '',
    this.vehicleYear = '',
    this.dealerName = '',
    this.propertyType = 'Owned',
    this.repairPurpose = '',
    this.estimatedRepairCost = '',
  });

  final String loanType;
  final double loanAmount;
  final int tenureMonths;
  final String mobileNumber;
  final String fullName;
  final DateTime? dateOfBirth;
  final String panNumber;
  final String email;
  final String gender;
  final bool panVerified;
  final String aadhaarNumber;
  final bool aadhaarVerified;
  final bool selfieVerified;
  final String employmentType;
  final String companyName;
  final String monthlySalary;
  final String workEmail;
  final String businessName;
  final String annualTurnover;
  final String yearsInBusiness;
  final String accountNumber;
  final String ifscCode;
  final String bankName;
  final String accountType;
  final String statementFileName;
  final String loanPurpose;
  final String additionalNotes;
  final String vehicleType;
  final String vehicleBrand;
  final String vehicleModel;
  final String vehicleYear;
  final String dealerName;
  final String propertyType;
  final String repairPurpose;
  final String estimatedRepairCost;

  LoanApplicationData copyWith({
    String? loanType,
    double? loanAmount,
    int? tenureMonths,
    String? mobileNumber,
    String? fullName,
    DateTime? dateOfBirth,
    String? panNumber,
    String? email,
    String? gender,
    bool? panVerified,
    String? aadhaarNumber,
    bool? aadhaarVerified,
    bool? selfieVerified,
    String? employmentType,
    String? companyName,
    String? monthlySalary,
    String? workEmail,
    String? businessName,
    String? annualTurnover,
    String? yearsInBusiness,
    String? accountNumber,
    String? ifscCode,
    String? bankName,
    String? accountType,
    String? statementFileName,
    String? loanPurpose,
    String? additionalNotes,
    String? vehicleType,
    String? vehicleBrand,
    String? vehicleModel,
    String? vehicleYear,
    String? dealerName,
    String? propertyType,
    String? repairPurpose,
    String? estimatedRepairCost,
  }) {
    return LoanApplicationData(
      loanType: loanType ?? this.loanType,
      loanAmount: loanAmount ?? this.loanAmount,
      tenureMonths: tenureMonths ?? this.tenureMonths,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      fullName: fullName ?? this.fullName,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      panNumber: panNumber ?? this.panNumber,
      email: email ?? this.email,
      gender: gender ?? this.gender,
      panVerified: panVerified ?? this.panVerified,
      aadhaarNumber: aadhaarNumber ?? this.aadhaarNumber,
      aadhaarVerified: aadhaarVerified ?? this.aadhaarVerified,
      selfieVerified: selfieVerified ?? this.selfieVerified,
      employmentType: employmentType ?? this.employmentType,
      companyName: companyName ?? this.companyName,
      monthlySalary: monthlySalary ?? this.monthlySalary,
      workEmail: workEmail ?? this.workEmail,
      businessName: businessName ?? this.businessName,
      annualTurnover: annualTurnover ?? this.annualTurnover,
      yearsInBusiness: yearsInBusiness ?? this.yearsInBusiness,
      accountNumber: accountNumber ?? this.accountNumber,
      ifscCode: ifscCode ?? this.ifscCode,
      bankName: bankName ?? this.bankName,
      accountType: accountType ?? this.accountType,
      statementFileName: statementFileName ?? this.statementFileName,
      loanPurpose: loanPurpose ?? this.loanPurpose,
      additionalNotes: additionalNotes ?? this.additionalNotes,
      vehicleType: vehicleType ?? this.vehicleType,
      vehicleBrand: vehicleBrand ?? this.vehicleBrand,
      vehicleModel: vehicleModel ?? this.vehicleModel,
      vehicleYear: vehicleYear ?? this.vehicleYear,
      dealerName: dealerName ?? this.dealerName,
      propertyType: propertyType ?? this.propertyType,
      repairPurpose: repairPurpose ?? this.repairPurpose,
      estimatedRepairCost: estimatedRepairCost ?? this.estimatedRepairCost,
    );
  }
}

class WalletData {
  double currentBalance;
  double monthlyIncome;
  String bankName;
  String accountNumber;
  String accountHolder;

  WalletData({
    required this.currentBalance,
    required this.monthlyIncome,
    required this.bankName,
    required this.accountNumber,
    required this.accountHolder,
  });
}

class WalletTransaction {
  final String id;
  final String title;
  final String type; // 'tarik' atau 'masuk'
  final double amount;
  final String date;
  final String bankName;
  final String accountNumber;
  final String status; // 'Berhasil', 'Diproses'

  WalletTransaction({
    required this.id,
    required this.title,
    required this.type,
    required this.amount,
    required this.date,
    required this.bankName,
    required this.accountNumber,
    this.status = 'Berhasil',
  });
}


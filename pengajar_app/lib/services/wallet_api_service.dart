import 'api_client.dart';

/// Service REST API untuk Dompet Pengajar, Rekening Bank/E-Wallet, Penarikan Dana, dan Transaksi.
class WalletApiService {
  WalletApiService._();

  static final WalletApiService instance = WalletApiService._();

  Future<Map<String, dynamic>> fetchWalletOverview() async {
    final response = await ApiClient.instance.get('/instructor/wallet');
    final data = response['data'];
    return data is Map<String, dynamic> ? data : <String, dynamic>{};
  }

  Future<Map<String, dynamic>> withdraw({
    required int bankAccountId,
    required double amount,
    String? description,
  }) async {
    final response = await ApiClient.instance.post(
      '/instructor/withdrawals',
      body: {
        'bank_account_id': bankAccountId,
        'amount': amount,
        if (description != null && description.isNotEmpty) 'notes': description,
      },
    );
    final data = response['data'];
    return data is Map<String, dynamic> ? data : <String, dynamic>{};
  }

  Future<List<Map<String, dynamic>>> fetchBankAccounts() async {
    final response = await ApiClient.instance.get('/instructor/bank-accounts');
    final raw = response['data'];
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }
    return const <Map<String, dynamic>>[];
  }

  Future<Map<String, dynamic>> createBankAccount({
    required String bankName,
    required String accountNumber,
    required String accountHolder,
    String accountType = 'bank',
    bool isPrimary = false,
  }) async {
    final response = await ApiClient.instance.post(
      '/instructor/bank-accounts',
      body: {
        'bank_name': bankName,
        'account_number': accountNumber,
        'account_holder': accountHolder,
        'is_primary': isPrimary,
      },
    );
    final data = response['data'];
    return data is Map<String, dynamic> ? data : <String, dynamic>{};
  }

  Future<Map<String, dynamic>> setPrimaryBankAccount(int accountId) async {
    final accounts = await fetchBankAccounts();
    return accounts.firstWhere(
      (item) => item['id'] == accountId,
      orElse: () => <String, dynamic>{},
    );
  }

  Future<void> deleteBankAccount(int accountId) async {
    await ApiClient.instance.delete('/instructor/bank-accounts/$accountId');
  }

  Future<List<Map<String, dynamic>>> fetchTransactions({
    String? type,
    String? status,
    String? search,
    int perPage = 50,
  }) async {
    final query = <String, String>{'per_page': '$perPage'};
    if (type != null && type.isNotEmpty && type != 'all') {
      query['type'] = type;
    }
    if (status != null && status.isNotEmpty && status != 'all') {
      query['status'] = status;
    }
    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }

    final response = await ApiClient.instance.get(
      '/instructor/withdrawals',
      queryParams: query,
    );
    final raw = response['data'];
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }
    return const <Map<String, dynamic>>[];
  }
}

String formatNzdFromJpy(double jpy) {
  return 'NZ\$${(jpy * jpyToNzdRate).toStringAsFixed(2)}';
}

Future<bool> refreshExchangeRate() async {
  try {
    final response = await http
        .get(Uri.parse('https://open.er-api.com/v6/latest/JPY'))
        .timeout(const Duration(seconds: 3));
    if (response.statusCode != 200) return false;
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (body['result'] != 'success') return false;
    final rates = body['rates'] as Map<String, dynamic>?;
    final nzd = rates?['NZD'];
    if (nzd is num) {
      jpyToNzdRate = nzd.toDouble();
      return true;
    }
    return false;
  } catch (_) {
    return false;
  }
}

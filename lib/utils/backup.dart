import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/expense.dart';
import 'currency.dart';

const String _backupWebAppUrl =
    'https://script.google.com/macros/s/AKfycbxhOMpE9b1EFLyQtAkB9mwdBNQBP892XmCnabnINZGjPbJWC5Dv9dEZOAweJaoktZyTvA/exec';

class BackupResult {
  final bool success;
  final int count;
  final String? error;

  BackupResult({required this.success, this.count = 0, this.error});
}

Future<BackupResult> backupExpensesToSheet(List<Expense> expenses) async {
  final client = http.Client();
  try {
    final payload = {
      'expenses': expenses.map((e) {
        final map = e.toMap();
        map['amountNzd'] =
            double.parse((e.amount * jpyToNzdRate).toStringAsFixed(2));
        return map;
      }).toList(),
      'jpyToNzdRate': jpyToNzdRate,
    };

    var response = await client.post(
      Uri.parse(_backupWebAppUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );

    // Apps Script responds with a 302 redirect to script.googleusercontent.com
    // where the actual JSON body lives. Follow up to 5 hops manually.
    var hops = 0;
    while ((response.statusCode == 301 || response.statusCode == 302) &&
        hops < 5) {
      final location = response.headers['location'];
      if (location == null) break;
      response = await client.get(Uri.parse(location));
      hops++;
    }

    if (response.statusCode != 200) {
      return BackupResult(
        success: false,
        error: 'HTTP ${response.statusCode}: ${response.body}',
      );
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (body['status'] == 'ok') {
      return BackupResult(success: true, count: body['count'] ?? 0);
    }
    return BackupResult(
      success: false,
      error: body['message']?.toString() ?? 'Unknown error',
    );
  } catch (e) {
    return BackupResult(success: false, error: e.toString());
  } finally {
    client.close();
  }
}

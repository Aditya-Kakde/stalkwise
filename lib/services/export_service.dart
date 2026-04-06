import 'dart:convert';
import 'dart:io';

import 'package:stalkwise/features/transactions/transaction_data.dart';

enum ExportFormat { csv, json }

class ExportResult {
  const ExportResult({
    required this.file,
    required this.format,
  });

  final File file;
  final ExportFormat format;
}

class ExportService {
  Future<ExportResult> exportTransactions({
    required List<TransactionItem> transactions,
    required ExportFormat format,
  }) async {
    final directory = Directory(
      '${Directory.systemTemp.path}${Platform.pathSeparator}stalkwise_exports',
    );
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    final extension = format == ExportFormat.csv ? 'csv' : 'json';
    final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
    final file = File('${directory.path}${Platform.pathSeparator}stalkwise_transactions_$timestamp.$extension');

    final content = switch (format) {
      ExportFormat.csv => _buildCsv(transactions),
      ExportFormat.json => _buildJson(transactions),
    };

    await file.writeAsString(content, flush: true);

    return ExportResult(
      file: file,
      format: format,
    );
  }

  String _buildCsv(List<TransactionItem> transactions) {
    final rows = <List<String>>[
      const [
        'id',
        'title',
        'category',
        'notes',
        'amount',
        'type',
        'dateTime',
        'isScheduled',
        'sentiment',
      ],
      ...transactions.map((transaction) {
        return [
          transaction.id,
          transaction.title,
          transaction.category,
          transaction.notes,
          transaction.amountValue.toStringAsFixed(2),
          transaction.income ? 'income' : 'expense',
          transaction.dateTime.toIso8601String(),
          transaction.isScheduled.toString(),
          spendingSentimentLabel(transaction.sentiment).toLowerCase(),
        ];
      }),
    ];

    return rows.map((row) => row.map(_escapeCsv).join(',')).join('\n');
  }

  String _buildJson(List<TransactionItem> transactions) {
    final items = transactions.map((transaction) {
      return {
        'id': transaction.id,
        'title': transaction.title,
        'category': transaction.category,
        'notes': transaction.notes,
        'amount': transaction.amountValue,
        'type': transaction.income ? 'income' : 'expense',
        'dateTime': transaction.dateTime.toIso8601String(),
        'isScheduled': transaction.isScheduled,
        'sentiment': spendingSentimentLabel(transaction.sentiment).toLowerCase(),
      };
    }).toList();

    return const JsonEncoder.withIndent('  ').convert({
      'exportedAt': DateTime.now().toIso8601String(),
      'count': items.length,
      'transactions': items,
    });
  }

  String _escapeCsv(String value) {
    final escaped = value.replaceAll('"', '""');
    return '"$escaped"';
  }
}

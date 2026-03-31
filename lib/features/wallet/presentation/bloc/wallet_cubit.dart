import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WalletTransaction extends Equatable {
  final String id;
  final String description;
  final double amount;
  final DateTime date;
  final bool isDebit;

  const WalletTransaction({
    required this.id,
    required this.description,
    required this.amount,
    required this.date,
    required this.isDebit,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'description': description,
        'amount': amount,
        'date': date.toIso8601String(),
        'isDebit': isDebit,
      };

  factory WalletTransaction.fromJson(Map<String, dynamic> json) =>
      WalletTransaction(
        id: json['id'] as String,
        description: json['description'] as String,
        amount: (json['amount'] as num).toDouble(),
        date: DateTime.parse(json['date'] as String),
        isDebit: json['isDebit'] as bool,
      );

  @override
  List<Object?> get props => [id, description, amount, date, isDebit];
}

class WalletState extends Equatable {
  final double balance;
  final List<WalletTransaction> transactions;

  const WalletState({
    this.balance = 500.0,
    this.transactions = const [],
  });

  @override
  List<Object?> get props => [balance, transactions];
}

/// Mock wallet with persistence via SharedPreferences.
class WalletCubit extends Cubit<WalletState> {
  final SharedPreferences _prefs;
  static const _balanceKey = 'wallet_balance';
  static const _txnsKey = 'wallet_transactions';

  WalletCubit(this._prefs) : super(const WalletState()) {
    _load();
  }

  void _load() {
    final balance = _prefs.getDouble(_balanceKey);
    final txnsJson = _prefs.getString(_txnsKey);

    if (balance != null && txnsJson != null) {
      final txnsList = (jsonDecode(txnsJson) as List)
          .map((e) => WalletTransaction.fromJson(e as Map<String, dynamic>))
          .toList();
      emit(WalletState(balance: balance, transactions: txnsList));
    } else {
      // First launch — seed with welcome bonus
      final seed = WalletState(
        balance: 500.0,
        transactions: [
          WalletTransaction(
            id: '0',
            description: 'Welcome bonus',
            amount: 500.0,
            date: DateTime.now().subtract(const Duration(days: 3)),
            isDebit: false,
          ),
        ],
      );
      emit(seed);
      _save(seed);
    }
  }

  void _save(WalletState s) {
    _prefs.setDouble(_balanceKey, s.balance);
    _prefs.setString(
        _txnsKey, jsonEncode(s.transactions.map((t) => t.toJson()).toList()));
  }

  bool deduct(double amount, String serviceName) {
    if (state.balance < amount) return false;

    final txn = WalletTransaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      description: serviceName,
      amount: amount,
      date: DateTime.now(),
      isDebit: true,
    );

    final next = WalletState(
      balance: state.balance - amount,
      transactions: [txn, ...state.transactions],
    );
    emit(next);
    _save(next);
    return true;
  }

  void addFunds(double amount) {
    final txn = WalletTransaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      description: 'Added funds',
      amount: amount,
      date: DateTime.now(),
      isDebit: false,
    );

    final next = WalletState(
      balance: state.balance + amount,
      transactions: [txn, ...state.transactions],
    );
    emit(next);
    _save(next);
  }
}

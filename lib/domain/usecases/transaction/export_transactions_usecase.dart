import 'package:csv/csv.dart';
import 'package:dartz/dartz.dart';
import 'package:intl/intl.dart';

import '../../../core/errors/failures.dart';
import '../../entities/account_entity.dart';
import '../../entities/category_entity.dart';
import '../../entities/transaction_entity.dart';
import '../../repositories/account_repository.dart';
import '../../repositories/category_repository.dart';
import '../../repositories/transaction_repository.dart';

class ExportTransactionsUseCase {
  final TransactionRepository transactionRepository;
  final AccountRepository accountRepository;
  final CategoryRepository categoryRepository;

  ExportTransactionsUseCase({
    required this.transactionRepository,
    required this.accountRepository,
    required this.categoryRepository,
  });

  Future<Either<Failure, String>> call(int userId) async {
    // 1. Fetch all data in parallel
    final results = await Future.wait([
      transactionRepository.getTransactionsByUser(userId),
      accountRepository.getAccountsByUser(userId),
      categoryRepository.getCategoriesByUser(userId),
    ]);

    // Unpack results manually checking types since Future.wait returns List<dynamic> or common ancestor
    final transactionsResult =
        results[0] as Either<Failure, List<TransactionEntity>>;
    final accountsResult = results[1] as Either<Failure, List<AccountEntity>>;
    final categoriesResult =
        results[2] as Either<Failure, List<CategoryEntity>>;

    if (transactionsResult.isLeft()) {
      return Left((transactionsResult as Left).value);
    }
    if (accountsResult.isLeft()) {
      return Left((accountsResult as Left).value);
    }
    if (categoriesResult.isLeft()) {
      return Left((categoriesResult as Left).value);
    }

    final transactions =
        (transactionsResult as Right).value as List<TransactionEntity>;
    final accounts = (accountsResult as Right).value as List<AccountEntity>;
    final categories =
        (categoriesResult as Right).value as List<CategoryEntity>;

    // 2. Create Lookup Maps
    final accountMap = {for (var a in accounts) a.id!: a};
    final categoryMap = {for (var c in categories) c.id!: c.name};

    // 3. Prepare headers
    final List<List<dynamic>> rows = [
      [
        'ID',
        'Fecha',
        'Tipo',
        'Categoría',
        'Descripción',
        'Monto',
        'Moneda',
        'Cuenta',
        'Notas',
        'Es Recurrente'
      ]
    ];

    // 4. Map transactions to rows
    final dateFormat = DateFormat('yyyy-MM-dd HH:mm');

    for (final tx in transactions) {
      final account = accountMap[tx.accountId];
      final categoryName =
          tx.categoryId != null ? categoryMap[tx.categoryId] : 'Sin Categoría';
      final currency = account?.currency ?? '???';
      final accountName = account?.name ?? 'Cuenta Desconocida';

      rows.add([
        tx.id,
        dateFormat.format(tx.transactionDate),
        tx.type == 'income'
            ? 'Ingreso'
            : (tx.type == 'expense' ? 'Gasto' : 'Transferencia'),
        categoryName,
        tx.description,
        tx.amount,
        currency,
        accountName,
        tx.notes ?? '',
        tx.isRecurring ? 'Sí' : 'No'
      ]);
    }

    // 5. Convert to CSV string
    final csv = const ListToCsvConverter().convert(rows);
    return Right(csv);
  }
}

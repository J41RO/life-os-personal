import 'dart:io';
import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../data/datasources/local/database_helper.dart';

class RestoreDatabaseUseCase {
  final DatabaseHelper databaseHelper;

  RestoreDatabaseUseCase(this.databaseHelper);

  Future<Either<Failure, void>> call(String sourcePath) async {
    try {
      final sourceFile = File(sourcePath);
      if (!sourceFile.existsSync()) {
        return const Left(DatabaseFailure('Backup file not found'));
      }

      // 1. Get current DB path
      final dbPath = await databaseHelper.getDatabasePath();
      final dbFile = File(dbPath);

      // 2. Close current connection
      await databaseHelper.close();

      // 3. Overwrite DB file
      // Delete existing to facilitate clean copy
      if (dbFile.existsSync()) {
        await dbFile.delete();
      }
      await sourceFile.copy(dbPath);

      return const Right(null);
    } catch (e) {
      return Left(UnexpectedFailure('Failed to restore database: $e'));
    }
  }
}

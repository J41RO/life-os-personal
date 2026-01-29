import 'package:drift/drift.dart';
import 'package:life_os_finance/data/datasources/local/database.dart';
import 'package:life_os_finance/data/datasources/local/i_user_local_data_source.dart';
import 'package:life_os_finance/domain/entities/user_profile.dart';

class UserLocalDataSourceImpl implements IUserLocalDataSource {
  final AppDatabase db;

  UserLocalDataSourceImpl(this.db);

  @override
  Future<void> cacheUser(UserProfile user) async {
    await db
        .into(db.userProfiles)
        .insertOnConflictUpdate(
          UserProfilesCompanion(
            id: Value(user.id),
            googleId: Value(user.googleId),
            name: Value(user.name),
            email: Value(user.email),
            birthDate: Value(user.birthDate),
            currency: Value(user.currency),
            privacyLevel: Value(user.privacyLevel.index),
            isFounder: Value(user.isFounder),
          ),
        );
  }

  @override
  Future<UserProfile> getUser() async {
    final UserProfileData result = await db.select(db.userProfiles).getSingle();
    return UserProfile(
      id: result.id,
      googleId: result.googleId,
      name: result.name,
      email: result.email,
      birthDate: result.birthDate,
      currency: result.currency,
      privacyLevel: PrivacyLevel.values[result.privacyLevel],
      isFounder: result.isFounder,
    );
  }
}

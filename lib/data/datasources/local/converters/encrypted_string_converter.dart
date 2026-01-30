import 'package:drift/drift.dart';
import '../../../../core/security/i_security_service.dart';
import '../../../../injection_container.dart';

class EncryptedStringConverter extends TypeConverter<String, String> {
  const EncryptedStringConverter();

  @override
  String fromSql(String fromDb) {
    if (fromDb.isEmpty) return fromDb;
    try {
      final securityService = sl<ISecurityService>();
      return securityService.decryptSync(fromDb);
    } catch (e) {
      return fromDb;
    }
  }

  @override
  String toSql(String value) {
    if (value.isEmpty) return value;
    try {
      final securityService = sl<ISecurityService>();
      return securityService.encryptSync(value);
    } catch (e) {
      return value;
    }
  }
}

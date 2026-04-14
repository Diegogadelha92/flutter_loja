import 'dart:convert';

import 'package:crypto/crypto.dart';

class PasswordHasher {
  static String hash(String password) {
    final bytes = utf8.encode(password.trim());
    return sha256.convert(bytes).toString();
  }
}

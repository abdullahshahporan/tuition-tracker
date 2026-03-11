import 'package:encrypt/encrypt.dart';

/// AES-256-CBC encryption service for securing passwords before
/// storing them in Firebase Firestore.
class EncryptionService {
  // 32-byte key for AES-256
  static const String _keyString = 'tTracker2026SecureK3y!@#App0xF1r3';
  static final _key = Key.fromUtf8(_keyString);
  static final _iv = IV.fromLength(16);

  /// Encrypts a plaintext string using AES-256-CBC.
  static String encrypt(String plainText) {
    final encrypter = Encrypter(AES(_key, mode: AESMode.cbc));
    final encrypted = encrypter.encrypt(plainText, iv: _iv);
    return encrypted.base64;
  }

}

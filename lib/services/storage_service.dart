import 'dart:convert';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart' as enc;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/password_entry.dart';

class StorageService {
  static const _pinKey = 'master_pin_hash';
  static const _entriesKey = 'password_entries_enc';

  String _hashPin(String pin) =>
      sha256.convert(utf8.encode(pin)).toString();

  enc.Key _deriveKey(String pin) =>
      enc.Key(Uint8List.fromList(sha256.convert(utf8.encode(pin)).bytes));

  Future<void> savePinHash(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_pinKey, _hashPin(pin));
  }

  Future<bool> hasPin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_pinKey) != null;
  }

  Future<bool> verifyPin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_pinKey) == _hashPin(pin);
  }

  Future<void> saveEntries(List<PasswordEntry> entries, String pin) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(entries.map((e) => e.toJson()).toList());
    final key = _deriveKey(pin);
    final iv = enc.IV.fromSecureRandom(16);
    final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.cbc));
    final encrypted = encrypter.encrypt(jsonStr, iv: iv);
    await prefs.setString(_entriesKey, '${iv.base64}:${encrypted.base64}');
  }

  Future<List<PasswordEntry>> loadEntries(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_entriesKey);
    if (data == null || data.isEmpty) return [];
    final parts = data.split(':');
    final iv = enc.IV.fromBase64(parts[0]);
    final key = _deriveKey(pin);
    final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.cbc));
    final decrypted = encrypter.decrypt64(parts[1], iv: iv);
    final List<dynamic> jsonList = jsonDecode(decrypted);
    return jsonList.map((j) => PasswordEntry.fromJson(j)).toList();
  }
}
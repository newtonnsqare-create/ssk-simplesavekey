import 'package:flutter/foundation.dart';
import '../models/password_entry.dart';
import '../services/storage_service.dart';

class VaultProvider extends ChangeNotifier {
  final StorageService _storage = StorageService();
  List<PasswordEntry> _entries = [];
  bool _isLocked = true;
  bool _hasPin = false;
  String? _currentPin;

  List<PasswordEntry> get entries => _entries;
  bool get isLocked => _isLocked;
  bool get hasPin => _hasPin;

  Future<void> init() async {
    _hasPin = await _storage.hasPin();
    _isLocked = true;
    notifyListeners();
  }

  Future<void> createPin(String pin) async {
    await _storage.savePinHash(pin);
    _currentPin = pin;
    _hasPin = true;
    _entries = [];
    _isLocked = false;
    notifyListeners();
  }

  Future<bool> unlock(String pin) async {
    final ok = await _storage.verifyPin(pin);
    if (ok) {
      _currentPin = pin;
      _entries = await _storage.loadEntries(pin);
      _isLocked = false;
      notifyListeners();
    }
    return ok;
  }

  void lock() {
    _currentPin = null;
    _entries = [];
    _isLocked = true;
    notifyListeners();
  }

  Future<void> addEntry(PasswordEntry entry) async {
    _entries.add(entry);
    await _storage.saveEntries(_entries, _currentPin!);
    notifyListeners();
  }

  Future<void> updateEntry(PasswordEntry entry) async {
    final index = _entries.indexWhere((e) => e.id == entry.id);
    if (index != -1) {
      _entries[index] = entry;
      await _storage.saveEntries(_entries, _currentPin!);
      notifyListeners();
    }
  }

  Future<void> deleteEntry(String id) async {
    _entries.removeWhere((e) => e.id == id);
    await _storage.saveEntries(_entries, _currentPin!);
    notifyListeners();
  }

  List<PasswordEntry> search(String query) {
    if (query.isEmpty) return _entries;
    final q = query.toLowerCase();
    return _entries
        .where((e) =>
    e.title.toLowerCase().contains(q) ||
        e.username.toLowerCase().contains(q))
        .toList();
  }
}
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/laporan_model.dart';
import '../repositories/laporan_repository.dart';

class LaporanProvider extends ChangeNotifier {
  final LaporanRepository _repo = LaporanRepository();

  List<LaporanModel> _items = [];
  List<LaporanModel> _myItems = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _selectedStatus = 'Semua';

  List<LaporanModel> get items => _items;
  List<LaporanModel> get myItems => _myItems;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get selectedStatus => _selectedStatus;

  Future<void> loadLaporan({String? status}) async {
    if (status != null) {
      _selectedStatus = status;
    }
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _items = await _repo.fetchAll(status: _selectedStatus);
    } catch (_) {
      _errorMessage = 'Gagal memuat laporan. Periksa koneksi internet Anda.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMyLaporan(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _myItems = await _repo.fetchMine(userId);
    } catch (_) {
      _errorMessage = 'Gagal memuat riwayat laporan Anda.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> submitLaporan({
    required String userId,
    required String judul,
    required String kategori,
    required String deskripsi,
    required String lokasiTeks,
    required File fotoFile,
    double? latitude,
    double? longitude,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final fotoUrl = await _repo.uploadFoto(fotoFile, userId);
      final laporan = LaporanModel(
        id: '',
        userId: userId,
        judul: judul,
        kategori: kategori,
        deskripsi: deskripsi,
        fotoUrl: fotoUrl,
        latitude: latitude,
        longitude: longitude,
        lokasiTeks: lokasiTeks,
        status: 'Menunggu',
        createdAt: DateTime.now(),
      );
      await _repo.createLaporan(laporan);
      await loadLaporan();
      return true;
    } catch (_) {
      _errorMessage = 'Gagal mengirim laporan. Coba beberapa saat lagi.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateStatus(String id, String newStatus) async {
    try {
      await _repo.updateStatus(id, newStatus);
      await loadLaporan();
      return true;
    } catch (_) {
      _errorMessage = 'Gagal memperbarui status (pastikan akun memiliki izin).';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteLaporan(String id, String userId) async {
    try {
      await _repo.deleteLaporan(id);
      await loadMyLaporan(userId);
      await loadLaporan();
      return true;
    } catch (_) {
      _errorMessage = 'Gagal menghapus laporan (hanya status Menunggu yang bisa dihapus).';
      notifyListeners();
      return false;
    }
  }
}
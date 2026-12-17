import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/laporan_model.dart';

class LaporanRepository {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<LaporanModel>> fetchAll({String? status}) async {
    var query = _client.from('laporan').select();

    if (status != null && status != 'Semua') {
      query = query.eq('status', status);
    }

    final response = await query.order('created_at', ascending: false);
    return (response as List)
        .map((e) => LaporanModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<LaporanModel>> fetchMine(String userId) async {
    final response = await _client
        .from('laporan')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (response as List)
        .map((e) => LaporanModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<String> uploadFoto(File file, String userId) async {
    final ext = file.path.split('.').last;
    final fileName = '${userId}_${DateTime.now().millisecondsSinceEpoch}.$ext';

    await _client.storage.from('foto_laporan').upload(fileName, file);
    return _client.storage.from('foto_laporan').getPublicUrl(fileName);
  }

  Future<void> createLaporan(LaporanModel laporan) async {
    await _client.from('laporan').insert(laporan.toInsertJson());
  }

  Future<void> updateStatus(String id, String newStatus) async {
    await _client.from('laporan').update({'status': newStatus}).eq('id', id);
  }

  Future<void> deleteLaporan(String id) async {
    await _client.from('laporan').delete().eq('id', id);
  }
}
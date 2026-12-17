import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/laporan_model.dart';
import '../providers/auth_provider.dart';
import '../providers/laporan_provider.dart';

class DetailLaporanScreen extends StatefulWidget {
  final LaporanModel laporan;

  const DetailLaporanScreen({super.key, required this.laporan});

  @override
  State<DetailLaporanScreen> createState() => _DetailLaporanScreenState();
}

class _DetailLaporanScreenState extends State<DetailLaporanScreen> {
  late String _currentStatus;
  bool _isUpdating = false;

  final List<String> _statusOptions = ['Menunggu', 'Diproses', 'Selesai'];

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.laporan.status;
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Diproses':
        return Colors.orange;
      case 'Selesai':
        return Colors.green;
      default:
        return Colors.redAccent;
    }
  }

  Future<void> _updateStatus(String newStatus) async {
    setState(() => _isUpdating = true);
    final provider = context.read<LaporanProvider>();
    final success = await provider.updateStatus(widget.laporan.id, newStatus);

    if (!mounted) return;
    setState(() => _isUpdating = false);

    if (success) {
      setState(() => _currentStatus = newStatus);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Status berhasil diubah menjadi $newStatus')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Gagal mengubah status.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final item = widget.laporan;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Laporan')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Foto Penuh
            AspectRatio(
              aspectRatio: 16 / 10,
              child: Image.network(
                item.fotoUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: Colors.grey.shade200,
                  child: const Icon(Icons.broken_image, size: 64, color: Colors.grey),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status & Kategori
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _statusColor(_currentStatus).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _currentStatus,
                          style: TextStyle(
                            color: _statusColor(_currentStatus),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Chip(
                        label: Text(item.kategori),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Judul
                  Text(
                    item.judul,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Info Lokasi & GPS
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 18, color: Colors.blue),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          item.lokasiTeks,
                          style: const TextStyle(fontSize: 15),
                        ),
                      ),
                    ],
                  ),
                  if (item.latitude != null && item.longitude != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.gps_fixed, size: 16, color: Colors.grey),
                        const SizedBox(width: 6),
                        Text(
                          'Koordinat: ${item.latitude!.toStringAsFixed(5)}, ${item.longitude!.toStringAsFixed(5)}',
                          style: TextStyle(color: Colors.grey[700], fontSize: 13),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                      const SizedBox(width: 6),
                      Text(
                        'Dilaporkan: ${item.createdAt.day}/${item.createdAt.month}/${item.createdAt.year}',
                        style: TextStyle(color: Colors.grey[700], fontSize: 13),
                      ),
                    ],
                  ),
                  const Divider(height: 28),

                  // Deskripsi
                  const Text(
                    'Deskripsi Kerusakan',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.deskripsi,
                    style: const TextStyle(fontSize: 15, height: 1.4),
                  ),

                  // Panel Khusus Admin
                  if (auth.isAdmin) ...[
                    const Divider(height: 32),
                    const Text(
                      'Panel Admin — Ubah Status',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (_isUpdating)
                      const Center(child: CircularProgressIndicator())
                    else
                      Wrap(
                        spacing: 8,
                        children: _statusOptions.map((status) {
                          final isSelected = _currentStatus == status;
                          return ChoiceChip(
                            label: Text(status),
                            selected: isSelected,
                            onSelected: isSelected
                                ? null
                                : (_) => _updateStatus(status),
                          );
                        }).toList(),
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
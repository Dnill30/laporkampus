import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class ProfileAboutScreen extends StatelessWidget {
  const ProfileAboutScreen({super.key});

  // TODO: Ganti dengan NIM & Nama asli anggota kelompok kalian
  final List> _teamMembers = const [
    {'nim': 'NIM Anggota 1', 'nama': 'Nama Anggota 1 (Ketua)'},
    {'nim': 'NIM Anggota 2', 'nama': 'Nama Anggota 2'},
    {'nim': 'NIM Anggota 3', 'nama': 'Nama Anggota 3'},
    {'nim': 'NIM Anggota 4', 'nama': 'Nama Anggota 4'},
  ];

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Kartu Profil
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 36,
                  child: Icon(Icons.person, size: 40),
                ),
                const SizedBox(height: 12),
                Text(
                  user?.email ?? 'Pengguna',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Chip(
                  label: Text(auth.isAdmin ? 'Admin / Petugas' : 'Mahasiswa'),
                  backgroundColor: auth.isAdmin
                      ? Colors.orange.shade100
                      : Colors.blue.shade100,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await auth.logout();
                    },
                    icon: const Icon(Icons.logout, color: Colors.red),
                    label: const Text(
                      'Keluar (Logout)',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Bagian About (Wajib UAS: NIM & Nama seluruh anggota)
        const Text(
          'Tentang Aplikasi',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'LaporKampus v1.0',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                SizedBox(height: 4),
                Text(
                  'Aplikasi pelaporan fasilitas kampus berbasis Flutter & Supabase '
                  'untuk memudahkan mahasiswa melaporkan kerusakan beserta foto dan lokasi GPS.',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        const Text(
          'Tim Pengembang',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: _teamMembers.map((member) {
              return ListTile(
                leading: const Icon(Icons.badge_outlined, color: Colors.blue),
                title: Text(member['nama'] ?? ''),
                subtitle: Text('NIM: ${member['nim']}'),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
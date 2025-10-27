// lib/pages/favorites_page.dart
import 'package:flutter/material.dart';
import 'package:lowongan_pekerjaan/services/database_helper.dart'; // Import service
import 'package:lowongan_pekerjaan/models/job_model.dart'; // Import model

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  late Future<List<Job>> _favoritesFuture;
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  @override
  void initState() {
    super.initState();
    // Kita jalankan fungsi tes ini untuk mengisi & menampilkan data
    _runTestAndLoadFavorites();
  }

  Future<void> _runTestAndLoadFavorites() async {
    // 1. Buat data palsu
    final testJob1 = Job(
      id: 998,
      title: "Test Job 1 (dari P2)",
      company: "Demo Laporan Mingguan",
    );
    final testJob2 = Job(
      id: 999,
      title: "Test Job 2 (SQFlite)",
      company: "Perusahaan Database Lokal",
    );

    // 2. Simpan ke DB (CREATE)
    // Menggunakan conflictAlgorithm.replace agar tidak error jika dijalankan berkali-kali
    await _dbHelper.addFavorite(testJob1);
    await _dbHelper.addFavorite(testJob2);

    // 3. Panggil fungsi load (READ)
    _loadFavorites();
  }
  // ---------------------------------------------------

  // Method untuk memuat/me-refresh data dari DB
  void _loadFavorites() {
    setState(() {
      // (Requirement: Future)
      _favoritesFuture = _dbHelper.getFavorites();
    });
  }

  // Method untuk menghapus favorit (DELETE)
  void _removeFavorite(int id) async {
    await _dbHelper.removeFavorite(id);
    _loadFavorites(); // Refresh list setelah data dihapus
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pekerjaan Favorit (P2)'),
        actions: [
          // Tombol refresh untuk memuat ulang data dari DB
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadFavorites,
          ),
        ],
      ),
      body: FutureBuilder<List<Job>>(
        // (Requirement: FutureBuilder)
        future: _favoritesFuture,
        builder: (context, snapshot) {
          // 1. State: Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          // 2. State: Error
          else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          // 3. State: Data Kosong
          else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.bookmark_border, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('Database kosong.'),
                ],
              ),
            );
          }
          // 4. State: Sukses (Ada Data)
          final favoriteJobs = snapshot.data!;

          return ListView.builder(
            itemCount: favoriteJobs.length,
            itemBuilder: (context, index) {
              final job = favoriteJobs[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: const CircleAvatar(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                    child: Icon(Icons.star), // Ikon untuk favorit
                  ),
                  title: Text(
                    job.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(job.company),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => _removeFavorite(job.id), // Tombol hapus
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// lib/pages/job_list_page.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lowongan_pekerjaan/pages/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:lowongan_pekerjaan/models/job_model.dart';
import 'package:lowongan_pekerjaan/services/api_service.dart';
import 'package:lowongan_pekerjaan/services/database_helper.dart';

class JobListPage extends StatefulWidget {
  const JobListPage({super.key});

  @override
  State<JobListPage> createState() => _JobListPageState();
}

class _JobListPageState extends State<JobListPage> {
  late Future<List<Job>> _jobsFuture;
  final ApiService _apiService = ApiService();
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  @override
  void initState() {
    super.initState();
    _jobsFuture = _loadJobs();
  }

  Future<List<Job>> _loadJobs() async {
    final apiJobs = await _apiService.fetchJobs();
    return apiJobs;
  }

  void _toggleFavorite(Job job) async {
    if (job.isFavorite) {
      await _dbHelper.removeFavorite(job.id);
    } else {
      await _dbHelper.addFavorite(job);
    }
    setState(() {
      job.isFavorite = !job.isFavorite;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cari Lowongan'),

        actions: [
          // Tombol Settings (SharedPreferences)
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsPage()),
              );
            },
          ),
          // Tombol Logout (Firebase Auth)
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {
            _jobsFuture = _loadJobs();
          });
        },
        child: FutureBuilder<List<Job>>(
          future: _jobsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text('Tidak ada lowongan ditemukan.'));
            }

            final jobs = snapshot.data!;
            return ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: jobs.length,
              itemBuilder: (context, index) {
                final job = jobs[index];
                return _buildJobCard(job);
              },
            );
          },
        ),
      ),
    );
  }

  // UI Card (Tidak ada perubahan)
  Widget _buildJobCard(Job job) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          child: const Icon(Icons.work_outline),
          backgroundColor: Colors.blueAccent[100],
        ),
        title: Text(
          job.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(job.company),
        trailing: IconButton(
          icon: Icon(
            job.isFavorite ? Icons.bookmark : Icons.bookmark_border,
            color: job.isFavorite ? Colors.blueAccent : Colors.grey,
            size: 30,
          ),
          onPressed: () => _toggleFavorite(job),
        ),
      ),
    );
  }
}

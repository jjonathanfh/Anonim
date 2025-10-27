// lib/pages/live_feed_page.dart
import 'package:flutter/material.dart';
import 'package:lowongan_pekerjaan/services/job_alert_service.dart';

class LiveFeedPage extends StatefulWidget {
  const LiveFeedPage({super.key});

  @override
  State<LiveFeedPage> createState() => _LiveFeedPageState();
}

class _LiveFeedPageState extends State<LiveFeedPage> {
  // Inisialisasi service
  final JobAlertService _alertService = JobAlertService();
  final List<String> _alerts = []; // Untuk menyimpan riwayat alert

  @override
  void dispose() {
    _alertService.dispose(); // Tutup stream!
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Live Feed Lowongan')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Mendengarkan lowongan baru...',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const LinearProgressIndicator(),
            const SizedBox(height: 24),
            Text(
              'Riwayat:',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: StreamBuilder<String>(
                  // (Requirement: StreamBuilder)
                  stream: _alertService.jobAlertStream,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: Text('Menghubungkan ke server...'),
                      );
                    } else if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}'));
                    } else if (snapshot.hasData) {
                      // Tambahkan data baru ke awal list
                      _alerts.insert(0, snapshot.data!);
                    }

                    if (_alerts.isEmpty) {
                      return const Center(
                        child: Text('Menunggu lowongan baru...'),
                      );
                    }

                    // Tampilkan riwayat
                    return ListView.builder(
                      itemCount: _alerts.length,
                      itemBuilder: (context, index) {
                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          child: ListTile(
                            leading: const Icon(
                              Icons.new_releases,
                              color: Colors.blueAccent,
                            ),
                            title: Text(_alerts[index]),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

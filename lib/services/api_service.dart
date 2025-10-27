// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:lowongan_pekerjaan/models/job_model.dart';
import 'package:lowongan_pekerjaan/services/database_helper.dart';

class ApiService {
  final String _baseUrl =
      'https://remotive.com/api/remote-jobs?limit=50'; // Ambil 50 lowongan
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<Job>> fetchJobs() async {
    http.Response response;

    // 1. Coba hubungi server
    try {
      response = await http.get(Uri.parse(_baseUrl));
    } catch (e) {
      throw Exception('Gagal terhubung ke server: ${e.toString()}');
    }

    // 2. Cek status response
    if (response.statusCode == 200) {
      // 3. Coba parsing JSON
      try {
        // Data dari Remotive ter-wrap di dalam key 'jobs'
        Map<String, dynamic> jsonResponse = jsonDecode(response.body);
        List<dynamic> body = jsonResponse['jobs'];

        List<Job> jobs = [];

        for (var item in body) {
          jobs.add(Job.fromJson(item as Map<String, dynamic>));
        }

        for (var job in jobs) {
          job.isFavorite = await _dbHelper.isFavorite(job.id);
        }

        return jobs;
      } catch (e) {
        throw Exception('Gagal mem-parsing data: ${e.toString()}');
      }
    } else {
      throw Exception(
        'Gagal memuat lowongan dari API (Status Code: ${response.statusCode})',
      );
    }
  }
}

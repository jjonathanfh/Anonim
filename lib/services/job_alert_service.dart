// lib/services/job_alert_service.dart
import 'dart:async';
import 'dart:math';

class JobAlertService {
  final _fakeJobs = [
    'Flutter Developer (Remote)',
    'Senior GoLang Engineer',
    'UI/UX Designer (Startup)',
    'Data Scientist (AI Division)',
    'Backend Engineer (Node.js)',
  ];
  final Random _random = Random();

  // (Requirement: Stream)
  final StreamController<String> _alertStreamController =
      StreamController<String>.broadcast();

  // Getter agar UI bisa 'listen'
  Stream<String> get jobAlertStream => _alertStreamController.stream;

  JobAlertService() {
    // Timer periodik untuk mensimulasikan data baru masuk setiap 5 detik
    Timer.periodic(const Duration(seconds: 5), (timer) {
      final jobTitle = _fakeJobs[_random.nextInt(_fakeJobs.length)];
      final alertMessage = 'BARU: $jobTitle';

      // Masukkan data ke dalam stream
      _alertStreamController.add(alertMessage);
    });
  }

  // Penting untuk menutup stream saat tidak digunakan
  void dispose() {
    _alertStreamController.close();
  }
}

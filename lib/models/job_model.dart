// lib/models/job_model.dart
class Job {
  final int id;
  final String title;
  final String company;
  bool isFavorite;

  Job({
    required this.id,
    required this.title,
    required this.company,
    this.isFavorite = false,
  });

  factory Job.fromJson(Map<String, dynamic> json) {
    return Job(
      id: json['id'], // Data 'id' dari Remotive
      title: json['title'], // Data 'title' dari Remotive
      company: json['company_name'], // Data 'company_name' dari Remotive
    );
  }
  // ------------------------------------------------------------------

  // Fungsi toMap (untuk P2 - SQFlite) tidak perlu diubah
  Map<String, dynamic> toMap() {
    return {'id': id, 'title': title, 'company': company};
  }

  factory Job.fromMap(Map<String, dynamic> map) {
    return Job(
      id: map['id'],
      title: map['title'],
      company: map['company'],
      isFavorite: true,
    );
  }
}

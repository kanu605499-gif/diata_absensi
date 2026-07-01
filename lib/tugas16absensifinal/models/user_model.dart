class UserModel {
  final int id;
  final String name;
  final String email;
  final String? profilePhoto;
  final String? jenisKelamin;
  final String? batchId;
  final String? trainingId;
  final String? batchName;
  final String? trainingName;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.profilePhoto,
    this.jenisKelamin,
    this.batchId,
    this.trainingId,
    this.batchName,
    this.trainingName,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    String? rawPhoto = json['profile_photo'];
    if (rawPhoto != null && rawPhoto.isNotEmpty) {
      if (rawPhoto.contains('127.0.0.1:8000') || rawPhoto.contains('localhost:8000')) {
        rawPhoto = rawPhoto.replaceAll('http://127.0.0.1:8000', 'https://appabsensi.mobileprojp.com');
        rawPhoto = rawPhoto.replaceAll('http://localhost:8000', 'https://appabsensi.mobileprojp.com');
      } else if (!rawPhoto.startsWith('http')) {
        rawPhoto = 'https://appabsensi.mobileprojp.com/$rawPhoto';
      }
      if (rawPhoto.contains('/public/')) {
        rawPhoto = rawPhoto.replaceAll('/public/', '/');
      }
    }

    return UserModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      profilePhoto: rawPhoto,
      jenisKelamin: json['jenis_kelamin'],
      batchId: json['batch_id']?.toString() ?? (json['batch'] is Map ? json['batch']['id']?.toString() : null),
      trainingId: json['training_id']?.toString() ?? (json['training'] is Map ? json['training']['id']?.toString() : null),
      batchName: json['batch_name'] ?? (json['batch'] is Map ? (json['batch']['name'] ?? json['batch']['batch_ke'] ?? json['batch']['nama_batch']) : null),
      trainingName: json['training_name'] ?? (json['training'] is Map ? (json['training']['title'] ?? json['training']['name']) : null),
    );
  }
}

class BatchModel {
  final int id;
  final String name; // berisi nilai batch_ke dari API, misal "2"

  BatchModel({
    required this.id,
    required this.name,
  });

  factory BatchModel.fromJson(Map<String, dynamic> json) {
    return BatchModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? json['batch_ke'] ?? '',
    );
  }
}

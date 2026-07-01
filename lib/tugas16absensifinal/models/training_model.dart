class TrainingModel {
  final int id;
  final String title;
  final String? description;

  TrainingModel({
    required this.id,
    required this.title,
    this.description,
  });

  factory TrainingModel.fromJson(Map<String, dynamic> json) {
    return TrainingModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'],
    );
  }
}

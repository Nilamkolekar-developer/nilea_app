class ReviewModel {
  const ReviewModel({
    required this.id,
    required this.name,
    this.city = '',
    required this.rating,
    required this.text,
    required this.created,
  });

  final int id;
  final String name;
  final String city;
  final int rating;
  final String text;
  final DateTime created;

  factory ReviewModel.fromJson(Map<String, dynamic> json) => ReviewModel(
        id: json['id'] as int,
        name: json['name'] as String,
        city: json['city'] as String? ?? '',
        rating: json['rating'] as int,
        text: json['text'] as String,
        created: DateTime.parse(json['created'] as String).toLocal(),
      );
}
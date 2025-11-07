class TourGuide {
  final int? id;
  final String name;
  final int age;
  final String languages;
  final String description;
  final double rating;
  final String photo;
  final int price; // IDR, per person or per session (bebas dipakai)

  TourGuide({
    this.id,
    required this.name,
    required this.age,
    required this.languages,
    required this.description,
    required this.rating,
    required this.photo,
    required this.price,
  });

  factory TourGuide.fromMap(Map<String, dynamic> map) {
    return TourGuide(
      id: map['id'],
      name: map['name'],
      age: map['age'],
      languages: map['languages'],
      description: map['description'],
      rating: (map['rating'] is int) ? (map['rating'] as int).toDouble() : map['rating'],
      photo: map['photo'],
      price: map['price'] ?? 300000,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'age': age,
      'languages': languages,
      'description': description,
      'rating': rating,
      'photo': photo,
      'price': price,
    };
  }
}

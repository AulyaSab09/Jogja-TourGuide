class GuideReview {
  final int? id;
  final int guideId;
  final String reviewerName;
  final double rating;
  final String reviewText;
  final String reviewDate; // YYYY-MM-DD

  GuideReview({
    this.id,
    required this.guideId,
    required this.reviewerName,
    required this.rating,
    required this.reviewText,
    required this.reviewDate,
  });

  factory GuideReview.fromMap(Map<String, dynamic> map) {
    return GuideReview(
      id: map['id'],
      guideId: map['guide_id'],
      reviewerName: map['reviewer_name'],
      rating: (map['rating'] is int) ? (map['rating'] as int).toDouble() : map['rating'],
      reviewText: map['review_text'],
      reviewDate: map['review_date'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'guide_id': guideId,
      'reviewer_name': reviewerName,
      'rating': rating,
      'review_text': reviewText,
      'review_date': reviewDate,
    };
  }
}

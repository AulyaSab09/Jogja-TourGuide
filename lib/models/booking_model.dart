class Booking {
  final int? id;
  final int guideId;
  final String guideName;
  final int people;
  final String date; // YYYY-MM-DD
  final String timeLocal; // HH:mm (WIB)
  final String timeZone; // e.g., WIB/WITA/WIT/London
  final int totalIdr;
  final String? userEmail; // untuk filter per user
  final String? status;    // 'Ongoing' | 'Completed'

  Booking({
    this.id,
    required this.guideId,
    required this.guideName,
    required this.people,
    required this.date,
    required this.timeLocal,
    required this.timeZone,
    required this.totalIdr,
    this.userEmail,
    this.status,
  });

  factory Booking.fromMap(Map<String, dynamic> map) {
    return Booking(
      id: map['id'] as int?,
      guideId: map['guide_id'] as int,
      guideName: map['guide_name'] as String,
      people: map['people'] as int,
      date: map['date'] as String,
      timeLocal: map['time_local'] as String,
      timeZone: map['time_zone'] as String,
      totalIdr: map['total_idr'] as int,
      userEmail: map['user_email'] as String?,
      status: map['status'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'guide_id': guideId,
      'guide_name': guideName,
      'people': people,
      'date': date,
      'time_local': timeLocal,
      'time_zone': timeZone,
      'total_idr': totalIdr,
      'user_email': userEmail,
      'status': status,
    };
  }
}

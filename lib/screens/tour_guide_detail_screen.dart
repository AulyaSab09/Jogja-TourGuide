import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/tour_guide_model.dart';
import '../models/guide_review_model.dart';
import '../models/booking_model.dart';
import '../data/database_helper.dart';
import 'payment_screen.dart';

class TourGuideDetailScreen extends StatefulWidget {
  final TourGuide guide;
  const TourGuideDetailScreen({super.key, required this.guide});

  @override
  State<TourGuideDetailScreen> createState() => _TourGuideDetailScreenState();
}

class _TourGuideDetailScreenState extends State<TourGuideDetailScreen> {
  int _peopleCount = 1;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  String _selectedTz = 'WIB'; // WIB, WITA, WIT, London

  late Future<List<GuideReview>> _reviewsFuture;

  @override
  void initState() {
    super.initState();
    _reviewsFuture = DatabaseHelper().getReviewsByGuideId(widget.guide.id!);
  }

  // helper TZ
  // WIB=UTC+7, WITA=+8, WIT=+9, London≈UTC+0 (abaikan DST utk sederhana)
  final Map<String, int> _tzOffset = {
    'WIB': 7,
    'WITA': 8,
    'WIT': 9,
    'London': 0,
  };

  String _formatConvertedTime(TimeOfDay time, String fromTz, String toTz) {
    final fromOffset = _tzOffset[fromTz]!;
    final toOffset = _tzOffset[toTz]!;
    final diffHours = toOffset - fromOffset;

    final now = DateTime.now();
    final base = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    final converted = base.add(Duration(hours: diffHours));
    return DateFormat('HH:mm').format(converted);
  }

  @override
  Widget build(BuildContext context) {
    final guide = widget.guide;

    return Scaffold(
      appBar: AppBar(
        title: Text(guide.name),
        backgroundColor: Colors.blueAccent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ====== BARIS PERTAMA: FOTO (kiri) + DATA (kanan) ======
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    guide.photo,
                    width: 140,
                    height: 140,
                    fit: BoxFit.scaleDown,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 140,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(guide.name,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            )),
                        const SizedBox(height: 6),
                        Text("Age: ${guide.age}", style: const TextStyle(fontSize: 15)),
                        Text("Languages: ${guide.languages}", style: const TextStyle(fontSize: 15)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.star, color: Colors.amber, size: 18),
                            const SizedBox(width: 4),
                            Text(guide.rating.toStringAsFixed(1),
                                style: const TextStyle(fontWeight: FontWeight.w600)),
                          ],
                        ),
                        const Spacer(),
                        Text("Price: Rp ${guide.price.toString()}",
                            style: const TextStyle(
                                fontWeight: FontWeight.w600, color: Colors.blueGrey)),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // ====== DESKRIPSI DALAM CARD BORDER ======
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(guide.description, style: const TextStyle(fontSize: 15)),
            ),

            const SizedBox(height: 16),

            // ====== REVIEWS ======
            const Text("Reviews", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            FutureBuilder<List<GuideReview>>(
              future: _reviewsFuture,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: Padding(
                    padding: EdgeInsets.all(12),
                    child: CircularProgressIndicator(),
                  ));
                }
                if (snap.hasError) {
                  return Text("Error: ${snap.error}");
                }
                final reviews = snap.data ?? [];
                if (reviews.isEmpty) {
                  return const Text("No reviews yet.");
                }
                return Column(
                  children: reviews.map((r) {
                    return Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: Colors.grey.shade300),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.person, size: 18),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(r.reviewerName,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600, fontSize: 15)),
                                ),
                                const Icon(Icons.star, color: Colors.amber, size: 16),
                                const SizedBox(width: 2),
                                Text(r.rating.toStringAsFixed(1)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(r.reviewDate, style: const TextStyle(color: Colors.black54)),
                            const SizedBox(height: 8),
                            Text(r.reviewText),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),

            const Divider(height: 32),

            // ====== BOOKING FORM ======
            const Text("Booking Form",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            // Jumlah orang
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Number of People"),
                DropdownButton<int>(
                  value: _peopleCount,
                  items: List.generate(10, (i) => i + 1)
                      .map((e) => DropdownMenuItem(value: e, child: Text("$e")))
                      .toList(),
                  onChanged: (v) => setState(() => _peopleCount = v!),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Tanggal booking
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Booking Date"),
                TextButton.icon(
                  icon: const Icon(Icons.calendar_today),
                  label: Text(_selectedDate == null
                      ? "Pick a Date"
                      : DateFormat('dd/MM/yyyy').format(_selectedDate!)),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2026),
                    );
                    if (picked != null) setState(() => _selectedDate = picked);
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Jam booking
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Booking Time (WIB)"),
                TextButton.icon(
                  icon: const Icon(Icons.access_time),
                  label: Text(_selectedTime == null
                      ? "Pick a Time"
                      : _selectedTime!.format(context)),
                  onPressed: () async {
                    final t = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.now(),
                    );
                    if (t != null) setState(() => _selectedTime = t);
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Konversi zona waktu
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Show in Timezone"),
                DropdownButton<String>(
                  value: _selectedTz,
                  items: ['WIB', 'WITA', 'WIT', 'London']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedTz = v!),
                ),
              ],
            ),
            if (_selectedTime != null) ...[
              const SizedBox(height: 6),
              Text(
                "Converted Time (${_selectedTz}): ${_formatConvertedTime(_selectedTime!, 'WIB', _selectedTz)}",
                style: const TextStyle(color: Colors.blueGrey),
              ),
            ],

            const SizedBox(height: 16),

            // Button lanjut ke payment
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  if (_selectedDate == null || _selectedTime == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Please choose date and time.")),
                    );
                    return;
                  }

                  // Hitung total Rupiah sederhana: price * people
                  final totalIdr = guide.price * _peopleCount;

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PaymentScreen(
                        guide: guide,
                        people: _peopleCount,
                        dateStr: DateFormat('yyyy-MM-dd').format(_selectedDate!),
                        timeStr: _selectedTime!.format(context), // WIB local
                        timeZone: _selectedTz,
                        totalIdr: totalIdr,
                      ),
                    ),
                  );
                },
                child: const Text("Continue to Payment",
                    style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

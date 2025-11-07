import 'package:flutter/material.dart';
import '../models/booking_model.dart';

class HistoryDetailScreen extends StatelessWidget {
  final Booking booking;
  const HistoryDetailScreen({super.key, required this.booking});

  Color _statusColor(String s) {
    switch (s) {
      case 'Completed':
        return Colors.green;
      default:
        return Colors.blueAccent;
    }
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(width: 120, child: Text(label, style: const TextStyle(color: Colors.black54))),
          const Text(':  '),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = _statusColor(booking.status ?? 'Ongoing');
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Detail'),
        backgroundColor: Colors.blueAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  const Icon(Icons.receipt_long, size: 28),
                  const SizedBox(width: 8),
                  const Text('Transaction Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: c.withOpacity(.1),
                      border: Border.all(color: c),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(booking.status ?? 'Ongoing', style: TextStyle(color: c, fontWeight: FontWeight.w600)),
                  ),
                ]),
                const Divider(height: 24),
                _row('Guide', booking.guideName),
                _row('People', booking.people.toString()),
                _row('Date', booking.date),
                _row('Time', '${booking.timeLocal} ${booking.timeZone}'),
                _row('Total (IDR)', 'Rp ${booking.totalIdr}'),
                const Spacer(),
                Align(
                  alignment: Alignment.bottomRight,
                  child: Text('Booked by: ${booking.userEmail ?? '-'}', style: const TextStyle(color: Colors.black45)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

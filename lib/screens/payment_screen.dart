import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/tour_guide_model.dart';
import '../models/booking_model.dart';
import '../data/database_helper.dart';
import 'main_navigation.dart'; // ✅ ganti dari history_screen ke main_navigation

class PaymentScreen extends StatefulWidget {
  final TourGuide guide;
  final int people;
  final String dateStr; // YYYY-MM-DD
  final String timeStr; // e.g. 14:30 (WIB)
  final String timeZone; // View TZ user pilih
  final int totalIdr; // base IDR

  const PaymentScreen({
    super.key,
    required this.guide,
    required this.people,
    required this.dateStr,
    required this.timeStr,
    required this.timeZone,
    required this.totalIdr,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _targetCurrency = 'IDR';
  double? _convertedAmount;
  bool _loading = false;
  String? _error;

  final _currencies = ['IDR', 'USD', 'EUR', 'GBP', 'JPY', 'AUD'];

  // ✅ Fungsi konversi mata uang
  Future<void> _convert() async {
    if (_targetCurrency == 'IDR') {
      setState(() => _convertedAmount = widget.totalIdr.toDouble());
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final apiKey = 'baf005c468ce69eb77f80ef0fb56b88c';
      final url = Uri.parse(
          'https://api.exchangerate.host/convert?access_key=$apiKey&from=IDR&to=$_targetCurrency&amount=${widget.totalIdr}');
      final resp = await http.get(url);

      if (resp.statusCode == 200) {
        final json = jsonDecode(resp.body);
        final result = json['result'];

        if (result != null) {
          setState(() {
            _convertedAmount = (result as num).toDouble();
          });
        } else {
          setState(() => _error = 'Conversion rate not found');
        }
      } else {
        setState(() => _error = 'API error: ${resp.statusCode}');
      }
    } catch (e) {
      setState(() => _error = 'Conversion failed: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  // ✅ Fungsi konfirmasi & simpan booking
  Future<void> _confirmAndSave() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('userEmail');
    final username = prefs.getString('username') ?? 'Guest';

    final booking = Booking(
      guideId: widget.guide.id!,
      guideName: widget.guide.name,
      people: widget.people,
      date: widget.dateStr,
      timeLocal: widget.timeStr,
      timeZone: widget.timeZone,
      totalIdr: widget.totalIdr,
      userEmail: email,
      status: 'Ongoing',
    );

    await DatabaseHelper().insertBooking(booking);

    if (!mounted) return;

    // ✅ arahkan ke MainNavigation tab History
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => MainNavigation(
          username: username,
          initialIndex: 1, // langsung buka tab History
        ),
      ),
      (route) => false,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Booking saved successfully!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final guide = widget.guide;
    final idr = widget.totalIdr;
    final converted = _convertedAmount ?? idr.toDouble();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Payment Summary"),
        backgroundColor: Colors.blueAccent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Container(
            width: 380,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.black54, width: 1),
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(
                    color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🧾 Header Struk
                Center(
                  child: Column(
                    children: [
                      const Text(
                        "🏝️ TOUR GUIDE RECEIPT 🏝️",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Transaction Summary",
                        style: TextStyle(
                            color: Colors.grey.shade700, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const Divider(thickness: 1.2, height: 24),

                // Detail Pemesanan
                _infoRow("Guide", guide.name),
                _infoRow("People", widget.people.toString()),
                _infoRow("Date", widget.dateStr),
                _infoRow("Time (WIB)", widget.timeStr),
                _infoRow("Time Zone", widget.timeZone),
                const Divider(thickness: 1.2, height: 28),

                // Total Harga
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Total (IDR)",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    Text("Rp $idr",
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
                const SizedBox(height: 16),

                // Konversi Mata Uang
                Row(
                  children: [
                    const Text("Convert to: ",
                        style: TextStyle(fontSize: 15)),
                    const SizedBox(width: 8),
                    DropdownButton<String>(
                      value: _targetCurrency,
                      items: _currencies
                          .map((c) =>
                              DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (v) => setState(() => _targetCurrency = v!),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _loading ? null : _convert,
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent),
                      child: _loading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white))
                          : const Text("Convert",
                              style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),

                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(_error!, style: const TextStyle(color: Colors.red)),
                ],
                if (_convertedAmount != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    "Converted Total: ${_targetCurrency == 'IDR' ? 'Rp ' : ''}${converted.toStringAsFixed(2)} ${_targetCurrency != 'IDR' ? _targetCurrency : ''}",
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.blueAccent),
                  ),
                ],

                const Divider(thickness: 1.2, height: 32),

                // Tombol Konfirmasi
                Center(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 30, vertical: 14),
                    ),
                    icon: const Icon(Icons.payment, color: Colors.white),
                    label: const Text(
                      "Confirm Payment & Save to History",
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    onPressed: _confirmAndSave,
                  ),
                ),
                const SizedBox(height: 8),
                const Center(
                    child: Text(
                  "💳 This is a demo transaction (no real payment).",
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                )),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Komponen kecil biar layout info rapi
  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
          Text(value,
              style: const TextStyle(fontSize: 15, color: Colors.black87)),
        ],
      ),
    );
  }
}

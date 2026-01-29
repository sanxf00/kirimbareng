import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ReviewRuteBebanPage extends StatefulWidget {
  final Map<String, dynamic> orderPayload;

  const ReviewRuteBebanPage({
    super.key,
    required this.orderPayload,
  });

  @override
  State<ReviewRuteBebanPage> createState() => _ReviewRuteBebanPageState();
}

class _ReviewRuteBebanPageState extends State<ReviewRuteBebanPage> {
  bool _loading = true;
  String? _error;
  Map<String, dynamic>? _review;

  @override
  void initState() {
    super.initState();
    _fetchReview();
  }

  Future<void> _fetchReview() async {
    try {
      final res = await http.post(
        Uri.parse('https://api.yourdomain.com/orders/review'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(widget.orderPayload),
      );

      if (res.statusCode != 200) {
        throw Exception("Gagal memuat review");
      }

      setState(() {
        _review = jsonDecode(res.body);
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(title: const Text("Review Rute & Beban")),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? _buildError()
          : _buildContent(),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_error!, style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _fetchReview,
            child: const Text("Coba Lagi"),
          )
        ],
      ),
    );
  }

  Widget _buildContent() {
    final totalWeight = _review!['total_weight'];
    final totalVolume = _review!['total_volume'];
    final stops = _review!['stop_plan'] as List;

    return Column(
      children: [
        _summaryCard(totalWeight, totalVolume),
        Expanded(child: _stopList(stops)),
        _bottomButton(),
      ],
    );
  }

  Widget _summaryCard(num weight, num volume) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _summaryItem("Total Berat", "$weight kg"),
          _summaryItem("Total Volume", "$volume m³"),
        ],
      ),
    );
  }

  Widget _summaryItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _stopList(List stops) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: stops.length,
      itemBuilder: (_, i) {
        final s = stops[i];
        return Card(
          child: ListTile(
            leading: Icon(
              s['type'] == 'PICKUP' ? Icons.arrow_upward : Icons.arrow_downward,
              color: s['type'] == 'PICKUP' ? Colors.green : Colors.red,
            ),
            title: Text("${s['type']} – ${s['location_name']}"),
            subtitle: Text(s['summary'] ?? ''),
          ),
        );
      },
    );
  }

  Widget _bottomButton() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: () {
              Navigator.pushNamed(context, '/piliharmada');
            },
            child: const Text("Lanjut Pilih Armada"),
          ),
        ),
      ),
    );
  }
}

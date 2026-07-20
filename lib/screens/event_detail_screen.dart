import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/event_model.dart';
import '../services/api_service.dart';
import 'event_form_screen.dart';

class EventDetailScreen extends StatefulWidget {
  final int eventId;
  const EventDetailScreen({super.key, required this.eventId});
  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  EventModel? _event;
  bool _loading = true;
  bool _processing = false;
  int _jumlahTiket = 1;
  String _role = 'user';
  int? _userId;

  @override
  void initState() {
    super.initState();
    _loadUser();
    _fetchDetail();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _role = prefs.getString('user_role') ?? 'user';
      _userId = prefs.getInt('user_id');
    });
  }

  Future<void> _fetchDetail() async {
    setState(() => _loading = true);
    final result = await ApiService.getEventById(widget.eventId);
    if (result['status'] == 'success') {
      setState(() => _event = EventModel.fromJson(result['data']));
    }
    setState(() => _loading = false);
  }

  Future<void> _deleteEvent() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Event'),
        content: const Text('Yakin ingin menghapus event ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm == true) {
      await ApiService.deleteEvent(widget.eventId);
      if (mounted) Navigator.pop(context);
    }
  }

  Future<void> _reservasi() async {
    if (_userId == null) return;
    setState(() => _processing = true);
    try {
      final result = await ApiService.createReservasi(_userId!, widget.eventId, _jumlahTiket);
      if (!mounted) return;
      if (result['status'] == 'success') {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Reservasi Berhasil'),
            content: Text('Kode tiket kamu: ${result['kode_tiket']}\nSimpan kode ini sebagai bukti reservasi.'),
            actions: [
              TextButton(onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              }, child: const Text('OK')),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message'] ?? 'Reservasi gagal'), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_event == null) return const Scaffold(body: Center(child: Text('Event tidak ditemukan.')));

    final e = _event!;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Event'),
        actions: _role == 'admin'
            ? [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () async {
                    await Navigator.push(context, MaterialPageRoute(builder: (_) => EventFormScreen(event: e)));
                    _fetchDetail();
                  },
                ),
                IconButton(icon: const Icon(Icons.delete), onPressed: _deleteEvent),
              ]
            : null,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 200,
              width: double.infinity,
              color: Colors.deepPurple[50],
              child: e.gambar != null && e.gambar!.isNotEmpty
                  ? Image.network(ApiService.getImageUrl(e.gambar), fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(Icons.event, size: 60, color: Colors.deepPurple))
                  : const Icon(Icons.event, size: 60, color: Colors.deepPurple),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.namaEvent, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  _infoRow(Icons.location_on, e.lokasi),
                  _infoRow(Icons.calendar_today, '${e.tanggalEvent}  •  ${e.waktuEvent}'),
                  _infoRow(Icons.confirmation_number, 'Sisa kuota: ${e.sisaKuota} / ${e.kuota}'),
                  const SizedBox(height: 12),
                  Text(e.hargaTiket == 0 ? 'Gratis' : currency.format(e.hargaTiket),
                      style: const TextStyle(fontSize: 20, color: Colors.deepPurple, fontWeight: FontWeight.bold)),
                  const Divider(height: 32),
                  const Text('Deskripsi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  Text(e.deskripsi.isEmpty ? '-' : e.deskripsi, style: const TextStyle(color: Colors.black87, height: 1.5)),
                  const SizedBox(height: 24),
                  if (_role != 'admin' && e.sisaKuota > 0) ...[
                    const Text('Jumlah Tiket', style: TextStyle(fontWeight: FontWeight.bold)),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: _jumlahTiket > 1 ? () => setState(() => _jumlahTiket--) : null,
                        ),
                        Text('$_jumlahTiket', style: const TextStyle(fontSize: 18)),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: _jumlahTiket < e.sisaKuota ? () => setState(() => _jumlahTiket++) : null,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _processing ? null : _reservasi,
                        child: _processing
                            ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Text('Pesan Tiket'),
                      ),
                    ),
                  ] else if (_role != 'admin')
                    const Text('Kuota tiket habis', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 6),
        Expanded(child: Text(text, style: TextStyle(color: Colors.grey[800]))),
      ]),
    );
  }
}

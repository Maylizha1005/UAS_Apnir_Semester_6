import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/event_model.dart';
import '../services/api_service.dart';
import 'event_detail_screen.dart';
import 'event_form_screen.dart';

class EventListScreen extends StatefulWidget {
  const EventListScreen({super.key});
  @override
  State<EventListScreen> createState() => _EventListScreenState();
}

class _EventListScreenState extends State<EventListScreen> {
  List<EventModel> _events = [];
  bool _loading = true;
  String _role = 'user';
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadRole();
    _fetchEvents();
  }

  Future<void> _loadRole() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _role = prefs.getString('user_role') ?? 'user');
  }

  Future<void> _fetchEvents({String? query}) async {
    setState(() => _loading = true);
    try {
      final result = await ApiService.getEvents(query: query);
      if (result['status'] == 'success') {
        final List data = result['data'];
        setState(() => _events = data.map((e) => EventModel.fromJson(e)).toList());
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal memuat data event.'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => _fetchEvents(query: _searchController.text),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Cari event atau lokasi...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      _fetchEvents();
                    },
                  ),
                ),
                onSubmitted: (v) => _fetchEvents(query: v),
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _events.isEmpty
                      ? const Center(child: Text('Belum ada event tersedia.'))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          itemCount: _events.length,
                          itemBuilder: (context, i) {
                            final e = _events[i];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              clipBehavior: Clip.antiAlias,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              child: InkWell(
                                onTap: () async {
                                  await Navigator.push(context, MaterialPageRoute(builder: (_) => EventDetailScreen(eventId: e.id)));
                                  _fetchEvents(query: _searchController.text);
                                },
                                child: Row(
                                  children: [
                                    Container(
                                      width: 100,
                                      height: 100,
                                      color: Colors.deepPurple[50],
                                      child: e.gambar != null && e.gambar!.isNotEmpty
                                          ? Image.network(ApiService.getImageUrl(e.gambar), fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) => const Icon(Icons.event, size: 40, color: Colors.deepPurple))
                                          : const Icon(Icons.event, size: 40, color: Colors.deepPurple),
                                    ),
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.all(12),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(e.namaEvent, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15), maxLines: 1, overflow: TextOverflow.ellipsis),
                                            const SizedBox(height: 4),
                                            Row(children: [
                                              const Icon(Icons.location_on, size: 14, color: Colors.grey),
                                              const SizedBox(width: 4),
                                              Expanded(child: Text(e.lokasi, style: const TextStyle(color: Colors.grey, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis)),
                                            ]),
                                            const SizedBox(height: 4),
                                            Text(e.tanggalEvent, style: const TextStyle(fontSize: 12)),
                                            const SizedBox(height: 6),
                                            Text(
                                              e.hargaTiket == 0 ? 'Gratis' : currency.format(e.hargaTiket),
                                              style: const TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.bold),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
      floatingActionButton: _role == 'admin'
          ? FloatingActionButton.extended(
              icon: const Icon(Icons.add),
              label: const Text('Tambah Event'),
              onPressed: () async {
                await Navigator.push(context, MaterialPageRoute(builder: (_) => const EventFormScreen()));
                _fetchEvents();
              },
            )
          : null,
    );
  }
}

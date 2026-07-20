import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/reservasi_model.dart';
import '../services/api_service.dart';

class ReservasiSayaScreen extends StatefulWidget {
  const ReservasiSayaScreen({super.key});
  @override
  State<ReservasiSayaScreen> createState() => _ReservasiSayaScreenState();
}

class _ReservasiSayaScreenState extends State<ReservasiSayaScreen> {
  List<ReservasiModel> _list = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('user_id');
    final result = await ApiService.getReservasi(userId: userId);
    if (result['status'] == 'success') {
      final List data = result['data'];
      setState(() => _list = data.map((e) => ReservasiModel.fromJson(e)).toList());
    }
    setState(() => _loading = false);
  }

  Future<void> _cancel(ReservasiModel r) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Batalkan Reservasi'),
        content: Text('Batalkan tiket ${r.kodeTiket}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Tidak')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Ya, batalkan', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm == true) {
      await ApiService.cancelReservasi(r.id);
      _fetch();
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    return RefreshIndicator(
      onRefresh: _fetch,
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : _list.isEmpty
              ? ListView(children: const [
                  SizedBox(height: 100),
                  Center(child: Text('Belum ada reservasi tiket.')),
                ])
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _list.length,
                  itemBuilder: (context, i) {
                    final r = _list[i];
                    final isCancelled = r.status == 'cancelled';
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(child: Text(r.namaEvent, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                                Chip(
                                  label: Text(isCancelled ? 'Dibatalkan' : 'Terkonfirmasi', style: const TextStyle(fontSize: 11, color: Colors.white)),
                                  backgroundColor: isCancelled ? Colors.red : Colors.green,
                                  padding: EdgeInsets.zero,
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text('Kode Tiket: ${r.kodeTiket}', style: const TextStyle(fontWeight: FontWeight.w600)),
                            Text('${r.tanggalEvent} • ${r.waktuEvent} • ${r.lokasi}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                            const SizedBox(height: 6),
                            Text('Jumlah: ${r.jumlahTiket} tiket   •   Total: ${currency.format(r.totalHarga)}'),
                            if (!isCancelled) ...[
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  onPressed: () => _cancel(r),
                                  icon: const Icon(Icons.cancel_outlined, color: Colors.red, size: 18),
                                  label: const Text('Batalkan', style: TextStyle(color: Colors.red)),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

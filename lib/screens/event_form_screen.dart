import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/event_model.dart';
import '../services/api_service.dart';

class EventFormScreen extends StatefulWidget {
  final EventModel? event; // null = tambah baru, ada isi = edit
  const EventFormScreen({super.key, this.event});
  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _namaController;
  late TextEditingController _deskripsiController;
  late TextEditingController _lokasiController;
  late TextEditingController _tanggalController;
  late TextEditingController _waktuController;
  late TextEditingController _hargaController;
  late TextEditingController _kuotaController;

  File? _imageFile;
  String? _existingImage;
  bool _loading = false;

  bool get _isEdit => widget.event != null;

  @override
  void initState() {
    super.initState();
    final e = widget.event;
    _namaController = TextEditingController(text: e?.namaEvent ?? '');
    _deskripsiController = TextEditingController(text: e?.deskripsi ?? '');
    _lokasiController = TextEditingController(text: e?.lokasi ?? '');
    _tanggalController = TextEditingController(text: e?.tanggalEvent ?? '');
    _waktuController = TextEditingController(text: e?.waktuEvent ?? '');
    _hargaController = TextEditingController(text: e != null ? e.hargaTiket.toStringAsFixed(0) : '0');
    _kuotaController = TextEditingController(text: e != null ? e.kuota.toString() : '0');
    _existingImage = e?.gambar;
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) setState(() => _imageFile = File(picked.path));
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      _tanggalController.text = '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (picked != null) {
      _waktuController.text = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}:00';
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      String? gambarFileName = _existingImage;
      if (_imageFile != null) {
        final uploadResult = await ApiService.uploadImage(_imageFile!);
        if (uploadResult['status'] == 'success') {
          gambarFileName = uploadResult['filename'];
        }
      }

      final data = {
        'nama_event': _namaController.text.trim(),
        'deskripsi': _deskripsiController.text.trim(),
        'lokasi': _lokasiController.text.trim(),
        'tanggal_event': _tanggalController.text.trim(),
        'waktu_event': _waktuController.text.trim(),
        'harga_tiket': double.tryParse(_hargaController.text) ?? 0,
        'kuota': int.tryParse(_kuotaController.text) ?? 0,
        'gambar': gambarFileName,
      };

      Map<String, dynamic> result;
      if (_isEdit) {
        data['id'] = widget.event!.id;
        result = await ApiService.updateEvent(data);
      } else {
        result = await ApiService.createEvent(data);
      }

      if (!mounted) return;
      if (result['status'] == 'success') {
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message'] ?? 'Gagal menyimpan'), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Event' : 'Tambah Event')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 160,
                  decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(12)),
                  child: _imageFile != null
                      ? ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.file(_imageFile!, fit: BoxFit.cover))
                      : (_existingImage != null && _existingImage!.isNotEmpty)
                          ? ClipRRect(borderRadius: BorderRadius.circular(12),
                              child: Image.network(ApiService.getImageUrl(_existingImage), fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const Icon(Icons.add_photo_alternate, size: 40)))
                          : const Icon(Icons.add_photo_alternate, size: 40, color: Colors.grey),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _namaController,
                decoration: const InputDecoration(labelText: 'Nama Event'),
                validator: (v) => (v == null || v.isEmpty) ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _deskripsiController,
                decoration: const InputDecoration(labelText: 'Deskripsi'),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _lokasiController,
                decoration: const InputDecoration(labelText: 'Lokasi'),
                validator: (v) => (v == null || v.isEmpty) ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _tanggalController,
                readOnly: true,
                onTap: _pickDate,
                decoration: const InputDecoration(labelText: 'Tanggal (YYYY-MM-DD)', suffixIcon: Icon(Icons.calendar_today)),
                validator: (v) => (v == null || v.isEmpty) ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _waktuController,
                readOnly: true,
                onTap: _pickTime,
                decoration: const InputDecoration(labelText: 'Waktu (HH:MM:SS)', suffixIcon: Icon(Icons.access_time)),
                validator: (v) => (v == null || v.isEmpty) ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _hargaController,
                decoration: const InputDecoration(labelText: 'Harga Tiket (0 = gratis)'),
                keyboardType: TextInputType.number,
                validator: (v) => (v == null || v.isEmpty) ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _kuotaController,
                decoration: const InputDecoration(labelText: 'Kuota Tiket'),
                keyboardType: TextInputType.number,
                validator: (v) => (v == null || v.isEmpty) ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _loading ? null : _save,
                child: _loading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text(_isEdit ? 'Simpan Perubahan' : 'Tambah Event'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

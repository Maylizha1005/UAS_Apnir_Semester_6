class EventModel {
  final int id;
  final String namaEvent;
  final String deskripsi;
  final String lokasi;
  final String tanggalEvent;
  final String waktuEvent;
  final double hargaTiket;
  final int kuota;
  final int kuotaTerisi;
  final String? gambar;

  EventModel({
    required this.id,
    required this.namaEvent,
    required this.deskripsi,
    required this.lokasi,
    required this.tanggalEvent,
    required this.waktuEvent,
    required this.hargaTiket,
    required this.kuota,
    required this.kuotaTerisi,
    this.gambar,
  });

  int get sisaKuota => kuota - kuotaTerisi;

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: int.parse(json['id'].toString()),
      namaEvent: json['nama_event'] ?? '',
      deskripsi: json['deskripsi'] ?? '',
      lokasi: json['lokasi'] ?? '',
      tanggalEvent: json['tanggal_event'] ?? '',
      waktuEvent: json['waktu_event'] ?? '',
      hargaTiket: double.parse((json['harga_tiket'] ?? '0').toString()),
      kuota: int.parse((json['kuota'] ?? '0').toString()),
      kuotaTerisi: int.parse((json['kuota_terisi'] ?? '0').toString()),
      gambar: json['gambar'],
    );
  }
}

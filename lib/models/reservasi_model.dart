class ReservasiModel {
  final int id;
  final String kodeTiket;
  final int jumlahTiket;
  final double totalHarga;
  final String status;
  final String namaEvent;
  final String lokasi;
  final String tanggalEvent;
  final String waktuEvent;

  ReservasiModel({
    required this.id,
    required this.kodeTiket,
    required this.jumlahTiket,
    required this.totalHarga,
    required this.status,
    required this.namaEvent,
    required this.lokasi,
    required this.tanggalEvent,
    required this.waktuEvent,
  });

  factory ReservasiModel.fromJson(Map<String, dynamic> json) {
    return ReservasiModel(
      id: int.parse(json['id'].toString()),
      kodeTiket: json['kode_tiket'] ?? '',
      jumlahTiket: int.parse((json['jumlah_tiket'] ?? '0').toString()),
      totalHarga: double.parse((json['total_harga'] ?? '0').toString()),
      status: json['status'] ?? '',
      namaEvent: json['nama_event'] ?? '',
      lokasi: json['lokasi'] ?? '',
      tanggalEvent: json['tanggal_event'] ?? '',
      waktuEvent: json['waktu_event'] ?? '',
    );
  }
}

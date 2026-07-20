<?php
require_once __DIR__ . '/../../config/cors.php';
require_once __DIR__ . '/../../config/database.php';

$database = new Database();
$db = $database->getConnection();

$data = json_decode(file_get_contents("php://input"));

if (empty($data->id)) {
    http_response_code(400);
    echo json_encode(["status" => "error", "message" => "ID event wajib diisi."]);
    exit;
}

$stmt = $db->prepare("UPDATE events SET nama_event=?, deskripsi=?, lokasi=?, tanggal_event=?, waktu_event=?, harga_tiket=?, kuota=?, gambar=? WHERE id=?");
$deskripsi = $data->deskripsi ?? "";
$harga = $data->harga_tiket ?? 0;
$kuota = $data->kuota ?? 0;
$gambar = $data->gambar ?? null;

$stmt->bind_param("sssssdisi", $data->nama_event, $deskripsi, $data->lokasi, $data->tanggal_event, $data->waktu_event, $harga, $kuota, $gambar, $data->id);

if ($stmt->execute()) {
    http_response_code(200);
    echo json_encode(["status" => "success", "message" => "Event berhasil diperbarui."]);
} else {
    http_response_code(500);
    echo json_encode(["status" => "error", "message" => "Gagal memperbarui event."]);
}

<?php
require_once __DIR__ . '/../../config/cors.php';
require_once __DIR__ . '/../../config/database.php';

$database = new Database();
$db = $database->getConnection();

$data = json_decode(file_get_contents("php://input"));

if (empty($data->nama_event) || empty($data->lokasi) || empty($data->tanggal_event) || empty($data->waktu_event)) {
    http_response_code(400);
    echo json_encode(["status" => "error", "message" => "Data event tidak lengkap."]);
    exit;
}

$stmt = $db->prepare("INSERT INTO events (nama_event, deskripsi, lokasi, tanggal_event, waktu_event, harga_tiket, kuota, gambar) VALUES (?, ?, ?, ?, ?, ?, ?, ?)");
$deskripsi = $data->deskripsi ?? "";
$harga = $data->harga_tiket ?? 0;
$kuota = $data->kuota ?? 0;
$gambar = $data->gambar ?? null;

$stmt->bind_param("sssssdis", $data->nama_event, $deskripsi, $data->lokasi, $data->tanggal_event, $data->waktu_event, $harga, $kuota, $gambar);

if ($stmt->execute()) {
    http_response_code(201);
    echo json_encode(["status" => "success", "message" => "Event berhasil ditambahkan.", "id" => $stmt->insert_id]);
} else {
    http_response_code(500);
    echo json_encode(["status" => "error", "message" => "Gagal menambahkan event."]);
}

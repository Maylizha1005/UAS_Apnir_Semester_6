<?php
require_once __DIR__ . '/../../config/cors.php';
require_once __DIR__ . '/../../config/database.php';

$database = new Database();
$db = $database->getConnection();

$data = json_decode(file_get_contents("php://input"));

if (empty($data->user_id) || empty($data->event_id) || empty($data->jumlah_tiket)) {
    http_response_code(400);
    echo json_encode(["status" => "error", "message" => "Data reservasi tidak lengkap."]);
    exit;
}

// Cek kuota event
$stmt = $db->prepare("SELECT harga_tiket, kuota, kuota_terisi FROM events WHERE id = ?");
$stmt->bind_param("i", $data->event_id);
$stmt->execute();
$event = $stmt->get_result()->fetch_assoc();

if (!$event) {
    http_response_code(404);
    echo json_encode(["status" => "error", "message" => "Event tidak ditemukan."]);
    exit;
}

$sisaKuota = $event['kuota'] - $event['kuota_terisi'];
if ($data->jumlah_tiket > $sisaKuota) {
    http_response_code(400);
    echo json_encode(["status" => "error", "message" => "Kuota tiket tidak mencukupi. Sisa kuota: " . $sisaKuota]);
    exit;
}

$totalHarga = $event['harga_tiket'] * $data->jumlah_tiket;
$kodeTiket = 'TKT-' . strtoupper(uniqid());

$db->begin_transaction();
try {
    $stmt = $db->prepare("INSERT INTO reservasi (user_id, event_id, kode_tiket, jumlah_tiket, total_harga, status) VALUES (?, ?, ?, ?, ?, 'confirmed')");
    $stmt->bind_param("iisid", $data->user_id, $data->event_id, $kodeTiket, $data->jumlah_tiket, $totalHarga);
    $stmt->execute();

    $stmt2 = $db->prepare("UPDATE events SET kuota_terisi = kuota_terisi + ? WHERE id = ?");
    $stmt2->bind_param("ii", $data->jumlah_tiket, $data->event_id);
    $stmt2->execute();

    $db->commit();
    http_response_code(201);
    echo json_encode([
        "status" => "success",
        "message" => "Reservasi tiket berhasil.",
        "kode_tiket" => $kodeTiket,
        "total_harga" => $totalHarga
    ]);
} catch (Exception $e) {
    $db->rollback();
    http_response_code(500);
    echo json_encode(["status" => "error", "message" => "Reservasi gagal."]);
}

<?php
require_once __DIR__ . '/../../config/cors.php';
require_once __DIR__ . '/../../config/database.php';

$database = new Database();
$db = $database->getConnection();

$data = json_decode(file_get_contents("php://input"));

if (empty($data->id)) {
    http_response_code(400);
    echo json_encode(["status" => "error", "message" => "ID reservasi wajib diisi."]);
    exit;
}

// Ambil data reservasi untuk kembalikan kuota
$stmt = $db->prepare("SELECT event_id, jumlah_tiket FROM reservasi WHERE id = ?");
$stmt->bind_param("i", $data->id);
$stmt->execute();
$res = $stmt->get_result()->fetch_assoc();

if (!$res) {
    http_response_code(404);
    echo json_encode(["status" => "error", "message" => "Reservasi tidak ditemukan."]);
    exit;
}

$db->begin_transaction();
try {
    $stmt = $db->prepare("UPDATE reservasi SET status='cancelled' WHERE id = ?");
    $stmt->bind_param("i", $data->id);
    $stmt->execute();

    $stmt2 = $db->prepare("UPDATE events SET kuota_terisi = kuota_terisi - ? WHERE id = ?");
    $stmt2->bind_param("ii", $res['jumlah_tiket'], $res['event_id']);
    $stmt2->execute();

    $db->commit();
    http_response_code(200);
    echo json_encode(["status" => "success", "message" => "Reservasi berhasil dibatalkan."]);
} catch (Exception $e) {
    $db->rollback();
    http_response_code(500);
    echo json_encode(["status" => "error", "message" => "Gagal membatalkan reservasi."]);
}

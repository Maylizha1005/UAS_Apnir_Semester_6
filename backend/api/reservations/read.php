<?php
require_once __DIR__ . '/../../config/cors.php';
require_once __DIR__ . '/../../config/database.php';

$database = new Database();
$db = $database->getConnection();

$sql = "SELECT r.id, r.kode_tiket, r.jumlah_tiket, r.total_harga, r.status, r.created_at,
               e.nama_event, e.lokasi, e.tanggal_event, e.waktu_event,
               u.nama AS nama_user, u.email
        FROM reservasi r
        JOIN events e ON r.event_id = e.id
        JOIN users u ON r.user_id = u.id";

if (!empty($_GET['user_id'])) {
    $stmt = $db->prepare($sql . " WHERE r.user_id = ? ORDER BY r.created_at DESC");
    $stmt->bind_param("i", $_GET['user_id']);
    $stmt->execute();
    $result = $stmt->get_result();
} else {
    $result = $db->query($sql . " ORDER BY r.created_at DESC");
}

$data = [];
while ($row = $result->fetch_assoc()) {
    $data[] = $row;
}

http_response_code(200);
echo json_encode(["status" => "success", "data" => $data]);

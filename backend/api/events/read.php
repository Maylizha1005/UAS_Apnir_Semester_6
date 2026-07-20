<?php
require_once __DIR__ . '/../../config/cors.php';
require_once __DIR__ . '/../../config/database.php';

$database = new Database();
$db = $database->getConnection();

// Jika ada parameter id -> ambil 1 event, jika ada parameter q -> pencarian
if (!empty($_GET['id'])) {
    $stmt = $db->prepare("SELECT * FROM events WHERE id = ?");
    $stmt->bind_param("i", $_GET['id']);
    $stmt->execute();
    $result = $stmt->get_result();
    $event = $result->fetch_assoc();

    if ($event) {
        http_response_code(200);
        echo json_encode(["status" => "success", "data" => $event]);
    } else {
        http_response_code(404);
        echo json_encode(["status" => "error", "message" => "Event tidak ditemukan."]);
    }
    exit;
}

if (!empty($_GET['q'])) {
    $keyword = "%" . $_GET['q'] . "%";
    $stmt = $db->prepare("SELECT * FROM events WHERE nama_event LIKE ? OR lokasi LIKE ? ORDER BY tanggal_event ASC");
    $stmt->bind_param("ss", $keyword, $keyword);
    $stmt->execute();
    $result = $stmt->get_result();
} else {
    $result = $db->query("SELECT * FROM events ORDER BY tanggal_event ASC");
}

$events = [];
while ($row = $result->fetch_assoc()) {
    $events[] = $row;
}

http_response_code(200);
echo json_encode(["status" => "success", "data" => $events]);

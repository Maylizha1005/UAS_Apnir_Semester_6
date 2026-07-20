<?php
require_once __DIR__ . '/../../config/cors.php';

// Upload gambar event (multipart/form-data, field: "image")
if ($_SERVER['REQUEST_METHOD'] !== 'POST' || empty($_FILES['image'])) {
    http_response_code(400);
    echo json_encode(["status" => "error", "message" => "File gambar tidak ditemukan."]);
    exit;
}

$allowedTypes = ['image/jpeg', 'image/png', 'image/jpg'];
$file = $_FILES['image'];

if (!in_array($file['type'], $allowedTypes)) {
    http_response_code(400);
    echo json_encode(["status" => "error", "message" => "Format file harus JPG atau PNG."]);
    exit;
}

if ($file['size'] > 2 * 1024 * 1024) {
    http_response_code(400);
    echo json_encode(["status" => "error", "message" => "Ukuran file maksimal 2MB."]);
    exit;
}

$uploadDir = __DIR__ . '/../../uploads/';
if (!is_dir($uploadDir)) {
    mkdir($uploadDir, 0777, true);
}

$ext = pathinfo($file['name'], PATHINFO_EXTENSION);
$fileName = 'event_' . time() . '_' . uniqid() . '.' . $ext;
$targetPath = $uploadDir . $fileName;

if (move_uploaded_file($file['tmp_name'], $targetPath)) {
    http_response_code(201);
    echo json_encode([
        "status" => "success",
        "message" => "Upload berhasil.",
        "filename" => $fileName,
        "url" => "uploads/" . $fileName
    ]);
} else {
    http_response_code(500);
    echo json_encode(["status" => "error", "message" => "Upload gagal."]);
}

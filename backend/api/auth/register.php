<?php
require_once __DIR__ . '/../../config/cors.php';
require_once __DIR__ . '/../../config/database.php';

$database = new Database();
$db = $database->getConnection();

$data = json_decode(file_get_contents("php://input"));

if (empty($data->nama) || empty($data->email) || empty($data->password)) {
    http_response_code(400);
    echo json_encode(["status" => "error", "message" => "Nama, email, dan password wajib diisi."]);
    exit;
}

if (!filter_var($data->email, FILTER_VALIDATE_EMAIL)) {
    http_response_code(400);
    echo json_encode(["status" => "error", "message" => "Format email tidak valid."]);
    exit;
}

if (strlen($data->password) < 6) {
    http_response_code(400);
    echo json_encode(["status" => "error", "message" => "Password minimal 6 karakter."]);
    exit;
}

// Cek email sudah terdaftar
$stmt = $db->prepare("SELECT id FROM users WHERE email = ?");
$stmt->bind_param("s", $data->email);
$stmt->execute();
if ($stmt->get_result()->num_rows > 0) {
    http_response_code(409);
    echo json_encode(["status" => "error", "message" => "Email sudah terdaftar."]);
    exit;
}
$stmt->close();

$hashedPassword = password_hash($data->password, PASSWORD_DEFAULT);
$role = "user";

$stmt = $db->prepare("INSERT INTO users (nama, email, password, role) VALUES (?, ?, ?, ?)");
$stmt->bind_param("ssss", $data->nama, $data->email, $hashedPassword, $role);

if ($stmt->execute()) {
    http_response_code(201);
    echo json_encode(["status" => "success", "message" => "Registrasi berhasil."]);
} else {
    http_response_code(500);
    echo json_encode(["status" => "error", "message" => "Registrasi gagal."]);
}
$stmt->close();

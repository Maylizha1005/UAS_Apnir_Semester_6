<?php
require_once __DIR__ . '/../../config/cors.php';
require_once __DIR__ . '/../../config/database.php';

$database = new Database();
$db = $database->getConnection();

$data = json_decode(file_get_contents("php://input"));

if (empty($data->email) || empty($data->password)) {
    http_response_code(400);
    echo json_encode(["status" => "error", "message" => "Email dan password wajib diisi."]);
    exit;
}

$stmt = $db->prepare("SELECT id, nama, email, password, role FROM users WHERE email = ?");
$stmt->bind_param("s", $data->email);
$stmt->execute();
$result = $stmt->get_result();

if ($result->num_rows === 0) {
    http_response_code(401);
    echo json_encode(["status" => "error", "message" => "Email atau password salah."]);
    exit;
}

$user = $result->fetch_assoc();

if (!password_verify($data->password, $user['password'])) {
    http_response_code(401);
    echo json_encode(["status" => "error", "message" => "Email atau password salah."]);
    exit;
}

// Token sederhana (tanpa JWT library eksternal) untuk kebutuhan praktikum
$token = base64_encode($user['id'] . ":" . $user['email'] . ":" . time());

unset($user['password']);

http_response_code(200);
echo json_encode([
    "status" => "success",
    "message" => "Login berhasil.",
    "token" => $token,
    "user" => $user
]);
$stmt->close();

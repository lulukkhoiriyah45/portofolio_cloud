<?php

require_once __DIR__ . '/config/database.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    header('Location: index.php');
    exit;
}

$nama = trim($_POST['nama'] ?? '');
$email = trim($_POST['email'] ?? '');
$subjek = trim($_POST['subjek'] ?? '');
$pesan = trim($_POST['pesan'] ?? '');

if ($nama === '' || $email === '' || $subjek === '' || $pesan === '') {
    header('Location: index.php?status=error#contact');
    exit;
}

if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    header('Location: index.php?status=invalid_email#contact');
    exit;
}

try {
    $sql = "INSERT INTO contacts (nama, email, subjek, pesan)
            VALUES (:nama, :email, :subjek, :pesan)";

    $stmt = $pdo->prepare($sql);

    $stmt->execute([
        ':nama' => $nama,
        ':email' => $email,
        ':subjek' => $subjek,
        ':pesan' => $pesan
    ]);

    header('Location: index.php?status=success#contact');
    exit;

} catch (PDOException $e) {
    error_log($e->getMessage());
    header('Location: index.php?status=error#contact');
    exit;
}

<?php
// Set headers to indicate JSON response and prevent caching
header('Content-Type: application/json');
header('Cache-Control: no-cache, must-revalidate');

// --- Database Configuration (Update these values) ---
$servername = "localhost";
$username = "root";     // Your MySQL username
$password = ""; // Your MySQL password
$dbname = "epc_db"; // Your database name

// --- 1. Get the EPC value from the GET request ---
// The Delphi code sends: http://your-server.com/api/epc_scan?epc=...
$epc_code = $_GET['epc'] ?? null; // Use null-coalescing for safety

if($epc_code==null){
   echo "selamat datang di api pembacaan kartu";
   exit;
}

// Check if EPC data is missing
if (empty($epc_code)) {
    http_response_code(400); // Bad Request
    echo json_encode(["status" => "error", "message" => "EPC code is required."]);
    exit();
}

// --- 2. Database Connection ---
$conn = new mysqli($servername, $username, $password, $dbname);

// Check connection
if ($conn->connect_error) {
    // Log the error but return a generic message for security
    error_log("Connection failed: " . $conn->connect_error);
    http_response_code(500); // Internal Server Error
    echo json_encode(["status" => "error", "message" => "Database connection failed."]);
    exit();
}

// --- 3. Prepare and Execute the SQL Insert Statement ---
// Use prepared statements to prevent SQL injection (CRITICAL SECURITY STEP)
$sql = "INSERT INTO rfid_scans (id,epc_code) VALUES (?,?)";
$stmt = $conn->prepare($sql);

if ($stmt === false) {
    error_log("SQL Prepare failed: " . $conn->error);
    http_response_code(500);
    echo json_encode(["status" => "error", "message" => "Failed to prepare statement."]);
    $conn->close();
    exit();
}

// 's' means the parameter is a string
$id = generate_uuid_v4();

$stmt->bind_param("ss",$id, $epc_code); 

if ($stmt->execute()) {
    // --- 4. Success Response ---
    http_response_code(200); // OK
    echo json_encode([
        "status" => "success", 
        "message" => "EPC saved successfully.",
        "epc" => $epc_code,
        "id" => $id // Return the new record ID
    ]);
} else {
    // --- Error Response ---
    error_log("SQL Execute failed: " . $stmt->error);
    http_response_code(500); // Internal Server Error
    echo json_encode(["status" => "error", "message" => "Failed to save EPC to database."]);
}

// --- 5. Close Connection ---
$stmt->close();
$conn->close();

function generate_uuid_v4() {
    // Generate 16 bytes (128 bits) of random data
    $data = random_bytes(16);
    
    // Set version to 0100 (4) and variant to 10xx (RFC 4122)
    $data[6] = chr(ord($data[6]) & 0x0f | 0x40); // set version to 0100
    $data[8] = chr(ord($data[8]) & 0x3f | 0x80); // set variant to 10xx

    // Format the bytes into the standard 8-4-4-4-12 string structure
    return vsprintf('%s%s-%s-%s-%s-%s%s%s', str_split(bin2hex($data), 4));
}

?>

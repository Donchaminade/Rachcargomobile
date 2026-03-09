<?php
class Response {
    public static function json($status, $success, $message, $data = null) {
        // Nettoyer tout output parasite précédent
        if (ob_get_length()) ob_clean();

        http_response_code($status);
        header('Content-Type: application/json; charset=utf-8');

        $response = [
            'success' => $success,
            'message' => $message
        ];

        if ($data !== null) {
            $response['data'] = $data;
        }

        echo json_encode($response, JSON_UNESCAPED_UNICODE);
        exit;
    }
}

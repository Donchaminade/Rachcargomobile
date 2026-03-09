<?php
class JwtHelper {
    private static $secret = "votre_cle_secrete_hyper_securisee_1234!";

    public static function encode($payload) {
        $header = json_encode(['typ' => 'JWT', 'alg' => 'HS256']);
        $base64UrlHeader = str_replace(['+', '/', '='], ['-', '_', ''], base64_encode($header));
        $base64UrlPayload = str_replace(['+', '/', '='], ['-', '_', ''], base64_encode(json_encode($payload)));
        $signature = hash_hmac('sha256', $base64UrlHeader . "." . $base64UrlPayload, self::$secret, true);
        $base64UrlSignature = str_replace(['+', '/', '='], ['-', '_', ''], base64_encode($signature));
        return $base64UrlHeader . "." . $base64UrlPayload . "." . $base64UrlSignature;
    }

    public static function decode($jwt) {
        $tokenParts = explode('.', $jwt);
        if (count($tokenParts) != 3) {
            return false;
        }
        $header = base64_decode(str_replace(['-', '_'], ['+', '/'], $tokenParts[0]));
        $payload = base64_decode(str_replace(['-', '_'], ['+', '/'], $tokenParts[1]));
        $signature_provided = $tokenParts[2];

        $payloadDecoded = json_decode($payload);
        if(!isset($payloadDecoded->exp)) return false;

        $expiration = $payloadDecoded->exp;
        $is_token_expired = ($expiration - time()) < 0;

        $base64UrlHeader = str_replace(['+', '/', '='], ['-', '_', ''], base64_encode($header));
        $base64UrlPayload = str_replace(['+', '/', '='], ['-', '_', ''], base64_encode($payload));
        $signature = hash_hmac('sha256', $base64UrlHeader . "." . $base64UrlPayload, self::$secret, true);
        $base64UrlSignature = str_replace(['+', '/', '='], ['-', '_', ''], base64_encode($signature));

        $is_signature_valid = ($base64UrlSignature === $signature_provided);

        if ($is_token_expired || !$is_signature_valid) {
            return false;
        } else {
            return $payloadDecoded;
        }
    }
    
    public static function getBearerToken() {
        $headers = '';
        if (isset($_SERVER['Authorization'])) {
            $headers = trim($_SERVER["Authorization"]);
        } else if (isset($_SERVER['HTTP_AUTHORIZATION'])) {
            $headers = trim($_SERVER["HTTP_AUTHORIZATION"]);
        } elseif (function_exists('apache_request_headers')) {
            $requestHeaders = apache_request_headers();
            $requestHeaders = array_combine(array_map('ucwords', array_keys($requestHeaders)), array_values($requestHeaders));
            if (isset($requestHeaders['Authorization'])) {
                $headers = trim($requestHeaders['Authorization']);
            }
        }
        if (!empty($headers)) {
            if (preg_match('/Bearer\s(\S+)/', $headers, $matches)) {
                return $matches[1];
            }
        }
        return null;
    }

    public static function enforceAuthentication() {
        $token = self::getBearerToken();
        if(!$token) {
            Response::json(401, false, "Accès refusé. Token manquant.");
        }
        $decoded = self::decode($token);
        if(!$decoded) {
            Response::json(401, false, "Accès refusé. Token invalide ou expiré.");
        }
        return $decoded;
    }

    public static function enforceAdmin() {
        $decoded = self::enforceAuthentication();
        if($decoded->data->role !== 'admin') {
            Response::json(403, false, "Accès refusé. Droits d'administrateur requis.");
        }
        return $decoded;
    }

    public static function enforceAdminOrManager() {
        $decoded = self::enforceAuthentication();
        if($decoded->data->role !== 'admin' && $decoded->data->role !== 'gestionnaire') {
            Response::json(403, false, "Accès refusé. Droits insuffisants.");
        }
        return $decoded;
    }
}
?>

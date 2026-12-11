<?php

namespace App\Services;

use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

class FirebaseCloudMessaging
{
    public function send(array $tokens, string $title, string $body, array $data = []): void
    {
        $tokens = array_values(array_unique(array_filter($tokens)));
        $credentialsPath = (string) config('services.firebase.credentials');

        if ($tokens === [] || $credentialsPath === '' || !is_file($credentialsPath)) {
            return;
        }

        try {
            $credentials = json_decode((string) file_get_contents($credentialsPath), true, 512, JSON_THROW_ON_ERROR);
            $accessToken = $this->accessToken($credentials);
            $projectId = $credentials['project_id'] ?? null;

            if (!$projectId || !$accessToken) {
                return;
            }

            foreach ($tokens as $token) {
                $response = Http::withToken($accessToken)
                    ->post("https://fcm.googleapis.com/v1/projects/{$projectId}/messages:send", [
                        'message' => [
                            'token' => $token,
                            'notification' => [
                                'title' => $title,
                                'body' => $body,
                            ],
                            'data' => array_map('strval', $data),
                            'android' => [
                                'priority' => 'high',
                                'notification' => [
                                    'channel_id' => 'sipahal_updates',
                                ],
                            ],
                        ],
                    ]);


                if ($response->status() === 404 || $response->status() === 400) {
                    Log::warning('FCM menolak token perangkat.', [
                        'status' => $response->status(),
                        'response' => $response->json(),
                    ]);
                }
            }
        } catch (\Throwable $error) {
            Log::error('Pengiriman FCM gagal.', ['error' => $error->getMessage()]);
        }
    }

    private function accessToken(array $credentials): ?string
    {
        $now = time();
        $header = $this->base64Url(json_encode(['alg' => 'RS256', 'typ' => 'JWT']));
        $claim = $this->base64Url(json_encode([
            'iss' => $credentials['client_email'] ?? '',
            'scope' => 'https://www.googleapis.com/auth/firebase.messaging',
            'aud' => 'https://oauth2.googleapis.com/token',
            'iat' => $now,
            'exp' => $now + 3600,
        ]));
        $unsigned = "{$header}.{$claim}";

        if (!openssl_sign($unsigned, $signature, $credentials['private_key'] ?? '', OPENSSL_ALGO_SHA256)) {
            return null;
        }

        $jwt = $unsigned . '.' . $this->base64Url($signature);
        $response = Http::asForm()->post('https://oauth2.googleapis.com/token', [
            'grant_type' => 'urn:ietf:params:oauth:grant-type:jwt-bearer',
            'assertion' => $jwt,
        ]);

        return $response->successful() ? $response->json('access_token') : null;
    }

    private function base64Url(string $value): string
    {
        return rtrim(strtr(base64_encode($value), '+/', '-_'), '=');
    }
}

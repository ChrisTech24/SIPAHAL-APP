<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Support\SipahalFormatter;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class AuthController extends Controller
{
    public function login(Request $request)
    {
        $request->validate([
            'email' => ['nullable', 'email', 'required_without_all:areaId,area_id'],
            'areaId' => ['nullable', 'string'],
            'area_id' => ['nullable', 'string'],
            'role' => ['nullable', 'string'],
            'password' => ['required', 'string'],
        ]);

        $areaId = trim((string) ($request->input('areaId') ?? $request->input('area_id') ?? ''));
        $email = strtolower(trim((string) ($request->input('email') ?? '')));

        if ($email !== '') {
            $user = User::where('email', $email)->first();
        } elseif ($areaId !== '') {
            $role = strtolower(trim((string) ($request->input('role') ?? 'admin')));
            $user = User::where('role', $role)
                ->where('area_id', $areaId)
                ->where('is_active', true)
                ->orderBy('id')
                ->first();
        } else {
            $user = null;
        }

        if (!$user || !Hash::check($request->password, $user->password)) {
            return response()->json([
                'message' => $areaId !== '' && $email === ''
                    ? 'Kata sandi salah atau admin untuk wilayah tersebut belum terdaftar.'
                    : 'Email atau kata sandi salah.',
            ], 401);
        }

        if (!($user->is_active ?? true)) {
            return response()->json(['message' => 'Akun ini sedang dinonaktifkan oleh admin.'], 403);
        }

        $token = $user->createToken('sipahal-mobile')->plainTextToken;

        return response()->json([
            'token' => $token,
            'user' => SipahalFormatter::user($user),
        ]);
    }

    public function register(Request $request)
    {
        $request->validate([
            'name' => ['required', 'string', 'min:2', 'max:120'],
            'email' => ['required', 'email', 'unique:users,email'],
            'phone' => ['required', 'string', 'min:6', 'max:30'],
            'password' => ['required', 'string', 'min:6'],
        ]);

        $user = User::create([
            'id' => 'u-' . Str::uuid(),
            'name' => trim($request->name),
            'email' => strtolower(trim($request->email)),
            'phone' => trim($request->phone),
            'role' => 'warga',
            'is_active' => true,
            'password' => Hash::make($request->password),
        ]);

        $token = $user->createToken('sipahal-mobile')->plainTextToken;

        return response()->json([
            'token' => $token,
            'user' => SipahalFormatter::user($user),
        ], 201);
    }

    public function me(Request $request)
    {
        $user = $request->user();
        if (!($user->is_active ?? true)) {
            return response()->json(['message' => 'Akun ini sedang dinonaktifkan oleh admin.'], 403);
        }

        return response()->json([
            'user' => SipahalFormatter::user($user),
        ]);
    }

    public function logout(Request $request)
    {
        $request->user()?->currentAccessToken()?->delete();
        DB::table('device_tokens')->where('user_id', $request->user()?->id)->delete();
        return response()->json(['message' => 'Berhasil keluar.']);
    }

    public function registerDeviceToken(Request $request)
    {
        $data = $request->validate([
            'token' => ['required', 'string', 'max:4096'],
        ]);

        DB::table('device_tokens')->updateOrInsert(
            ['token' => $data['token']],
            [
                'user_id' => $request->user()->id,
                'updated_at' => now(),
                'created_at' => now(),
            ],
        );

        return response()->json(['message' => 'Token perangkat berhasil didaftarkan.']);
    }

    public function removeDeviceToken(Request $request)
    {
        $request->validate([
            'token' => ['required', 'string', 'max:4096'],
        ]);

        DB::table('device_tokens')
            ->where('user_id', $request->user()->id)
            ->where('token', $request->input('token'))
            ->delete();

        return response()->json(['message' => 'Token perangkat berhasil dihapus.']);
    }

    public function officers(Request $request)
    {
        $query = User::where('role', 'petugas')
            ->where('is_active', true);

        if ($request->user()?->role === 'admin' && $request->user()->area_id) {
            $query->where('area_id', $request->user()->area_id);
        }

        $officers = $query
            ->orderBy('name')
            ->get()
            ->map(fn ($u) => SipahalFormatter::user($u))
            ->values();

        return response()->json(['data' => $officers]);
    }
}
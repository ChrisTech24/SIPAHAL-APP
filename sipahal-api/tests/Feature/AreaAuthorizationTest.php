<?php

namespace Tests\Feature;

use App\Models\Area;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class AreaAuthorizationTest extends TestCase
{
    use RefreshDatabase;

    private User $wargaA;
    private User $wargaB;
    private User $adminA;
    private User $adminB;
    private User $petugasA1;
    private User $petugasA2;
    private User $petugasB;

    protected function setUp(): void
    {
        parent::setUp();

        Area::create([
            'id' => 'area-a',
            'name' => 'Kecamatan A',
            'city' => 'Batam',
            'district' => 'Kecamatan A',
        ]);

        Area::create([
            'id' => 'area-b',
            'name' => 'Kecamatan B',
            'city' => 'Batam',
            'district' => 'Kecamatan B',
        ]);

        $this->wargaA = $this->createUser('u-warga-a', 'Warga A', 'warga.a@sipahal.com', 'warga', 'area-a');
        $this->wargaB = $this->createUser('u-warga-b', 'Warga B', 'warga.b@sipahal.com', 'warga', 'area-b');
        $this->adminA = $this->createUser('u-admin-a', 'Admin A', 'admin.a@sipahal.com', 'admin', 'area-a');
        $this->adminB = $this->createUser('u-admin-b', 'Admin B', 'admin.b@sipahal.com', 'admin', 'area-b');
        $this->petugasA1 = $this->createUser('u-petugas-a1', 'Petugas A1', 'petugas.a1@sipahal.com', 'petugas', 'area-a');
        $this->petugasA2 = $this->createUser('u-petugas-a2', 'Petugas A2', 'petugas.a2@sipahal.com', 'petugas', 'area-a');
        $this->petugasB = $this->createUser('u-petugas-b', 'Petugas B', 'petugas.b@sipahal.com', 'petugas', 'area-b');
    }

    private function createUser(
        string $id,
        string $name,
        string $email,
        string $role,
        string $areaId
    ): User {
        return User::create([
            'id' => $id,
            'name' => $name,
            'email' => $email,
            'phone' => '081200000000',
            'role' => $role,
            'area_id' => $areaId,
            'is_active' => true,
            'password' => Hash::make('secret123'),
        ]);
    }

    private function seedReport(
        string $id,
        User $reporter,
        string $areaId,
        string $status = 'menunggu',
        ?User $assignedOfficer = null
    ): void {
        $now = now();

        DB::table('reports')->insert([
            'id' => $id,
            'display_id' => 'SPH-' . strtoupper(substr($id, -4)),
            'reporter_id' => $reporter->id,
            'reporter_name' => $reporter->name,
            'area_id' => $areaId,
            'city' => 'Batam',
            'district' => $areaId === 'area-a' ? 'Kecamatan A' : 'Kecamatan B',
            'street' => 'Jalan Merdeka',
            'landmark' => 'Depan kantor kelurahan',
            'location_text' => 'Depan kantor kelurahan',
            'latitude' => 1.1301,
            'longitude' => 104.0529,
            'category' => 'Sampah rumah tangga',
            'description' => 'Tumpukan sampah di pinggir jalan utama.',
            'status' => $status,
            'rejection_reason' => null,
            'assigned_officer_id' => $assignedOfficer?->id,
            'assigned_officer_name' => $assignedOfficer?->name,
            'photo_data' => null,
            'assignment_json' => null,
            'created_at' => $now,
            'updated_at' => $now,
        ]);
    }

    public function test_areas_endpoint_returns_seeded_areas(): void
    {
        Sanctum::actingAs($this->wargaA);

        $response = $this->getJson('/api/areas');

        $response->assertOk()
            ->assertJsonCount(2, 'data')
            ->assertJsonFragment([
                'id' => 'area-a',
                'name' => 'Kecamatan A',
                'city' => 'Batam',
                'district' => 'Kecamatan A',
            ])
            ->assertJsonFragment([
                'id' => 'area-b',
                'name' => 'Kecamatan B',
                'city' => 'Batam',
                'district' => 'Kecamatan B',
            ]);
    }

    public function test_admin_only_sees_reports_and_officers_in_own_area(): void
    {
        $this->seedReport('rep-area-a', $this->wargaA, 'area-a');
        $this->seedReport('rep-area-b', $this->wargaB, 'area-b');

        Sanctum::actingAs($this->adminA);

        $this->getJson('/api/reports')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', 'rep-area-a')
            ->assertJsonPath('data.0.areaId', 'area-a');

        $officersA = $this->getJson('/api/officers')->assertOk()->json('data');
        $this->assertEqualsCanonicalizing(
            ['u-petugas-a1', 'u-petugas-a2'],
            array_column($officersA, 'uid')
        );

        Sanctum::actingAs($this->adminB);

        $this->getJson('/api/reports')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', 'rep-area-b')
            ->assertJsonPath('data.0.areaId', 'area-b');

        $officersB = $this->getJson('/api/officers')->assertOk()->json('data');
        $this->assertSame(['u-petugas-b'], array_column($officersB, 'uid'));
    }

    public function test_admin_can_verify_and_assign_same_area_report_to_same_area_officer(): void
    {
        Sanctum::actingAs($this->wargaA);

        $created = $this->postJson('/api/reports', [
            'areaId' => 'area-a',
            'city' => 'Batam',
            'district' => 'Kecamatan A',
            'street' => 'Jalan Sudirman',
            'landmark' => 'Dekat halte',
            'locationText' => 'Dekat halte',
            'latitude' => 1.1234,
            'longitude' => 104.0567,
            'category' => 'Sampah plastik',
            'description' => 'Sampah plastik menumpuk di trotoar.',
        ]);

        $created->assertCreated()
            ->assertJsonPath('data.areaId', 'area-a')
            ->assertJsonPath('data.city', 'Batam')
            ->assertJsonPath('data.district', 'Kecamatan A')
            ->assertJsonPath('data.street', 'Jalan Sudirman')
            ->assertJsonPath('data.landmark', 'Dekat halte');

        $reportId = $created->json('data.id');

        Sanctum::actingAs($this->adminA);

        $this->patchJson("/api/reports/{$reportId}/verify")
            ->assertOk()
            ->assertJsonPath('data.status', 'terverifikasi');

        $this->patchJson("/api/reports/{$reportId}/assign", [
            'officerId' => $this->petugasA1->id,
        ])
            ->assertOk()
            ->assertJsonPath('data.status', 'ditugaskan')
            ->assertJsonPath('data.assignedOfficerId', $this->petugasA1->id);
    }

    public function test_admin_cannot_verify_reject_or_assign_report_from_another_area(): void
    {
        $this->seedReport('rep-area-a', $this->wargaA, 'area-a');

        Sanctum::actingAs($this->adminB);

        $this->patchJson('/api/reports/rep-area-a/verify')
            ->assertForbidden();

        $this->patchJson('/api/reports/rep-area-a/reject', [
            'reason' => 'Ditolak oleh admin area lain',
        ])->assertForbidden();

        $this->patchJson('/api/reports/rep-area-a/assign', [
            'officerId' => $this->petugasB->id,
        ])->assertForbidden();

        $this->patchJson('/api/reports/rep-area-a/assign', [
            'officerId' => $this->petugasA1->id,
        ])->assertForbidden();

        $report = DB::table('reports')->where('id', 'rep-area-a')->first();
        $this->assertSame('menunggu', $report->status);
        $this->assertNull($report->assigned_officer_id);
    }

    public function test_admin_cannot_assign_officer_from_another_area(): void
    {
        $this->seedReport('rep-area-a', $this->wargaA, 'area-a', 'terverifikasi');

        Sanctum::actingAs($this->adminA);

        $this->patchJson('/api/reports/rep-area-a/assign', [
            'officerId' => $this->petugasB->id,
        ])
            ->assertStatus(422)
            ->assertJsonPath('message', 'Petugas harus berasal dari area laporan.');

        $report = DB::table('reports')->where('id', 'rep-area-a')->first();
        $this->assertSame('terverifikasi', $report->status);
        $this->assertNull($report->assigned_officer_id);
    }

    public function test_petugas_only_sees_and_updates_assigned_reports(): void
    {
        $this->seedReport('rep-assigned-a1', $this->wargaA, 'area-a', 'ditugaskan', $this->petugasA1);

        Sanctum::actingAs($this->petugasA2);

        $this->getJson('/api/reports')
            ->assertOk()
            ->assertJsonCount(0, 'data');

        $this->patchJson('/api/reports/rep-assigned-a1/start')
            ->assertForbidden();

        $this->patchJson('/api/reports/rep-assigned-a1/complete', [
            'note' => 'Dicoba petugas lain',
        ])->assertForbidden();

        Sanctum::actingAs($this->petugasB);

        $this->getJson('/api/reports')
            ->assertOk()
            ->assertJsonCount(0, 'data');

        $this->patchJson('/api/reports/rep-assigned-a1/start')
            ->assertForbidden();

        Sanctum::actingAs($this->petugasA1);

        $this->getJson('/api/reports')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', 'rep-assigned-a1');

        $this->patchJson('/api/reports/rep-assigned-a1/start')
            ->assertOk()
            ->assertJsonPath('data.status', 'dikerjakan');

        $this->patchJson('/api/reports/rep-assigned-a1/complete', [
            'note' => 'Area sudah dibersihkan.',
        ])
            ->assertOk()
            ->assertJsonPath('data.status', 'selesai');
    }

    public function test_warga_only_sees_own_reports_and_cannot_run_admin_or_petugas_actions(): void
    {
        $this->seedReport('rep-warga-a', $this->wargaA, 'area-a');
        $this->seedReport('rep-warga-b', $this->wargaB, 'area-b');

        Sanctum::actingAs($this->wargaA);

        $this->getJson('/api/reports')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', 'rep-warga-a');

        $this->patchJson('/api/reports/rep-warga-a/verify')->assertForbidden();
        $this->patchJson('/api/reports/rep-warga-a/reject', ['reason' => 'Test'])->assertForbidden();
        $this->patchJson('/api/reports/rep-warga-a/assign', ['officerId' => $this->petugasA1->id])->assertForbidden();
        $this->patchJson('/api/reports/rep-warga-a/start')->assertForbidden();
        $this->patchJson('/api/reports/rep-warga-a/complete', ['note' => 'Test'])->assertForbidden();
    }

    public function test_store_auto_resolves_area_formats_wib_timestamp_and_normalizes_photo_url(): void
    {
        Area::create([
            'id' => 'tpi-bukit-bestari',
            'name' => 'Bukit Bestari',
            'city' => 'Tanjungpinang',
            'district' => 'Bukit Bestari',
        ]);

        Sanctum::actingAs($this->wargaA);

        $response = $this->postJson('/api/reports', [
            'city' => 'Tanjung Pinang',
            'district' => 'Bukit Bestari',
            'street' => 'Jalan Dompak',
            'landmark' => 'Dekat bundaran',
            'locationText' => 'Dekat bundaran',
            'latitude' => 0.9165,
            'longitude' => 104.4550,
            'category' => 'Sampah rumah tangga',
            'description' => 'Tumpukan sampah di pinggir jalan Dompak.',
            'photoData' => 'http://localhost/storage/reports/sample.jpg',
        ]);

        $response->assertCreated()
            ->assertJsonPath('data.areaId', 'tpi-bukit-bestari');

        $createdAt = (string) $response->json('data.createdAt');
        $this->assertStringEndsWith('+07:00', $createdAt);

        $photoUrl = (string) $response->json('data.photoData');
        $this->assertStringEndsWith('/api/reports/photos/sample.jpg', $photoUrl);
    }

    public function test_areas_is_public_and_admin_can_login_by_area_with_manual_password(): void
    {
        $this->getJson('/api/areas')
            ->assertOk()
            ->assertJsonCount(2, 'data');

        $this->postJson('/api/auth/login', [
            'areaId' => 'area-a',
            'role' => 'admin',
            'password' => 'wrong-password',
        ])->assertUnauthorized();

        $this->postJson('/api/auth/login', [
            'areaId' => 'area-a',
            'role' => 'admin',
            'password' => 'secret123',
        ])
            ->assertOk()
            ->assertJsonPath('user.uid', $this->adminA->id)
            ->assertJsonPath('user.areaId', 'area-a')
            ->assertJsonPath('user.role', 'admin')
            ->assertJsonStructure(['token', 'user']);
    }
}

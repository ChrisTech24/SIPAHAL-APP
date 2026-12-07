<?php

namespace Database\Seeders;

use App\Models\Area;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        $areas = [
            ['id' => 'area-a', 'name' => 'Kecamatan A', 'city' => 'Batam', 'district' => 'Kecamatan A'],
            ['id' => 'area-b', 'name' => 'Kecamatan B', 'city' => 'Batam', 'district' => 'Kecamatan B'],
            ['id' => 'tpi-bukit-bestari', 'name' => 'Bukit Bestari', 'city' => 'Tanjungpinang', 'district' => 'Bukit Bestari'],
            ['id' => 'tpi-barat', 'name' => 'Tanjungpinang Barat', 'city' => 'Tanjungpinang', 'district' => 'Tanjungpinang Barat'],
            ['id' => 'tpi-kota', 'name' => 'Tanjungpinang Kota', 'city' => 'Tanjungpinang', 'district' => 'Tanjungpinang Kota'],
            ['id' => 'tpi-timur', 'name' => 'Tanjungpinang Timur', 'city' => 'Tanjungpinang', 'district' => 'Tanjungpinang Timur'],
        ];

        foreach ($areas as $area) {
            Area::updateOrCreate(['id' => $area['id']], $area);
        }

        $accounts = [
            [
                'id' => 'u-warga',
                'name' => 'Ayu Lestari',
                'email' => 'warga@sipahal.com',
                'phone' => '0812-7000-1122',
                'role' => 'warga',
                'area_id' => 'area-a',
                'is_active' => true,
                'password' => Hash::make('warga123'),
            ],
            [
                'id' => 'u-petugas',
                'name' => 'Andri Saputra',
                'email' => 'petugas@sipahal.com',
                'phone' => '0813-5500-7788',
                'role' => 'petugas',
                'area_id' => 'area-a',
                'is_active' => true,
                'password' => Hash::make('petugas123'),
            ],
            [
                'id' => 'u-petugas-2',
                'name' => 'Rina Marlina',
                'email' => 'rina@sipahal.com',
                'phone' => '0813-5500-9900',
                'role' => 'petugas',
                'area_id' => 'area-a',
                'is_active' => true,
                'password' => Hash::make('petugas123'),
            ],
            [
                'id' => 'u-petugas-b',
                'name' => 'Budi Santoso',
                'email' => 'budi@sipahal.com',
                'phone' => '0812-8888-1111',
                'role' => 'petugas',
                'area_id' => 'area-b',
                'is_active' => true,
                'password' => Hash::make('petugas123'),
            ],
            [
                'id' => 'u-admin-b',
                'name' => 'Siti Rahma',
                'email' => 'admin.b@sipahal.com',
                'phone' => '0811-7777-2222',
                'role' => 'admin',
                'area_id' => 'area-b',
                'is_active' => true,
                'password' => Hash::make('admin123'),
            ],
            [
                'id' => 'u-admin',
                'name' => 'Dewi Anggraini',
                'email' => 'admin@sipahal.com',
                'phone' => '0811-9000-5566',
                'role' => 'admin',
                'area_id' => 'area-a',
                'is_active' => true,
                'password' => Hash::make('admin123'),
            ],
            [
                'id' => 'u-admin-tpi-bb',
                'name' => 'Hendra Wijaya',
                'email' => 'admin.bukitbestari@sipahal.com',
                'phone' => '0811-7701-1001',
                'role' => 'admin',
                'area_id' => 'tpi-bukit-bestari',
                'is_active' => true,
                'password' => Hash::make('admin123'),
            ],
            [
                'id' => 'u-petugas-tpi-bb',
                'name' => 'Dodi Pratama',
                'email' => 'petugas.bukitbestari@sipahal.com',
                'phone' => '0813-7701-2001',
                'role' => 'petugas',
                'area_id' => 'tpi-bukit-bestari',
                'is_active' => true,
                'password' => Hash::make('petugas123'),
            ],
            [
                'id' => 'u-admin-tpi-barat',
                'name' => 'Nadia Putri',
                'email' => 'admin.tpibarat@sipahal.com',
                'phone' => '0811-7701-1002',
                'role' => 'admin',
                'area_id' => 'tpi-barat',
                'is_active' => true,
                'password' => Hash::make('admin123'),
            ],
            [
                'id' => 'u-petugas-tpi-barat',
                'name' => 'Fajar Hidayat',
                'email' => 'petugas.tpibarat@sipahal.com',
                'phone' => '0813-7701-2002',
                'role' => 'petugas',
                'area_id' => 'tpi-barat',
                'is_active' => true,
                'password' => Hash::make('petugas123'),
            ],
            [
                'id' => 'u-admin-tpi-kota',
                'name' => 'Rahmat Kurniawan',
                'email' => 'admin.tpikota@sipahal.com',
                'phone' => '0811-7701-1003',
                'role' => 'admin',
                'area_id' => 'tpi-kota',
                'is_active' => true,
                'password' => Hash::make('admin123'),
            ],
            [
                'id' => 'u-petugas-tpi-kota',
                'name' => 'Sari Wulandari',
                'email' => 'petugas.tpikota@sipahal.com',
                'phone' => '0813-7701-2003',
                'role' => 'petugas',
                'area_id' => 'tpi-kota',
                'is_active' => true,
                'password' => Hash::make('petugas123'),
            ],
            [
                'id' => 'u-admin-tpi-timur',
                'name' => 'Rizky Ramadhan',
                'email' => 'admin.tpitimur@sipahal.com',
                'phone' => '0811-7701-1004',
                'role' => 'admin',
                'area_id' => 'tpi-timur',
                'is_active' => true,
                'password' => Hash::make('admin123'),
            ],
            [
                'id' => 'u-petugas-tpi-timur',
                'name' => 'Yusuf Maulana',
                'email' => 'petugas.tpitimur@sipahal.com',
                'phone' => '0813-7701-2004',
                'role' => 'petugas',
                'area_id' => 'tpi-timur',
                'is_active' => true,
                'password' => Hash::make('petugas123'),
            ],
        ];

        foreach ($accounts as $acc) {
            User::updateOrCreate(['email' => $acc['email']], $acc);
        }
    }
}
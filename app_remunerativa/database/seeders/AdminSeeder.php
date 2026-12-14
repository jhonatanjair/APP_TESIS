<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;

class AdminSeeder extends Seeder
{
    public function run(): void
    {
        DB::table('users')->insertOrIgnore([
            'dni'       => '00000000',
            'nombres'   => 'ADMIN RRHH',
            'sexo'      => 'M',
            'telefono'  => '999999999',
            'email'     => null,
            'fecha_nac' => '1990-01-01',
            'password'  => Hash::make('00000000'),
            'rol_id'    => 1,
            'created_at' => now(),
            'updated_at' => now(),
        ]);
    }
}
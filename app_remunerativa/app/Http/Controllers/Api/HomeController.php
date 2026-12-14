<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Models\ClasificacionPuesto;
use Illuminate\Http\Request;

class HomeController extends Controller
{
    public function indicadores(Request $request)
    {
        $totalUsuarios = User::count();
        $totalPuestos  = ClasificacionPuesto::distinct('puesto')->count('puesto');

        $porCategoria = ClasificacionPuesto::selectRaw('categoria, COUNT(DISTINCT puesto) as total')
            ->whereNotNull('categoria')
            ->groupBy('categoria')
            ->orderByDesc('total')
            ->get()
            ->map(fn ($fila) => [
                'categoria'  => $fila->categoria,
                'total'      => (int) $fila->total,
                'porcentaje' => $totalPuestos > 0
                    ? round($fila->total / $totalPuestos * 100)
                    : 0,
            ]);

        return response()->json([
            'total_usuarios' => $totalUsuarios,
            'total_puestos'  => $totalPuestos,
            'puestos_por_categoria' => $porCategoria,
        ]);
    }
}
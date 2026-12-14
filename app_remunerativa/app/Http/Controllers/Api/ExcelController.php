<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Maatwebsite\Excel\Facades\Excel;
use App\Imports\UsuariosImport;
use App\Imports\ClasificacionImport;
use App\Models\User;
use App\Models\EscalaSalarial;
use App\Models\HistorialSalarial;
use App\Models\HistorialRemuneracion;
use Illuminate\Support\Facades\Storage;

class ExcelController extends Controller
{
    //Sube el archiv y guardar en el historial
    public function subir(Request $request)
    {
        $request->validate([
            'archivo' => 'required|file|mimes:xlsx,xls'
        ]);

        $file = $request->file('archivo');
        $path = $file->storeAs('temp', 'excel_import.' . $file->getClientOriginalExtension());

        $users = User::with(['contrato.cargo'])->get();
        $batch = [];
        $now = now();

        foreach ($users as $user) {
            if (!$user->contrato) continue;
            $batch[] = [
                'user_id'      => $user->id,
                'cargo'        => $user->contrato->cargo->nombre ?? null,
                'remuneracion' => $user->contrato->remuneracion,
                'fecha'        => $now,
                'created_at'   => $now,
                'updated_at'   => $now,
            ];
        }

        if (!empty($batch)) {
            HistorialSalarial::insert($batch);
        }

        return response()->json([
            'message' => 'Archivo subido e historial guardado'
        ]);
    }

    // Importapa clasificación y usuarios
    public function usuarios(Request $request)
    {
        set_time_limit(300); 

        $path = storage_path('app/temp/excel_import.xlsx');

        if (!file_exists($path)) {
            $path = storage_path('app/temp/excel_import.xls');
        }

        if (!file_exists($path)) {
            return response()->json(['message' => 'Archivo no encontrado'], 404);
        }

        Excel::import(new ClasificacionImport, $path);
        Excel::import(new UsuariosImport, $path);

        return response()->json(['message' => 'Clasificación y usuarios importados']);
    }

    //Importa escala salarial
    public function escala(Request $request)
    {
        $path = storage_path('app/temp/excel_import.xlsx');

        if (!file_exists($path)) {
            $path = storage_path('app/temp/excel_import.xls');
        }

        if (!file_exists($path)) {
            return response()->json(['message' => 'Archivo no encontrado'], 404);
        }

        $reader = \PhpOffice\PhpSpreadsheet\IOFactory::createReaderForFile($path);
        $reader->setReadDataOnly(false);
        $spreadsheet = $reader->load($path);
        $ws = $spreadsheet->getSheetByName('ESCALA');

        if (!$ws) {
            return response()->json(['message' => 'Hoja ESCALA no encontrada'], 422);
        }

        $anio    = date('Y');
        $seccion = 'ACADÉMICOS';

        EscalaSalarial::where('anio', $anio)->delete();

        $highestRow = $ws->getHighestRow();
        $batch = [];

        for ($i = 4; $i <= $highestRow; $i++) {
            $cat    = trim((string)($ws->getCell('B'.$i)->getCalculatedValue() ?? ''));
            $perfil = trim((string)($ws->getCell('C'.$i)->getCalculatedValue() ?? ''));
            $nivel  = trim((string)($ws->getCell('D'.$i)->getCalculatedValue() ?? ''));
            $puesto = trim((string)($ws->getCell('E'.$i)->getCalculatedValue() ?? ''));
            $modal  = trim((string)($ws->getCell('F'.$i)->getCalculatedValue() ?? ''));
            $valor  = $ws->getCell('G'.$i)->getCalculatedValue();
            $junior = $ws->getCell('H'.$i)->getCalculatedValue();
            $senior = $ws->getCell('I'.$i)->getCalculatedValue();
            $master = $ws->getCell('J'.$i)->getCalculatedValue();

            if (!empty($cat) && str_contains(strtoupper($cat), 'ESCALA DE REMUNERACIONES')) {
                $seccion = str_contains(strtoupper($cat), 'ADMINISTRATIVOS')
                    ? 'ADMINISTRATIVOS' : 'ACADÉMICOS';
                continue;
            }

            if (strtoupper($cat) === 'CATEGORIA') continue;
            if (empty($puesto)) continue;

            $batch[] = [
                'anio'      => $anio,
                'seccion'   => $seccion,
                'categoria' => $cat,
                'perfil'    => $perfil,
                'nivel'     => $nivel,
                'puesto'    => $puesto,
                'modalidad' => $modal,
                'valor'     => is_numeric($valor) ? floatval($valor) : null,
                'junior'    => is_numeric($junior) ? floatval($junior) : null,
                'senior'    => is_numeric($senior) ? floatval($senior) : null,
                'master'    => is_numeric($master) ? floatval($master) : null,
                'created_at' => now(),
                'updated_at' => now(),
            ];

            if (count($batch) >= 100) {
                EscalaSalarial::insert($batch);
                $batch = [];
            }
        }

        if (!empty($batch)) {
            EscalaSalarial::insert($batch);
        }

        return response()->json(['message' => 'Escala salarial importada']);
    }

    // Importa resumen y limpia el archivo
    public function resumen(Request $request)
    {
        $path = storage_path('app/temp/excel_import.xlsx');

        if (!file_exists($path)) {
            $path = storage_path('app/temp/excel_import.xls');
        }

        if (!file_exists($path)) {
            return response()->json(['message' => 'Archivo no encontrado'], 404);
        }

        $reader = \PhpOffice\PhpSpreadsheet\IOFactory::createReaderForFile($path);
        $reader->setReadDataOnly(true);
        $spreadsheet = $reader->load($path);
        $ws = $spreadsheet->getSheetByName('RESUMEN');

        if (!$ws) {
            return response()->json(['message' => 'Hoja RESUMEN no encontrada'], 422);
        }

        HistorialRemuneracion::truncate();

        $highestRow = $ws->getHighestRow();
        $batch = [];
        $now = now();

        for ($i = 3; $i <= $highestRow; $i++) {
            $dni   = trim((string)($ws->getCell('B'.$i)->getValue() ?? ''));
            $cargo = trim((string)($ws->getCell('F'.$i)->getValue() ?? ''));
            $anio  = $ws->getCell('K'.$i)->getValue();
            $mes   = trim((string)($ws->getCell('L'.$i)->getValue() ?? ''));
            $rem   = $ws->getCell('M'.$i)->getValue();

            if (empty($dni) || empty($mes)) continue;

            $batch[] = [
                'dni'          => $dni,
                'cargo'        => $cargo,
                'anio'         => $anio,
                'mes'          => $mes,
                'remuneracion' => is_numeric($rem) ? floatval($rem) : null,
                'created_at'   => $now,
                'updated_at'   => $now,
            ];

            if (count($batch) >= 200) {
                HistorialRemuneracion::insert($batch);
                $batch = [];
            }
        }

        if (!empty($batch)) {
            HistorialRemuneracion::insert($batch);
        }

        Storage::delete('temp/excel_import.xlsx');
        Storage::delete('temp/excel_import.xls');

        return response()->json(['message' => 'Importación completada exitosamente']);
    }
    
    // Importa valuación de puestos
        public function valuacion(Request $request)
    {
        $path = storage_path('app/temp/excel_import.xlsx');
        if (!file_exists($path)) {
            $path = storage_path('app/temp/excel_import.xls');
        }
        if (!file_exists($path)) {
            return response()->json(['message' => 'Archivo no encontrado'], 404);
        }

        // data_only=true lee los valores cacheados por Excel (no recalcula fórmulas)
        $reader = \PhpOffice\PhpSpreadsheet\IOFactory::createReaderForFile($path);
        $reader->setReadDataOnly(true);
        $spreadsheet = $reader->load($path);
        $ws = $spreadsheet->getSheetByName('Valuacion');

        if (!$ws) {
            return response()->json(['message' => 'Hoja Valuacion no encontrada'], 422);
        }

        \App\Models\ValuacionPuesto::truncate();

        $highestRow = $ws->getHighestRow();
        $batch = [];
        $categoriaActual = null;
        $now = now();

        for ($i = 4; $i <= $highestRow; $i++) {
            $puesto = trim((string)($ws->getCell('D'.$i)->getValue() ?? ''));
            if (empty($puesto)) continue;

            $cat = trim((string)($ws->getCell('C'.$i)->getValue() ?? ''));
            if (!empty($cat)) $categoriaActual = $cat;

            $getVal = function(string $col) use ($ws, $i): int {
                $v = $ws->getCell($col.$i)->getValue();
                return is_numeric($v) ? (int)$v : 0;
            };

            $batch[] = [
                'categoria'                     => $categoriaActual,
                'puesto'                        => strtoupper($puesto),
                'formacion_profesional'         => $getVal('E'),
                'investigacion'                 => $getVal('F'),
                'experiencia'                   => $getVal('G'),
                'excelencia_servicio'           => $getVal('H'),
                'capacidad_resolutiva'          => $getVal('I'),
                'emprendimiento'                => $getVal('J'),
                'innovacion'                    => $getVal('K'),
                'competencia_digital'           => $getVal('L'),
                'mental'                        => $getVal('M'),
                'emocional'                     => $getVal('N'),
                'fisico'                        => $getVal('O'),
                'cumplimiento_metas'            => $getVal('P'),
                'responsabilidades_financieras' => $getVal('Q'),
                'prestacion_servicios'          => $getVal('R'),
                'confidencialidad'              => $getVal('S'),
                'manejo_materiales'             => $getVal('T'),
                'manejo_personas'               => $getVal('U'),
                'riesgo_ambiental'              => $getVal('V'),
                'riesgo_psicologico'            => $getVal('W'),
                'created_at'                    => $now,
                'updated_at'                    => $now,
            ];

            if (count($batch) >= 100) {
                \App\Models\ValuacionPuesto::insert($batch);
                $batch = [];
            }
        }

        if (!empty($batch)) {
            \App\Models\ValuacionPuesto::insert($batch);
        }

        return response()->json([
            'message'   => 'Valuación importada correctamente',
            'registros' => \App\Models\ValuacionPuesto::count(),
        ]);
    }
    
}
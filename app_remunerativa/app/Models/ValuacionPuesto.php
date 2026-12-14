<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ValuacionPuesto extends Model
{
    protected $table = 'valuacion_puestos';

    protected $fillable = [
        'categoria', 'puesto',
        'formacion_profesional', 'investigacion', 'experiencia',
        'excelencia_servicio', 'capacidad_resolutiva', 'emprendimiento',
        'innovacion', 'competencia_digital', 'mental', 'emocional', 'fisico',
        'cumplimiento_metas', 'responsabilidades_financieras',
        'prestacion_servicios', 'confidencialidad', 'manejo_materiales',
        'manejo_personas', 'riesgo_ambiental', 'riesgo_psicologico',
    ];
}
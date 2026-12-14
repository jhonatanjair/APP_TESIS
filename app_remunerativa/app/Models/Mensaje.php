<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Mensaje extends Model
{
    protected $table = 'mensajes';

    protected $fillable = [
        'remitente_id',
        'rol_destino',
        'titulo',
        'contenido',
    ];

    public function remitente()
    {
        return $this->belongsTo(User::class, 'remitente_id');
    }

    public function leidos()
    {
        return $this->hasMany(MensajeLeido::class);
    }
}
<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class MensajeLeido extends Model
{
    protected $table = 'mensajes_leidos';

    protected $fillable = [
        'mensaje_id',
        'user_id',
        'leido_at',
    ];

    protected $casts = [
        'leido_at' => 'datetime',
    ];

    public function mensaje()
    {
        return $this->belongsTo(Mensaje::class);
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }
}
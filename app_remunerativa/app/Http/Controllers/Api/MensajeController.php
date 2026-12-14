<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Mensaje;
use App\Models\MensajeLeido;
use Illuminate\Http\Request;

class MensajeController extends Controller
{
    // RR.HH envía un mensaje
    public function store(Request $request)
    {
        $rolUsuario = $request->user()->rol->nombre ?? '';
        if ($rolUsuario !== 'RR.HH') {
            return response()->json(['message' => 'No tienes permisos.'], 403);
        }

        $request->validate([
            'titulo'      => 'required|string|max:255',
            'contenido'   => 'required|string',
            'rol_destino' => 'required|in:TRAB,DIR,todos',
        ]);

        $mensaje = Mensaje::create([
            'remitente_id' => $request->user()->id,
            'rol_destino'  => $request->rol_destino,
            'titulo'       => $request->titulo,
            'contenido'    => $request->contenido,
        ]);

        return response()->json(['message' => 'Mensaje enviado correctamente.', 'data' => $mensaje], 201);
    }

    // Bandeja de entrada del usuario autenticado
    public function index(Request $request)
    {
        $user = $request->user();
        $rol  = $user->rol->nombre;

        $mensajes = Mensaje::where(function ($q) use ($rol) {
                $q->where('rol_destino', $rol)
                  ->orWhere('rol_destino', 'todos');
            })
            ->with('remitente:id,nombres')
            ->orderBy('created_at', 'desc')
            ->get()
            ->map(function ($m) use ($user) {
                $leido = MensajeLeido::where('mensaje_id', $m->id)
                    ->where('user_id', $user->id)
                    ->exists();
                return [
                    'id'        => $m->id,
                    'titulo'    => $m->titulo,
                    'contenido' => $m->contenido,
                    'remitente' => $m->remitente->nombres ?? 'Sistema',
                    'leido'     => $leido,
                    'fecha'     => $m->created_at->toDateTimeString(),
                ];
            });

        return response()->json($mensajes);
    }

    // Marcar como leído
    public function marcarLeido(Request $request, $id)
    {
        Mensaje::findOrFail($id);

        MensajeLeido::firstOrCreate(
            ['mensaje_id' => $id, 'user_id' => $request->user()->id],
            ['leido_at'   => now()]
        );

        return response()->json(['message' => 'Marcado como leído.']);
    }

    // Mensajes enviados por RR.HH
    public function enviados(Request $request)
    {
        $rolUsuario = $request->user()->rol->nombre ?? '';
        if ($rolUsuario !== 'RR.HH') {
            return response()->json(['message' => 'No tienes permisos.'], 403);
        }

        $mensajes = Mensaje::where('remitente_id', $request->user()->id)
            ->withCount('leidos')
            ->orderBy('created_at', 'desc')
            ->get()
            ->map(fn($m) => [
                'id'           => $m->id,
                'titulo'       => $m->titulo,
                'contenido'    => $m->contenido,
                'rol_destino'  => $m->rol_destino,
                'leidos_count' => $m->leidos_count,
                'fecha'        => $m->created_at->toDateTimeString(),
            ]);

        return response()->json($mensajes);
    }

    // Badge — cantidad no leídos
    public function noLeidos(Request $request)
    {
        $user = $request->user();
        $rol  = $user->rol->nombre;

        $total = Mensaje::where(function ($q) use ($rol) {
                $q->where('rol_destino', $rol)
                  ->orWhere('rol_destino', 'todos');
            })
            ->whereNotIn('id', function ($q) use ($user) {
                $q->select('mensaje_id')
                  ->from('mensajes_leidos')
                  ->where('user_id', $user->id);
            })
            ->count();

        return response()->json(['no_leidos' => $total]);
    }

    // Eliminar mensaje (solo RR.HH, solo el suyo)
    public function destroy(Request $request, $id)
    {
        $rolUsuario = $request->user()->rol->nombre ?? '';
        if ($rolUsuario !== 'RR.HH') {
            return response()->json(['message' => 'No tienes permisos.'], 403);
        }

        $mensaje = Mensaje::where('id', $id)
            ->where('remitente_id', $request->user()->id)
            ->firstOrFail();

        $mensaje->delete();

        return response()->json(['message' => 'Mensaje eliminado.']);
    }
}
<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Models\ClasificacionPuesto;
use App\Models\ValuacionPuesto;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Mail;
use App\Mail\PasswordResetedMail;

class UsuariosController extends Controller
{
    public function index(Request $request)
    {
        $query = User::with(['contrato.cargo', 'contrato.departamento', 'rol']);

        if ($request->filled('nombre')) {
            $query->where('nombres', 'like', '%' . $request->nombre . '%');
        }

        if ($request->filled('categoria')) {
            $query->whereHas('contrato.cargo', function($q) use ($request) {
                $q->whereExists(function($sub) use ($request) {
                    $sub->from('clasificacion_puestos')
                        ->whereRaw('UPPER(TRIM(clasificacion_puestos.puesto)) = UPPER(TRIM(cargos.nombre))')
                        ->whereRaw('UPPER(categoria) = ?', [strtoupper($request->categoria)]);
                });
            });
        }

        if ($request->filled('puesto')) {
            $query->whereHas('contrato.cargo', function($q) use ($request) {
                $q->where('nombre', 'like', '%' . $request->puesto . '%');
            });
        }

        $usuarios = $query->paginate(20)->through(function($user) {
            $clasificacion = null;
            if ($user->contrato && $user->contrato->cargo) {
                $nombreCargo = strtoupper(trim($user->contrato->cargo->nombre));
                $clasificacion = ClasificacionPuesto::whereRaw('UPPER(TRIM(puesto)) = ?', [$nombreCargo])->first();
            }

            return [
                'id'            => $user->id,
                'nombres'       => $user->nombres,
                'dni'           => $user->dni,
                'email'         => $user->email,
                'sexo'          => $user->sexo,
                'telefono'      => $user->telefono,
                'fecha_nac'     => $user->fecha_nac,
                'cargo'         => $user->contrato->cargo->nombre ?? null,
                'departamento'  => $user->contrato->departamento->nombre ?? null,
                'tipo_contrato' => $user->contrato->tipo_contrato ?? null,
                'fecha_ingreso' => $user->contrato->fecha_ingreso ?? null,
                'remuneracion'  => $user->contrato->remuneracion ?? null,
                'clasificacion' => $clasificacion ? [
                    'categoria' => $clasificacion->categoria,
                    'perfil'    => $clasificacion->perfil,
                    'nivel'     => $clasificacion->nivel,
                    'puesto'    => $clasificacion->puesto,
                ] : null,
            ];
        });

        return response()->json($usuarios);
    }

    public function resetPassword(Request $request, $id)
    {
        // Solo RR.HH puede resetear contraseñas
        $rolUsuario = $request->user()->rol->nombre ?? '';
        if ($rolUsuario !== 'RR.HH') {
            return response()->json([
                'message' => 'No tienes permisos para realizar esta acción.'
            ], 403);
        }

        $usuario = User::findOrFail($id);

        // Resetear contraseña al DNI
        $usuario->update([
            'password' => Hash::make($usuario->dni),
        ]);

        // Notificar por email si tiene correo registrado. Si el envío falla
        // (p. ej. credenciales SMTP inválidas) la contraseña ya quedó
        // reseteada: se registra el error y se informa sin exponer detalles.
        $notificado = false;
        if ($usuario->email) {
            try {
                Mail::to($usuario->email)->send(
                    new PasswordResetedMail($usuario->nombres, $usuario->dni)
                );
                $notificado = true;
            } catch (\Throwable $e) {
                Log::error('No se pudo enviar el correo de reseteo de contraseña', [
                    'user_id' => $usuario->id,
                    'error'   => $e->getMessage(),
                ]);
            }
        }

        return response()->json([
            'message'        => 'Contraseña reseteada correctamente.',
            'tiene_email'    => !is_null($usuario->email),
            'notificado'     => $notificado,
        ]);
    }

    public function valuacion(Request $request, $id)
    {
        $user = User::with(['contrato.cargo'])->findOrFail($id);
        $cargo = strtoupper(trim($user->contrato->cargo->nombre ?? ''));

        $valuacion = ValuacionPuesto::where('puesto', $cargo)->first();

        if (!$valuacion) {
            return response()->json(['message' => 'Sin valuación para este puesto'], 404);
        }

        return response()->json($valuacion);
    }
}
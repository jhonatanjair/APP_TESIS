<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\PrimerIngresoController;
use App\Http\Controllers\Api\PasswordResetController;
use App\Http\Controllers\Api\RegistroEmailController;
use App\Http\Controllers\Api\ExcelController;
use App\Http\Controllers\Api\PerfilController;
use App\Http\Controllers\Api\HomeController;
use App\Http\Controllers\Api\MofController;
use App\Http\Controllers\Api\UsuariosController;
use App\Http\Controllers\Api\EscalaController;
use App\Http\Controllers\Api\AnalisisSalarialController;
use App\Http\Controllers\Api\HistorialController;
use App\Http\Controllers\Api\DetalleEscalaController;
use App\Http\Controllers\Api\MensajeController;


// Rutas públicas
Route::post('/login', [AuthController::class, 'login']);

//Para recuperar contraseña
Route::post('/forgot-password/send-otp',   [PasswordResetController::class, 'sendOtp']);
Route::post('/forgot-password/verify-otp', [PasswordResetController::class, 'verifyOtp']);
Route::post('/forgot-password/reset',      [PasswordResetController::class, 'resetPassword']);

// Rutas protegidas con Sanctum
Route::middleware('auth:sanctum')->group(function () {
    Route::post('/primer-ingreso/cambiar-password', [PrimerIngresoController::class, 'cambiarPassword']);
    Route::post('/primer-ingreso/registrar-contacto', [PrimerIngresoController::class, 'registrarContacto']);
    Route::post('/registro-email', [RegistroEmailController::class, 'registrar']);
    Route::post('/usuarios/{id}/reset-password', [UsuariosController::class, 'resetPassword']);
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/usuarios', [UsuariosController::class, 'index']);

    // Perfil del usuario autenticado
    Route::get('/perfil', [PerfilController::class, 'show']);

    // Home RR.HH - indicadores clave
    Route::get('/home/indicadores', [HomeController::class, 'indicadores']);

    // Clasificación de puestos (MOF)
    Route::get('/mof', [MofController::class, 'index']);
    Route::get('/mof/categorias', [MofController::class, 'categorias']);

    //Importación de Excel
    Route::post('/excel/subir',    [ExcelController::class, 'subir']);
    Route::post('/excel/usuarios', [ExcelController::class, 'usuarios']);
    Route::post('/excel/escala',   [ExcelController::class, 'escala']);
    Route::post('/excel/resumen',  [ExcelController::class, 'resumen']);
    Route::post('/excel/valuacion', [ExcelController::class, 'valuacion']);

    //Funciones de la app
    Route::put('/perfil', [PerfilController::class, 'update']);
    Route::get('/usuarios/{id}/valuacion', [UsuariosController::class, 'valuacion']);
    Route::post('/perfil/foto', [PerfilController::class, 'updateFoto']);
    Route::get('/escala/anios', [EscalaController::class, 'anios']);
    Route::get('/escala', [EscalaController::class, 'index']);
    Route::get('/analisis-salarial', [AnalisisSalarialController::class, 'index']);
    Route::get('/historial', [HistorialController::class, 'index']);
    Route::get('/perfil/escala-rangos', [PerfilController::class, 'escalaRangos']);
    Route::get('/analisis-salarial/rangos', [AnalisisSalarialController::class, 'rangos']);
    Route::get('/detalle-escala', [DetalleEscalaController::class, 'index']);
    Route::get('/historial-remuneracion', [HistorialController::class, 'remuneracion']);

    // Mensajes 
    Route::get('/mensajes/no-leidos', [MensajeController::class, 'noLeidos']);
    Route::get('/mensajes/enviados', [MensajeController::class, 'enviados']);
    Route::get('/mensajes', [MensajeController::class, 'index']);
    Route::post('/mensajes', [MensajeController::class, 'store']);
    Route::post('/mensajes/{id}/leer', [MensajeController::class, 'marcarLeido']);
    Route::delete('/mensajes/{id}', [MensajeController::class, 'destroy']);
});
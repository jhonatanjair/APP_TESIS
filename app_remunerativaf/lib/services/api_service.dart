import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'auth_service.dart';

class ApiService {
  static Future<Map<String, String>> _headers() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Future<Map<String, dynamic>> getPerfil() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/perfil'),
      headers: await _headers(),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getIndicadores() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/home/indicadores'),
      headers: await _headers(),
    );
    return jsonDecode(response.body);
  }

  static Future<List<dynamic>> getMof({
    String? categoria,
    String? nivel,
    String? buscar,
  }) async {
    String url = '${ApiConfig.baseUrl}/mof';
    final params = <String, String>{};
    if (categoria != null) params['categoria'] = categoria;
    if (nivel != null) params['nivel'] = nivel;
    if (buscar != null) params['buscar'] = buscar;
    if (params.isNotEmpty) url += '?${Uri(queryParameters: params).query}';

    final response = await http.get(Uri.parse(url), headers: await _headers());
    return jsonDecode(response.body);
  }

  static Future<List<dynamic>> getCategorias() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/mof/categorias'),
      headers: await _headers(),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getUsuarios({
    String? nombre,
    String? categoria,
    String? puesto,
    int page = 1,
  }) async {
    String url = '${ApiConfig.baseUrl}/usuarios?page=$page';
    if (nombre != null && nombre.isNotEmpty) url += '&nombre=$nombre';
    if (categoria != null) url += '&categoria=$categoria';
    if (puesto != null && puesto.isNotEmpty) url += '&puesto=$puesto';

    final response = await http.get(Uri.parse(url), headers: await _headers());
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updatePerfil({
    String? email,
    String? telefono,
  }) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/perfil'),
      headers: await _headers(),
      body: jsonEncode({'email': email, 'telefono': telefono}),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>?> getValuacion(int userId) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/usuarios/$userId/valuacion'),
      headers: await _headers(),
    );
    if (response.statusCode == 404) return null;
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updateFoto(
    Uint8List bytes,
    String filename,
  ) async {
    final token = await AuthService.getToken();
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${ApiConfig.baseUrl}/perfil/foto'),
    );
    request.headers['Authorization'] = 'Bearer $token';
    request.headers['Accept'] = 'application/json';
    request.files.add(
      http.MultipartFile.fromBytes('foto', bytes, filename: filename),
    );
    final response = await request.send();
    final body = await response.stream.bytesToString();
    return jsonDecode(body);
  }

  static Future<List<dynamic>> getEscalaAnios() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/escala/anios'),
      headers: await _headers(),
    );
    return jsonDecode(response.body);
  }

  static Future<List<dynamic>> getEscala({
    String anio = '2025',
    String? seccion,
  }) async {
    String url = '${ApiConfig.baseUrl}/escala?anio=$anio';
    if (seccion != null) url += '&seccion=$seccion';
    final response = await http.get(Uri.parse(url), headers: await _headers());
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getAnalisisSalarial() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/analisis-salarial'),
      headers: await _headers(),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> importarExcel(
    Uint8List bytes,
    String filename, {
    void Function(String mensaje, double progreso)? onProgreso,
  }) async {
    final token = await AuthService.getToken();

    try {
      //Subir archivo y guardar historial
      onProgreso?.call('Subiendo archivo...', 0.1);
      final request1 = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConfig.baseUrl}/excel/subir'),
      );
      request1.headers['Authorization'] = 'Bearer $token';
      request1.headers['Accept'] = 'application/json';
      request1.files.add(
        http.MultipartFile.fromBytes('archivo', bytes, filename: filename),
      );
      final res1 = await request1.send();
      final body1 = jsonDecode(await res1.stream.bytesToString());
      if (res1.statusCode != 200) return body1;

      // Importacion de clasificación y usuarios
      onProgreso?.call('Importando usuarios...', 0.35);
      final res2 = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/excel/usuarios'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      final body2 = jsonDecode(res2.body);
      if (res2.statusCode != 200) return body2;

      // Importacion de escala salarial
      onProgreso?.call('Importando escala salarial...', 0.60);
      final res3 = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/excel/escala'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      final body3 = jsonDecode(res3.body);
      if (res3.statusCode != 200) return body3;

      // Importacion de valuación de puestos
      onProgreso?.call('Importando valuación de puestos...', 0.72);
      final res4 = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/excel/valuacion'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      final body4 = jsonDecode(res4.body);
      if (res4.statusCode != 200) return body4;

      //Importacion de resumen
      onProgreso?.call('Importando historial remunerativo...', 0.85);
      final res5 = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/excel/resumen'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      final body5 = jsonDecode(res5.body);
      if (res5.statusCode != 200) return body5;

      onProgreso?.call('Completado', 1.0);
      return {'message': 'Importación completada exitosamente'};
    } catch (e) {
      return {'error': 'Error en la importación: $e'};
    }
  }

  static Future<List<dynamic>> getHistorial() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/historial'),
      headers: await _headers(),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getAnalisisRangos() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/analisis-salarial/rangos'),
      headers: await _headers(),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>?> getEscalaRangos() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/perfil/escala-rangos'),
      headers: await _headers(),
    );
    if (response.statusCode == 404) return null;
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getDetalleEscala() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/detalle-escala'),
      headers: await _headers(),
    );
    return jsonDecode(response.body);
  }

  static Future<List<dynamic>> getHistorialRemuneracion() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/historial-remuneracion'),
      headers: await _headers(),
    );
    return jsonDecode(response.body);
  }

  static Future<List<dynamic>> getMensajes() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/mensajes'),
      headers: await _headers(),
    );
    return jsonDecode(response.body);
  }

  static Future<int> getNoLeidos() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/mensajes/no-leidos'),
      headers: await _headers(),
    );
    final data = jsonDecode(response.body);
    return data['no_leidos'] ?? 0;
  }

  static Future<void> marcarLeido(int mensajeId) async {
    await http.post(
      Uri.parse('${ApiConfig.baseUrl}/mensajes/$mensajeId/leer'),
      headers: await _headers(),
    );
  }

  static Future<Map<String, dynamic>> enviarMensaje({
    required String titulo,
    required String contenido,
    required String rolDestino,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/mensajes'),
      headers: await _headers(),
      body: jsonEncode({
        'titulo': titulo,
        'contenido': contenido,
        'rol_destino': rolDestino,
      }),
    );
    return jsonDecode(response.body);
  }

  static Future<List<dynamic>> getMensajesEnviados() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/mensajes/enviados'),
      headers: await _headers(),
    );
    return jsonDecode(response.body);
  }

  static Future<void> eliminarMensaje(int mensajeId) async {
    await http.delete(
      Uri.parse('${ApiConfig.baseUrl}/mensajes/$mensajeId'),
      headers: await _headers(),
    );
  }
}

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:file_picker/file_picker.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../utils/responsive.dart';
import '../../widgets/web_shell.dart';
import '../login/login_screen.dart';
import '../mof/mof_screen.dart';
import '../perfil/perfil_screen.dart';
import '../perfil/calibracion_screen.dart';
import 'usuarios_screen.dart';
import 'valorizacion_screen.dart';
import 'beneficios_screen.dart';
import 'escala_screen.dart';
import '../mensajes/enviar_mensaje_screen.dart';
import '../mensajes/mensajes_enviados_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  int totalUsuarios = 0;
  int totalPuestos = 0;
  List<Map<String, dynamic>> _porCategoria = [];
  Map<String, dynamic>? _rangos;
  Map<String, dynamic>? _detalleEscala;
  List<Map<String, dynamic>> _masaSalarial = [];
  String nombres = '';
  bool _loading = true;
  bool _subiendoExcel = false;
  String _progresoMensaje = '';
  double _progresoValor = 0.0;
  AnimationController? _animController;
  Animation<double> _fadeAnim = const AlwaysStoppedAnimation(1.0);

  static const Color _purple = Color(0xFF6B2D8B);
  static const Color _purpleLight = Color(0xFF9C4DBB);
  static const Color _purpleDark = Color(0xFF4A1D62);
  static const Color _green = Color(0xFF7DC242);
  static const Color _greenDark = Color(0xFF5A9B2A);
  static const Color _bg = Color(0xFFF4F0F8);
  static const Color _cardBg = Colors.white;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController!,
      curve: Curves.easeOut,
    );
    _cargarDatos();
  }

  @override
  void dispose() {
    _animController?.dispose();
    super.dispose();
  }

  Future<void> _cargarDatos() async {
    // Todo en paralelo: antes los 3 endpoints extra esperaban a que
    // terminara getIndicadores, sumando sus tiempos uno tras otro.
    final indicadoresF = ApiService.getIndicadores();
    final extrasF = kIsWeb
        ? Future.wait([
            ApiService.getAnalisisRangos(),
            ApiService.getDetalleEscala(),
            ApiService.getAnalisisSalarial(),
          ]).then<List<Map<String, dynamic>>?>((r) => r).catchError((_) => null)
        : Future<List<Map<String, dynamic>>?>.value(null);

    final indicadores = await indicadoresF;
    final extras = await extrasF;
    final prefs = await SharedPreferences.getInstance();

    // Estos indicadores adicionales solo se usan en el dashboard web y
    // fallan en silencio para no romper el resto del dashboard.
    final Map<String, dynamic>? rangos = extras?[0];
    final Map<String, dynamic>? detalleEscala = extras?[1];
    final List<Map<String, dynamic>> masaSalarial = extras == null
        ? []
        : List<Map<String, dynamic>>.from(extras[2]['masa_salarial'] ?? []);

    setState(() {
      totalUsuarios = indicadores['total_usuarios'] ?? 0;
      totalPuestos = indicadores['total_puestos'] ?? 0;
      _porCategoria = List<Map<String, dynamic>>.from(
        indicadores['puestos_por_categoria'] ?? [],
      );
      _rangos = rangos;
      _detalleEscala = detalleEscala;
      _masaSalarial = masaSalarial;
      nombres = prefs.getString('nombres') ?? '';
      _loading = false;
    });
    _animController?.forward();
  }

  String _formatMoney(num value) {
    final entero = value.round();
    final digitos = entero.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digitos.length; i++) {
      if (i > 0 && (digitos.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digitos[i]);
    }
    return '${entero < 0 ? '-' : ''}S/ $buffer';
  }

  Future<void> _cargarExcel() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx', 'xls'],
      withData: true, // necesario en web: ahí no existe .path, solo .bytes
    );
    if (result == null || result.files.isEmpty) return;
    final archivo = result.files.single;
    final bytes = archivo.bytes;
    if (bytes == null) return;

    setState(() {
      _subiendoExcel = true;
      _progresoMensaje = 'Iniciando...';
      _progresoValor = 0.0;
    });

    final response = await ApiService.importarExcel(
      bytes,
      archivo.name,
      onProgreso: (mensaje, progreso) {
        setState(() {
          _progresoMensaje = mensaje;
          _progresoValor = progreso;
        });
      },
    );

    setState(() {
      _subiendoExcel = false;
      _progresoMensaje = '';
      _progresoValor = 0.0;
    });

    if (mounted) {
      final ok = response['message'] != null && response['error'] == null;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          backgroundColor: ok ? _green : Colors.redAccent,
          content: Row(
            children: [
              Icon(
                ok ? Icons.check_circle_outline : Icons.error_outline,
                color: Colors.white,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  response['message'] ??
                      response['error'] ??
                      'Error al importar',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      );
      _cargarDatos();
    }
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (_) => false,
      );
    }
  }

  String _formatearPrimerNombre(String nombreCompleto) {
    if (nombreCompleto.trim().isEmpty) return '';
    final partes = nombreCompleto.trim().split(RegExp(r'\s+'));
    final nombre = partes.length >= 3 ? partes[2] : partes.first;
    if (nombre.isEmpty) return '';
    return nombre[0].toUpperCase() + nombre.substring(1).toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) return _buildWebLayout();
    return _buildMobileLayout();
  }

  Widget _buildWebLayout() {
    return WebShell(
      nombres: nombres,
      activeRoute: 'dashboard',
      title: 'Dashboard',
      body: _loading
          ? const SizedBox(
              height: 300,
              child: Center(child: CircularProgressIndicator(color: _purple)),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '¡Hola, ${_formatearPrimerNombre(nombres)}!',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
                const Text(
                  'Panel de Administración RR.HH',
                  style: TextStyle(fontSize: 13, color: Colors.black54),
                ),
                const SizedBox(height: 20),
                _buildSideBySide([
                  _buildIndicadores(),
                  if (_tieneIndicadoresExtra) _buildIndicadoresExtra(),
                ], idealCardWidth: 380),
                const SizedBox(height: 16),
                _buildExcelButton(),
                const SizedBox(height: 20),
                _buildSideBySide([
                  if (_porCategoria.isNotEmpty) _buildCategoriaChart(),
                  if (_tieneBandas) _buildBandasCard(),
                  if (_masaSalarial.isNotEmpty) _buildMasaSalarialCard(),
                ], idealCardWidth: 300),
              ],
            ),
    );
  }

  bool get _tieneIndicadoresExtra =>
      (_rangos?['costo_actual'] != null) ||
      (_detalleEscala?['indice_equidad'] != null);

  bool get _tieneBandas => _detalleEscala?['bandas'] != null;

  /// Coloca las tarjetas dadas una al costado de la otra, ajustando
  /// automáticamente cuántas caben por fila según el ancho disponible.
  Widget _buildSideBySide(
    List<Widget> cards, {
    required double idealCardWidth,
  }) {
    if (cards.isEmpty) return const SizedBox.shrink();
    if (cards.length == 1) return cards.first;

    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 16.0;
        final columns = (constraints.maxWidth / idealCardWidth).floor().clamp(
          1,
          cards.length,
        );
        final width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final card in cards) SizedBox(width: width, child: card),
          ],
        );
      },
    );
  }

  Widget _buildIndicadoresExtra() {
    final costoActual = _rangos?['costo_actual'] as num?;
    final incremento = _rangos?['incremento_promedio'] as num?;
    final indiceEquidad = _detalleEscala?['indice_equidad'] as num?;
    final brecha = _detalleEscala?['brecha_salarial'] as num?;

    if (costoActual == null && indiceEquidad == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _purple.withOpacity(0.08),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 18,
                decoration: BoxDecoration(
                  color: _purple,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'Indicadores de Análisis Salarial',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: Color(0xFF1A1A2E),
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              if (costoActual != null)
                SizedBox(
                  width: 230,
                  child: _buildStatCard(
                    value: _formatMoney(costoActual),
                    label: 'Costo Planilla Actual',
                    icon: Icons.payments_rounded,
                    color: _purple,
                    bgColor: _purple.withOpacity(0.08),
                  ),
                ),
              if (incremento != null)
                SizedBox(
                  width: 230,
                  child: _buildStatCard(
                    value: '$incremento%',
                    label: 'Incremento Promedio',
                    icon: Icons.trending_up_rounded,
                    color: _green,
                    bgColor: _green.withOpacity(0.09),
                  ),
                ),
              if (indiceEquidad != null)
                SizedBox(
                  width: 230,
                  child: _buildStatCard(
                    value: '$indiceEquidad%',
                    label: 'Índice de Equidad',
                    icon: Icons.balance_rounded,
                    color: const Color(0xFF1565C0),
                    bgColor: const Color(0xFF1565C0).withOpacity(0.08),
                  ),
                ),
              if (brecha != null)
                SizedBox(
                  width: 230,
                  child: _buildStatCard(
                    value: '$brecha%',
                    label: 'Brecha Salarial',
                    icon: Icons.show_chart_rounded,
                    color: const Color(0xFFE07B39),
                    bgColor: const Color(0xFFE07B39).withOpacity(0.09),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBandasCard() {
    final bandas = _detalleEscala?['bandas'];
    if (bandas == null) return const SizedBox.shrink();

    final entradas = <MapEntry<String, int>>[
      MapEntry('Master', ((bandas['MASTER'] ?? 0) as num).toInt()),
      MapEntry('Senior', ((bandas['SENIOR'] ?? 0) as num).toInt()),
      MapEntry('Junior', ((bandas['JUNIOR'] ?? 0) as num).toInt()),
    ];
    final colores = {
      'Master': _purple,
      'Senior': _green,
      'Junior': const Color(0xFF1565C0),
    };
    final maxValor = entradas
        .map((e) => e.value)
        .fold<int>(0, (a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _purple.withOpacity(0.08),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Colaboradores por Banda Salarial',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: Color(0xFF1A1A2E),
            ),
          ),
          const SizedBox(height: 20),
          for (final e in entradas)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        e.key,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${e.value}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: maxValor > 0 ? e.value / maxValor : 0,
                      minHeight: 10,
                      backgroundColor: (colores[e.key] ?? _purple).withOpacity(
                        0.15,
                      ),
                      color: colores[e.key] ?? _purple,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMasaSalarialCard() {
    if (_masaSalarial.isEmpty) return const SizedBox.shrink();
    const colores = [_purple, _green, Color(0xFF1565C0), Color(0xFFE07B39)];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _purple.withOpacity(0.08),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Masa Salarial por Categoría',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: Color(0xFF1A1A2E),
            ),
          ),
          const SizedBox(height: 20),
          for (var i = 0; i < _masaSalarial.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_masaSalarial[i]['categoria']}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        _formatMoney(_masaSalarial[i]['total'] as num),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value:
                          (_masaSalarial[i]['porcentaje'] as num).toDouble() /
                          100,
                      minHeight: 10,
                      backgroundColor: colores[i % colores.length].withOpacity(
                        0.15,
                      ),
                      color: colores[i % colores.length],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCategoriaChart() {
    if (_porCategoria.isEmpty) return const SizedBox.shrink();

    const colores = [_purple, _green, Color(0xFF1565C0), Color(0xFFE07B39)];

    final sections = <PieChartSectionData>[];
    for (var i = 0; i < _porCategoria.length; i++) {
      final item = _porCategoria[i];
      sections.add(
        PieChartSectionData(
          value: (item['total'] as num).toDouble(),
          color: colores[i % colores.length],
          radius: 46,
          title: '',
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _purple.withOpacity(0.08),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Distribución de puestos por categoría',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: Color(0xFF1A1A2E),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 140,
                height: 140,
                child: PieChart(
                  PieChartData(
                    sections: sections,
                    centerSpaceRadius: 32,
                    sectionsSpace: 2,
                  ),
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < _porCategoria.length; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: colores[i % colores.length],
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${_porCategoria[i]['categoria']}',
                                style: const TextStyle(fontSize: 13),
                              ),
                            ),
                            Text(
                              '${_porCategoria[i]['total']} (${_porCategoria[i]['porcentaje']}%)',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLayout() {
    return Scaffold(
      backgroundColor: _bg,
      body: Column(
        children: [
          _buildHeader(),
          if (_loading)
            const Expanded(
              child: Center(child: CircularProgressIndicator(color: _purple)),
            )
          else
            Expanded(
              child: FadeTransition(
                opacity: _fadeAnim,
                child: SingleChildScrollView(
                  child: ResponsiveContent(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildIndicadores(),
                          const SizedBox(height: 16),
                          _buildExcelButton(),
                          const SizedBox(height: 16),
                          _buildSectionLabel('Módulos de Gestión'),
                          const SizedBox(height: 20),
                          _buildGrid(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final firstName = _formatearPrimerNombre(nombres);
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [_purpleDark, _purple, _purpleLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        bottom: 20,
      ),
      child: ResponsiveContent(
        child: Padding(
          padding: const EdgeInsets.only(left: 20, right: 12),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.18),
                  border: Border.all(color: Colors.white38, width: 1.5),
                ),
                alignment: Alignment.center,
                child: Text(
                  firstName.isNotEmpty ? firstName[0].toUpperCase() : '?',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '¡Hola, $firstName!',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.2,
                      ),
                    ),
                    Text(
                      'Panel de Administración RR.HH',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.72),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.manage_accounts_outlined,
                  color: Colors.white,
                ),
                tooltip: 'Perfil',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PerfilScreen(nombres: nombres),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.logout_rounded, color: Colors.white),
                tooltip: 'Cerrar sesión',
                onPressed: _logout,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIndicadores() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _purple.withOpacity(0.08),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 18,
                decoration: BoxDecoration(
                  color: _purple,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'Indicadores Clave de RR.HH',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: Color(0xFF1A1A2E),
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  value: '$totalUsuarios',
                  label: 'Usuarios',
                  icon: Icons.people_alt_rounded,
                  color: _purple,
                  bgColor: _purple.withOpacity(0.08),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _buildStatCard(
                  value: '$totalPuestos',
                  label: 'Puestos (MOF)',
                  icon: Icons.account_tree_rounded,
                  color: _green,
                  bgColor: _green.withOpacity(0.09),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String value,
    required String label,
    required IconData icon,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: color,
                  height: 1.1,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: color.withOpacity(0.75),
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildExcelButton() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton.icon(
            onPressed: _subiendoExcel ? null : _cargarExcel,
            style: ElevatedButton.styleFrom(
              backgroundColor: _green,
              disabledBackgroundColor: _green.withOpacity(0.55),
              elevation: 2,
              shadowColor: _green.withOpacity(0.3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: _subiendoExcel
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(
                    Icons.upload_file_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
            label: Text(
              _subiendoExcel ? _progresoMensaje : 'Cargar Excel',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 15,
                letterSpacing: 0.4,
              ),
            ),
          ),
        ),
        if (_subiendoExcel) ...[
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: _progresoValor,
              backgroundColor: _green.withOpacity(0.2),
              color: _green,
              minHeight: 6,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSectionLabel(String text) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: _purple,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          text,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: Color(0xFF1A1A2E),
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }

  Widget _buildGrid() {
    final modulos = [
      _ModuloData(
        titulo: 'Gestión\nUsuarios',
        icono: Icons.people_rounded,
        color: _purple,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => UsuariosScreen(nombres: nombres)),
        ),
      ),
      _ModuloData(
        titulo: 'Clasificación\nde Puestos',
        icono: Icons.account_tree_rounded,
        color: _purpleDark,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => MofScreen(nombres: nombres)),
        ),
      ),
      _ModuloData(
        titulo: 'Calibración\nde Factores',
        icono: Icons.tune_rounded,
        color: _purpleLight,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CalibracionScreen(nombres: nombres),
          ),
        ),
      ),
      _ModuloData(
        titulo: 'Valorización',
        icono: Icons.calculate_rounded,
        color: _green,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ValorizacionScreen(nombres: nombres),
          ),
        ),
      ),
      _ModuloData(
        titulo: 'Visualización\nde Escalas',
        icono: Icons.bar_chart_rounded,
        color: _greenDark,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => EscalaScreen(nombres: nombres)),
        ),
      ),
      _ModuloData(
        titulo: 'Beneficios',
        icono: Icons.card_giftcard_rounded,
        color: const Color(0xFFE07B39),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => BeneficiosScreen(nombres: nombres)),
        ),
      ),
      _ModuloData(
        titulo: 'Enviar\nMensaje',
        icono: Icons.send_rounded,
        color: const Color(0xFF1565C0),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => EnviarMensajeScreen(nombres: nombres),
          ),
        ),
      ),
      _ModuloData(
        titulo: 'Mensajes\nEnviados',
        icono: Icons.outbox_rounded,
        color: const Color(0xFF00796B),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MensajesEnviadosScreen(nombres: nombres),
          ),
        ),
      ),
    ];

    const spacing = 14.0;

    // Columnas y alto de tarjeta calculados en base al ancho disponible
    // real (no al ancho total de la ventana), para que se vean bien tanto
    // en móvil como en pantallas anchas.
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = Responsive.gridColumns(context);
        final cardWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        final cardHeight = cardWidth / 1.55;

        return GridView.builder(
          padding: EdgeInsets.zero,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
            mainAxisExtent: cardHeight,
          ),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: modulos.length,
          itemBuilder: (context, i) => _buildModuloCard(modulos[i]),
        );
      },
    );
  }

  Widget _buildModuloCard(_ModuloData m) {
    return GestureDetector(
      onTap: m.onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [m.color, m.color.withOpacity(0.78)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: m.color.withOpacity(0.28),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(m.icono, color: Colors.white, size: 24),
                ),
                if (m.badge > 0)
                  Positioned(
                    top: -6,
                    right: -6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: Text(
                        m.badge > 99 ? '99+' : '${m.badge}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              m.titulo,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 13,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModuloData {
  final String titulo;
  final IconData icono;
  final Color color;
  final VoidCallback onTap;
  final int badge;
  const _ModuloData({
    required this.titulo,
    required this.icono,
    required this.color,
    required this.onTap,
    this.badge = 0,
  });
}

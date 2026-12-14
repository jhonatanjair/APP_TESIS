import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../utils/responsive.dart';
import '../../widgets/web_components.dart';
import '../../widgets/web_shell.dart';
import '../login/login_screen.dart';
import '../home/usuarios_screen.dart';
import '../mof/mof_screen.dart';
import '../perfil/perfil_screen.dart';
import '../perfil/calibracion_screen.dart';
import '../home/valorizacion_screen.dart';
import '../home/escala_screen.dart';
import 'analisis_salarial_screen.dart';
import 'detalle_escala_screen.dart';
import '../mensajes/mensajes_screen.dart';

class DirectorioScreen extends StatefulWidget {
  const DirectorioScreen({super.key});

  @override
  State<DirectorioScreen> createState() => _DirectorioScreenState();
}

class _DirectorioScreenState extends State<DirectorioScreen>
    with SingleTickerProviderStateMixin {
  int totalPuestos = 0;
  int totalUsuarios = 0;
  String nombres = '';
  bool _loading = true;
  int _noLeidos = 0;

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
    final indicadores = await ApiService.getIndicadores();
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      totalPuestos = indicadores['total_puestos'] ?? 0;
      totalUsuarios = indicadores['total_usuarios'] ?? 0;
      nombres = prefs.getString('nombres') ?? '';
      _loading = false;
    });
    final noLeidos = await ApiService.getNoLeidos();
    setState(() => _noLeidos = noLeidos);
    _animController?.forward();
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

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) return _buildWebLayout();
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
                          _buildSectionLabel('Funciones'),
                          const SizedBox(height: 6),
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

  // ─────────────────────────── Layout web ───────────────────────────

  Widget _buildWebLayout() {
    // Formato "APELLIDO APELLIDO NOMBRE": el nombre de pila es la 3.ª palabra.
    final partes = nombres.trim().split(RegExp(r'\s+'));
    final pila = partes.length >= 3 ? partes[2] : partes.first;
    final firstName = pila.isEmpty
        ? ''
        : pila[0].toUpperCase() + pila.substring(1).toLowerCase();
    return WebShell(
      nombres: nombres,
      activeRoute: 'dashboard',
      title: 'Panel de Directorio',
      body: _loading
          ? const WebStateMessage.loading()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '¡Hola, $firstName!',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: kWebText,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Panel de Directorio: estructura remunerativa, escalas y análisis salarial.',
                  style: TextStyle(fontSize: 13, color: Colors.black54),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _buildKpiWeb(
                        '$totalUsuarios',
                        'Usuarios registrados',
                        Icons.people_alt_rounded,
                        _purple,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildKpiWeb(
                        '$totalPuestos',
                        'Puestos en el MOF',
                        Icons.account_tree_rounded,
                        _greenDark,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildKpiWeb(
                        '$_noLeidos',
                        'Mensajes sin leer',
                        Icons.mark_email_unread_rounded,
                        const Color(0xFFE07B39),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                const Text(
                  'Accesos rápidos',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: kWebText,
                  ),
                ),
                const SizedBox(height: 12),
                _buildModulosWeb(_modulos),
              ],
            ),
    );
  }

  Widget _buildKpiWeb(String valor, String label, IconData icon, Color color) {
    return WebCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                valor,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: color,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(fontSize: 13, color: Colors.black54),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModulosWeb(List<_ModuloData> modulos) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 16.0;
        final columnas = constraints.maxWidth >= 900 ? 4 : 2;
        final ancho =
            (constraints.maxWidth - spacing * (columnas - 1)) / columnas;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final m in modulos)
              SizedBox(width: ancho, child: _buildModuloCardWeb(m)),
          ],
        );
      },
    );
  }

  Widget _buildModuloCardWeb(_ModuloData m) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: m.onTap,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: m.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(m.icono, color: m.color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  m.titulo.replaceAll('\n', ' '),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: kWebText,
                  ),
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: Colors.grey.shade400,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ────────────────────────── Layout móvil ──────────────────────────

  Widget _buildHeader() {
    final firstName = nombres.split(' ').first;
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
                      'Panel de Directorio',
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
                  Icons.person_outline_rounded,
                  color: Colors.white,
                ),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PerfilScreen(nombres: nombres),
                  ),
                ),
              ),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.notifications_rounded,
                      color: Colors.white,
                    ),
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MensajesScreen(nombres: nombres),
                        ),
                      );
                      final noLeidos = await ApiService.getNoLeidos();
                      setState(() => _noLeidos = noLeidos);
                    },
                  ),
                  if (_noLeidos > 0)
                    Positioned(
                      top: 6,
                      right: 6,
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
                          _noLeidos > 99 ? '99+' : '$_noLeidos',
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
              IconButton(
                icon: const Icon(Icons.logout_rounded, color: Colors.white),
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
                'Indicadores Clave de Directorio',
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

  List<_ModuloData> get _modulos => [
      _ModuloData(
        titulo: 'Gestión\nUsuario',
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
        titulo: 'Análisis\nSalarial',
        icono: Icons.manage_accounts_rounded,
        color: const Color(0xFF1565C0),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AnalisisSalarialScreen(nombres: nombres),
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
        titulo: 'Detalle\nde Escalas',
        icono: Icons.table_chart_rounded,
        color: const Color(0xFFE07B39),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetalleEscalaScreen(nombres: nombres),
          ),
        ),
      ),
  ];

  Widget _buildGrid() {
    final modulos = _modulos;
    const spacing = 14.0;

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

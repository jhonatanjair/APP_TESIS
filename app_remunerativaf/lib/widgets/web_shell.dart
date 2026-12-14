import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../utils/responsive.dart';
import '../screens/login/login_screen.dart';
import '../screens/perfil/perfil_screen.dart';
import '../screens/home/usuarios_screen.dart';
import '../screens/mof/mof_screen.dart';
import '../screens/perfil/calibracion_screen.dart';
import '../screens/home/valorizacion_screen.dart';
import '../screens/home/escala_screen.dart';
import '../screens/home/beneficios_screen.dart';
import '../screens/mensajes/enviar_mensaje_screen.dart';
import '../screens/mensajes/mensajes_enviados_screen.dart';
import '../screens/mensajes/mensajes_screen.dart';
import '../screens/directorio/analisis_salarial_screen.dart';
import '../screens/directorio/detalle_escala_screen.dart';
import '../screens/trabajador/mi_puesto_salario_screen.dart';
import '../screens/trabajador/valoracion_puestos_screen.dart';
import '../screens/trabajador/historial_screen.dart';

class _NavEntry {
  final String route;
  final String label;
  final IconData icon;
  final Widget Function(String nombres)? builder;
  const _NavEntry(this.route, this.label, this.icon, this.builder);
}

/// Menú del administrador (rol por defecto).
final List<_NavEntry> _navItemsAdmin = [
  const _NavEntry('dashboard', 'Dashboard', Icons.dashboard_rounded, null),
  _NavEntry(
    'usuarios',
    'Gestión Usuarios',
    Icons.people_alt_rounded,
    (n) => UsuariosScreen(nombres: n),
  ),
  _NavEntry(
    'mof',
    'Clasificación de Puestos',
    Icons.account_tree_rounded,
    (n) => MofScreen(nombres: n),
  ),
  _NavEntry(
    'calibracion',
    'Calibración de Factores',
    Icons.tune_rounded,
    (n) => CalibracionScreen(nombres: n),
  ),
  _NavEntry(
    'valorizacion',
    'Valoración',
    Icons.calculate_rounded,
    (n) => ValorizacionScreen(nombres: n),
  ),
  _NavEntry(
    'escala',
    'Visualización de Escalas',
    Icons.bar_chart_rounded,
    (n) => EscalaScreen(nombres: n),
  ),
  _NavEntry(
    'beneficios',
    'Beneficios',
    Icons.card_giftcard_rounded,
    (n) => BeneficiosScreen(nombres: n),
  ),
  _NavEntry(
    'enviar_mensaje',
    'Enviar Mensaje',
    Icons.send_rounded,
    (n) => EnviarMensajeScreen(nombres: n),
  ),
  _NavEntry(
    'mensajes_enviados',
    'Mensajes Enviados',
    Icons.outbox_rounded,
    (n) => MensajesEnviadosScreen(nombres: n),
  ),
];

/// Menú del rol Directorio (DIR): mismos módulos que su dashboard móvil.
final List<_NavEntry> _navItemsDirectorio = [
  const _NavEntry('dashboard', 'Dashboard', Icons.dashboard_rounded, null),
  _NavEntry(
    'usuarios',
    'Gestión Usuarios',
    Icons.people_alt_rounded,
    (n) => UsuariosScreen(nombres: n),
  ),
  _NavEntry(
    'mof',
    'Clasificación de Puestos',
    Icons.account_tree_rounded,
    (n) => MofScreen(nombres: n),
  ),
  _NavEntry(
    'calibracion',
    'Calibración de Factores',
    Icons.tune_rounded,
    (n) => CalibracionScreen(nombres: n),
  ),
  _NavEntry(
    'valorizacion',
    'Valoración',
    Icons.calculate_rounded,
    (n) => ValorizacionScreen(nombres: n),
  ),
  _NavEntry(
    'analisis_salarial',
    'Análisis Salarial',
    Icons.manage_accounts_rounded,
    (n) => AnalisisSalarialScreen(nombres: n),
  ),
  _NavEntry(
    'escala',
    'Visualización de Escalas',
    Icons.bar_chart_rounded,
    (n) => EscalaScreen(nombres: n),
  ),
  _NavEntry(
    'detalle_escala',
    'Detalle de Escalas',
    Icons.table_chart_rounded,
    (n) => DetalleEscalaScreen(nombres: n),
  ),
];

/// Menú del rol Trabajador (TRAB).
final List<_NavEntry> _navItemsTrabajador = [
  const _NavEntry('dashboard', 'Inicio', Icons.dashboard_rounded, null),
  _NavEntry(
    'mi_puesto',
    'Mi Puesto y Salario',
    Icons.work_rounded,
    (n) => MiPuestoSalarioScreen(nombres: n),
  ),
  _NavEntry(
    'valoracion_puestos',
    'Valoración de Puestos',
    Icons.calculate_rounded,
    (n) => ValoracionPuestosScreen(nombres: n),
  ),
  _NavEntry(
    'historial',
    'Mi Historial',
    Icons.history_rounded,
    (n) => HistorialScreen(nombres: n),
  ),
  _NavEntry(
    'beneficios',
    'Beneficios',
    Icons.card_giftcard_rounded,
    (n) => BeneficiosScreen(nombres: n, mostrarBotonAgregar: false),
  ),
];

List<_NavEntry> _navItemsPara(String? rol) {
  switch (rol) {
    case 'DIR':
      return _navItemsDirectorio;
    case 'TRAB':
      return _navItemsTrabajador;
    default:
      return _navItemsAdmin;
  }
}

/// Shell de navegación persistente (sidebar + barra superior) para la
/// versión web. Cada pantalla de nivel superior se envuelve en este widget
/// para compartir la misma navegación.
class WebShell extends StatefulWidget {
  final String nombres;
  final String activeRoute;
  final String title;
  final Widget body;

  const WebShell({
    super.key,
    required this.nombres,
    required this.activeRoute,
    required this.title,
    required this.body,
  });

  @override
  State<WebShell> createState() => _WebShellState();
}

class _WebShellState extends State<WebShell> {
  static const Color _purple = Color(0xFF6B2D8B);
  static const Color _purpleLight = Color(0xFF9C4DBB);
  static const Color _purpleDark = Color(0xFF4A1D62);
  static const Color _sidebarBg = Color(0xFF2A1740);
  static const Color _bg = Color(0xFFF4F0F8);

  bool _sidebarExpanded = true;
  int _noLeidos = 0;

  /// Rol del usuario en sesión; se guarda en memoria para que el menú no
  /// "parpadee" al navegar entre pantallas.
  static String? _rolCache;
  static bool _rolCargado = false;
  String? _rol = _rolCache;
  bool _rolListo = _rolCargado;

  @override
  void initState() {
    super.initState();
    _cargarNoLeidos();
    _cargarRol();
  }

  Future<void> _cargarRol() async {
    final rol = await AuthService.getRol();
    _rolCache = rol;
    _rolCargado = true;
    if (mounted) {
      setState(() {
        _rol = rol;
        _rolListo = true;
      });
    }
  }

  List<_NavEntry> get _navItems {
    // Mientras no se conoce el rol solo se muestra "Dashboard", para no
    // enseñar opciones de administrador a otros roles.
    if (!_rolListo) return _navItemsAdmin.take(1).toList();
    return _navItemsPara(_rol);
  }

  Future<void> _cargarNoLeidos() async {
    final n = await ApiService.getNoLeidos();
    if (mounted) setState(() => _noLeidos = n);
  }

  Future<void> _logout() async {
    await AuthService.logout();
    _rolCache = null;
    _rolCargado = false;
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (_) => false,
      );
    }
  }

  String get _firstName {
    final partes = widget.nombres.trim().split(RegExp(r'\s+'));
    if (partes.isEmpty || partes.first.isEmpty) return '?';
    return partes.length >= 3 ? partes[2] : partes.first;
  }

  void _onNavTap(_NavEntry item) {
    if (item.route == widget.activeRoute) return;
    if (item.builder == null) {
      // "Dashboard": la pantalla raíz siempre queda debajo en la pila.
      Navigator.popUntil(context, (route) => route.isFirst);
      return;
    }
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => item.builder!(widget.nombres)),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Row(
        children: [
          _buildSidebar(),
          Expanded(
            child: Column(
              children: [
                _buildTopBar(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: ResponsiveContent(
                      maxWidth: 1100,
                      child: widget.body,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    final width = _sidebarExpanded ? 260.0 : 76.0;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: width,
      color: _sidebarBg,
      // El contenido se maqueta siempre a 260 px y se recorta mientras el
      // contenedor anima su ancho: así el Row nunca recibe menos espacio
      // del que necesita (era el overflow de 2 px / 80 px).
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.centerLeft,
          minWidth: 260,
          maxWidth: 260,
          child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            child: Row(
              children: [
                Image.asset('assets/logo_uss.png', width: 36, height: 36),
                if (_sidebarExpanded) ...[
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Sistema de Gestión\nde Estructura Remunerativa',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Divider(color: Colors.white12, height: 1),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              children: _navItems.map((item) => _buildNavTile(item)).toList(),
            ),
          ),
          const Divider(color: Colors.white12, height: 1),
          _buildSideAction(
            icon: Icons.logout_rounded,
            label: 'Cerrar sesión',
            onTap: _logout,
          ),
          const SizedBox(height: 12),
        ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavTile(_NavEntry item) {
    final active = item.route == widget.activeRoute;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Material(
        color: active ? _purple : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => _onNavTap(item),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
            child: Row(
              children: [
                Icon(item.icon, color: Colors.white, size: 20),
                if (_sidebarExpanded) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item.label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSideAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 22),
          child: Row(
            children: [
              Icon(icon, color: Colors.white70, size: 20),
              if (_sidebarExpanded) ...[
                const SizedBox(width: 12),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [_purpleDark, _purple, _purpleLight],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.menu_rounded, color: Colors.white),
            tooltip: 'Mostrar/ocultar menú',
            onPressed: () =>
                setState(() => _sidebarExpanded = !_sidebarExpanded),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              widget.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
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
                      builder: (_) => MensajesScreen(nombres: widget.nombres),
                    ),
                  );
                  _cargarNoLeidos();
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
          const SizedBox(width: 8),
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PerfilScreen(nombres: widget.nombres),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 15,
                    backgroundColor: Colors.white.withOpacity(0.18),
                    child: Text(
                      _firstName.isNotEmpty ? _firstName[0].toUpperCase() : '?',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _firstName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

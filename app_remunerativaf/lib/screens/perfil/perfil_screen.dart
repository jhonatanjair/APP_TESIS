import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:typed_data';
import '../../services/api_service.dart';
import '../../widgets/web_shell.dart';

class PerfilScreen extends StatefulWidget {
  final String nombres;
  const PerfilScreen({super.key, required this.nombres});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen>
    with SingleTickerProviderStateMixin {
  Map<String, dynamic>? _perfil;
  bool _loading = true;
  bool _editando = false;
  bool _guardando = false;
  bool _subiendoFoto = false;
  Uint8List? _fotoBytes;

  final _emailController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _picker = ImagePicker();

  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  // Color palette consistent with rest of app
  static const Color _primary = Color(0xFF3A1060);
  static const Color _mid = Color(0xFF6B2D8B);
  static const Color _light = Color(0xFF9C4DBC);
  static const Color _green = Color(0xFF7DC242);
  static const Color _bg = Color(0xFFF3F0F7);

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _cargarPerfil();
  }

  @override
  void dispose() {
    _animController.dispose();
    _emailController.dispose();
    _telefonoController.dispose();
    super.dispose();
  }

  Future<void> _cargarPerfil() async {
    final data = await ApiService.getPerfil();
    final prefs = await SharedPreferences.getInstance();
    final dni = data['dni'] ?? '';
    final fotoGuardada = prefs.getString('foto_perfil_$dni');

    setState(() {
      _perfil = data;
      if (fotoGuardada != null) {
        _perfil?['foto_local'] = fotoGuardada;
      }
      _emailController.text = data['email'] ?? '';
      _telefonoController.text = data['telefono'] ?? '';
      _loading = false;
    });
    _animController.forward();
  }

  Future<void> _seleccionarFoto() async {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Cambiar foto de perfil',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _primary,
                  ),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _mid.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.camera_alt, color: _mid),
                ),
                title: const Text(
                  'Tomar foto',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _tomarFoto(ImageSource.camera);
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _mid.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.photo_library, color: _mid),
                ),
                title: const Text(
                  'Elegir de galería',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _tomarFoto(ImageSource.gallery);
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _tomarFoto(ImageSource source) async {
    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 400,
      imageQuality: 50,
    );
    if (picked == null) return;

    setState(() => _subiendoFoto = true);

    final bytes = await picked.readAsBytes(); // funciona en web y móvil
    final base64Str = base64Encode(bytes);
    final prefs = await SharedPreferences.getInstance();
    final dni = _perfil?['dni'] ?? '';
    await prefs.setString('foto_perfil_$dni', base64Str);

    await ApiService.updateFoto(bytes, picked.name);

    setState(() {
      _subiendoFoto = false;
      _fotoBytes = bytes;
      _perfil?['foto_local'] = base64Str;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white, size: 18),
              SizedBox(width: 8),
              Text('Foto actualizada correctamente'),
            ],
          ),
          backgroundColor: _green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  Future<void> _guardar() async {
    setState(() => _guardando = true);
    final result = await ApiService.updatePerfil(
      email: _emailController.text.trim(),
      telefono: _telefonoController.text.trim(),
    );
    setState(() {
      _guardando = false;
      _editando = false;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Actualizado'),
          backgroundColor: _green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  Widget _buildAvatar() {
    Widget avatarContent;

    if (_subiendoFoto) {
      avatarContent = Container(
        width: 110,
        height: 110,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          // ignore: deprecated_member_use
          color: Colors.white.withOpacity(0.2),
        ),
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    } else if (_fotoBytes != null) {
      avatarContent = ClipOval(
        child: Image.memory(
          _fotoBytes!,
          width: 110,
          height: 110,
          fit: BoxFit.cover,
        ),
      );
    } else {
      final fotoLocal = _perfil?['foto_local'];
      if (fotoLocal != null) {
        try {
          final bytes = base64Decode(fotoLocal);
          avatarContent = ClipOval(
            child: Image.memory(
              bytes,
              width: 110,
              height: 110,
              fit: BoxFit.cover,
            ),
          );
        } catch (e) {
          avatarContent = _defaultAvatar();
        }
      } else {
        avatarContent = _defaultAvatar();
      }
    }

    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [Colors.white, Color(0xFFE0C8F0)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: _primary.withOpacity(0.4),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: avatarContent,
        ),
        GestureDetector(
          onTap: _seleccionarFoto,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _green,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: _green.withOpacity(0.4),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
          ),
        ),
      ],
    );
  }

  Widget _defaultAvatar() {
    final initial = (widget.nombres.isNotEmpty)
        ? widget.nombres[0].toUpperCase()
        : '?';
    return Container(
      width: 110,
      height: 110,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [_light, _mid],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Text(
          initial,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 44,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  String _rolDisplay(String? codigo) {
    switch (codigo) {
      case 'RR.HH':
        return 'Administrador';
      case 'DIR':
        return 'Director';
      case 'TRAB':
        return 'Trabajador';
      default:
        return codigo ?? 'N/A';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) return _buildWebLayout();
    return _buildMobileLayout();
  }

  Widget _buildWebLayout() {
    if (_loading || _perfil == null) {
      return WebShell(
        nombres: widget.nombres,
        activeRoute: 'perfil',
        title: 'Mi Perfil',
        body: const SizedBox(
          height: 300,
          child: Center(child: CircularProgressIndicator(color: _mid)),
        ),
      );
    }

    final rolCodigo = _perfil?['rol'] as String?;
    final rolNombre = _rolDisplay(rolCodigo);
    final departamento = _perfil?['contrato']?['departamento'] as String?;

    return WebShell(
      nombres: widget.nombres,
      activeRoute: 'perfil',
      title: 'Mi Perfil',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Mi Perfil',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1A2E),
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Consulta y administra tu información personal.',
            style: TextStyle(fontSize: 12, color: Colors.black54),
          ),
          const SizedBox(height: 16),
          _buildResumenCardWeb(rolCodigo, rolNombre),
          const SizedBox(height: 16),
          _buildDatosCardWeb(rolNombre, departamento),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _mid.withOpacity(0.06),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded, size: 16, color: _mid),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Mantén tu información personal actualizada para una mejor experiencia en el sistema.',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: Colors.grey.shade700,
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

  Widget _buildResumenCardWeb(String? rolCodigo, String rolNombre) {
    final nombreCompleto = _formatearNombreCompleto(_perfil?['nombres'] ?? '');
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _primary.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildAvatar(),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nombreCompleto,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
                const SizedBox(height: 6),
                if (rolCodigo != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: _mid.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      rolCodigo,
                      style: TextStyle(
                        fontSize: 11,
                        color: _mid,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                const SizedBox(height: 4),
                Text(
                  'Rol: $rolNombre',
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          _buildResumenDato(
            Icons.email_outlined,
            'Correo electronico',
            _perfil?['email'] ?? 'Sin email',
          ),
          const SizedBox(width: 24),
          _buildResumenDato(
            Icons.badge_outlined,
            'Perfil de acceso',
            rolNombre,
          ),
        ],
      ),
    );
  }

  Widget _buildResumenDato(IconData icon, String label, String value) {
    return SizedBox(
      width: 190,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: _mid),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF1A1A2E),
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDatosCardWeb(String rolNombre, String? departamento) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _primary.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _mid.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.person_outline_rounded,
                    color: _mid,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Información personal',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),
                ),
                if (!_editando)
                  TextButton.icon(
                    onPressed: () => setState(() => _editando = true),
                    icon: const Icon(
                      Icons.edit_outlined,
                      size: 16,
                      color: _mid,
                    ),
                    label: const Text(
                      'Editar información',
                      style: TextStyle(
                        color: _mid,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                else
                  Row(
                    children: [
                      TextButton(
                        onPressed: () => setState(() => _editando = false),
                        child: const Text(
                          'Cancelar',
                          style: TextStyle(color: Colors.black54),
                        ),
                      ),
                      const SizedBox(width: 4),
                      ElevatedButton(
                        onPressed: _guardando ? null : _guardar,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _green,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: _guardando
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'Guardar',
                                style: TextStyle(color: Colors.white),
                              ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _campoInfoWeb(
                      icon: Icons.badge_outlined,
                      label: 'DNI',
                      valor: _perfil?['dni'] ?? '',
                    ),
                    const SizedBox(width: 24),
                    _campoInfoWeb(
                      icon: Icons.phone_outlined,
                      label: 'Teléfono',
                      valor: _telefonoController.text,
                      editable: true,
                      controller: _telefonoController,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _campoInfoWeb(
                      icon: Icons.email_outlined,
                      label: 'Correo electrónico',
                      valor: _emailController.text,
                      editable: true,
                      controller: _emailController,
                    ),
                    const SizedBox(width: 24),
                    _campoInfoWeb(
                      icon: Icons.cake_outlined,
                      label: 'Fecha de nacimiento',
                      valor: _formatearFecha(_perfil?['fecha_nac'] ?? ''),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _campoInfoWeb(
                      icon: Icons.person_outline,
                      label: 'Nombre completo',
                      valor: _formatearNombreCompleto(
                        _perfil?['nombres'] ?? '',
                      ),
                    ),
                    const SizedBox(width: 24),
                    _campoInfoWeb(
                      icon: Icons.apartment_outlined,
                      label: 'Área / Departamento',
                      valor: departamento ?? 'Sin asignar',
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _campoInfoWeb(
                      icon: Icons.shield_outlined,
                      label: 'Rol / Cargo en el sistema',
                      valor: rolNombre,
                    ),
                    const SizedBox(width: 24),
                    const Expanded(child: SizedBox.shrink()),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _campoInfoWeb({
    required IconData icon,
    required String label,
    required String valor,
    bool editable = false,
    TextEditingController? controller,
  }) {
    return Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: _bg,
              borderRadius: BorderRadius.circular(9),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 16, color: _mid),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _editando && editable && controller != null
                ? TextField(
                    controller: controller,
                    style: const TextStyle(
                      fontSize: 13,
                      color: _primary,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: InputDecoration(
                      labelText: label,
                      labelStyle: TextStyle(color: _mid, fontSize: 11),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                      border: const UnderlineInputBorder(),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 10.5,
                          color: Colors.grey.shade500,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        valor.isEmpty ? 'Sin datos' : valor,
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: Color(0xFF1A1A2E),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
          ),
          if (editable && !_editando)
            Icon(Icons.edit_outlined, size: 14, color: Colors.grey.shade400),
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
          _loading
              ? const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(color: Color(0xFF6B2D8B)),
                  ),
                )
              : Expanded(
                  child: FadeTransition(
                    opacity: _fadeAnim,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      child: Column(
                        children: [
                          _buildProfileTop(),
                          const SizedBox(height: 16),
                          if (_perfil?['clasificacion'] != null)
                            _buildClasificacionCard(),
                          const SizedBox(height: 16),
                          _buildDatosCard(),
                          const SizedBox(height: 20),
                          _buildBotones(),
                        ],
                      ),
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF3A1060), Color(0xFF6B2D8B), Color(0xFF9C4DBC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 16, 20),
          child: Row(
            children: [
              // Back button
              Container(
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    color: Colors.white,
                    size: 18,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hola, ${_capitalizar(_primerNombre(widget.nombres))}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileTop() {
    return Transform.translate(
      offset: const Offset(0, -20),
      child: Column(
        children: [
          _buildAvatar(),
          const SizedBox(height: 12),
          Text(
            _formatearNombreCompleto(_perfil?['nombres'] ?? ''),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: _primary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: _mid.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _perfil?['rol'] ?? '',
              style: TextStyle(
                fontSize: 13,
                color: _mid,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClasificacionCard() {
    final clas = _perfil!['clasificacion'];
    final items = [
      {
        'icon': Icons.category_outlined,
        'label': 'Categoría',
        'value': clas['categoria'],
      },
      {
        'icon': Icons.person_outline,
        'label': 'Perfil',
        'value': clas['perfil'],
      },
      {'icon': Icons.bar_chart, 'label': 'Nivel', 'value': clas['nivel']},
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_green.withOpacity(0.85), const Color(0xFF5BA832)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _green.withOpacity(0.35),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: items.map((item) {
          return Expanded(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    item['icon'] as IconData,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  item['label'] as String,
                  style: const TextStyle(color: Colors.white70, fontSize: 10),
                ),
                const SizedBox(height: 2),
                Text(
                  item['value'] ?? '',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDatosCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _primary.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: _mid.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.assignment_ind_outlined,
                    color: _mid,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Información personal',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: _primary,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          _buildCampoInfo(Icons.badge_outlined, 'DNI', _perfil?['dni'] ?? ''),
          _buildDivider(),
          _buildCampoEditable(
            Icons.phone_outlined,
            'Teléfono',
            _telefonoController,
          ),
          _buildDivider(),
          _buildCampoEditable(
            Icons.email_outlined,
            'Correo electrónico',
            _emailController,
          ),
          _buildDivider(),
          _buildCampoInfo(
            Icons.cake_outlined,
            'Fecha de Nacimiento',
            _formatearFecha(_perfil?['fecha_nac'] ?? ''),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() => const Divider(height: 1, indent: 56, endIndent: 16);

  Widget _buildCampoInfo(IconData icon, String label, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: _mid, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  valor.isEmpty ? 'Sin datos' : valor,
                  style: TextStyle(
                    fontSize: 14,
                    color: _primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCampoEditable(
    IconData icon,
    String label,
    TextEditingController controller,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: _editando
          ? TextField(
              controller: controller,
              style: TextStyle(fontSize: 14, color: _primary),
              decoration: InputDecoration(
                labelText: label,
                labelStyle: TextStyle(color: _mid, fontSize: 13),
                prefixIcon: Icon(icon, color: _mid, size: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: _mid, width: 2),
                ),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 12,
                ),
              ),
            )
          : Row(
              children: [
                Icon(icon, color: _mid, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade500,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        controller.text.isEmpty ? 'Sin datos' : controller.text,
                        style: TextStyle(
                          fontSize: 14,
                          color: _primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!_editando)
                  Icon(
                    Icons.edit_outlined,
                    color: Colors.grey.shade400,
                    size: 16,
                  ),
              ],
            ),
    );
  }

  String _formatearFecha(String fecha) {
    if (fecha.isEmpty) return '';
    try {
      final partes = fecha.split('-');
      if (partes.length == 3) {
        return '${partes[2]}/${partes[1]}/${partes[0]}';
      }
    } catch (_) {}
    return fecha;
  }

  String _capitalizar(String texto) {
    if (texto.isEmpty) return texto;
    return texto[0].toUpperCase() + texto.substring(1).toLowerCase();
  }

  String _formatearNombreCompleto(String nombreCompleto) {
    if (nombreCompleto.isEmpty) return '';
    final partes = nombreCompleto.trim().split(RegExp(r'\s+'));
    if (partes.length < 3) {
      return partes.map(_capitalizar).join(' ');
    }

    final apellidos = partes.sublist(0, 2);
    final nombres = partes.sublist(2);
    final reordenado = [...nombres, ...apellidos];
    return reordenado.map(_capitalizar).join(' ');
  }

  String _primerNombre(String nombreCompleto) {
    if (nombreCompleto.isEmpty) return nombreCompleto;
    final partes = nombreCompleto.trim().split(RegExp(r'\s+'));
    if (partes.length >= 3) return partes[2];
    return partes.first; // fallback
  }

  Widget _buildBotones() {
    if (!_editando) {
      return SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton.icon(
          onPressed: () => setState(() => _editando = true),
          icon: const Icon(Icons.edit_outlined, color: Colors.white, size: 18),
          label: const Text(
            'Editar información',
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: _mid,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            shadowColor: _mid.withOpacity(0.4),
          ),
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 52,
            child: OutlinedButton.icon(
              onPressed: () => setState(() => _editando = false),
              icon: const Icon(Icons.close, size: 18),
              label: const Text('Cancelar'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.grey.shade700,
                side: BorderSide(color: Colors.grey.shade300, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _guardando ? null : _guardar,
              icon: _guardando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.check, color: Colors.white, size: 18),
              label: Text(
                _guardando ? 'Guardando...' : 'Guardar',
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _green,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

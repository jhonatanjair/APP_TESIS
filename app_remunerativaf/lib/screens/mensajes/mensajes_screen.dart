import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/web_components.dart';
import '../../widgets/web_shell.dart';

class MensajesScreen extends StatefulWidget {
  final String nombres;
  const MensajesScreen({super.key, required this.nombres});

  @override
  State<MensajesScreen> createState() => _MensajesScreenState();
}

class _MensajesScreenState extends State<MensajesScreen> {
  List<dynamic> _mensajes = [];
  bool _loading = true;

  static const Color _purple = Color(0xFF6B2D8B);
  static const Color _purpleDark = Color(0xFF3A1060);
  static const Color _green = Color(0xFF7DC242);
  static const Color _bg = Color(0xFFF4F0F8);

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() => _loading = true);
    final data = await ApiService.getMensajes();
    setState(() {
      _mensajes = data;
      _loading = false;
    });
  }

  Future<void> _abrirMensaje(dynamic m) async {
    if (!(m['leido'] as bool)) {
      await ApiService.marcarLeido(m['id']);
      setState(() => m['leido'] = true);
    }
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _buildDetalle(m),
    );
  }

  Widget _buildDetalle(dynamic m) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _purple.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.notifications_rounded,
                  color: _purple,
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Text(
                  'RR.HH',
                  style: TextStyle(
                    color: _purple,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const Spacer(),
                Text(
                  _formatFecha(m['fecha']),
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            m['titulo'],
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D1040),
            ),
          ),
          const SizedBox(height: 10),
          const Divider(),
          const SizedBox(height: 10),
          Text(
            m['contenido'],
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade700,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  String _formatFecha(String fecha) {
    try {
      final dt = DateTime.parse(fecha);
      return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    } catch (_) {
      return fecha;
    }
  }

  @override
  Widget build(BuildContext context) {
    final noLeidos = _mensajes.where((m) => !(m['leido'] as bool)).length;

    if (kIsWeb) return _buildWebLayout(noLeidos);
    return Scaffold(
      backgroundColor: _bg,
      body: Column(
        children: [
          // Header
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [_purpleDark, _purple, Color(0xFF9C4DBB)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 12,
              left: 8,
              right: 16,
              bottom: 20,
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    color: Colors.white,
                    size: 18,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Mensajes',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        noLeidos > 0 ? '$noLeidos sin leer' : 'Todo leído',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.75),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                if (noLeidos > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: _green,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$noLeidos nuevo${noLeidos > 1 ? 's' : ''}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Lista
          _loading
              ? const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(color: _purple),
                  ),
                )
              : _mensajes.isEmpty
              ? Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.mark_email_read_outlined,
                          size: 64,
                          color: Colors.grey.shade300,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No tienes mensajes',
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : Expanded(
                  child: RefreshIndicator(
                    onRefresh: _cargar,
                    color: _purple,
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                      itemCount: _mensajes.length,
                      itemBuilder: (context, i) => _buildCard(_mensajes[i]),
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  // ─────────────────────────── Layout web ───────────────────────────

  /// Solo web: mensaje abierto en el panel de lectura.
  dynamic _seleccionado;

  Future<void> _seleccionarWeb(dynamic m) async {
    setState(() => _seleccionado = m);
    if (!(m['leido'] as bool)) {
      await ApiService.marcarLeido(m['id']);
      if (mounted) setState(() => m['leido'] = true);
    }
  }

  Widget _buildWebLayout(int noLeidos) {
    return WebShell(
      nombres: widget.nombres,
      activeRoute: 'mensajes',
      title: 'Mensajes',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WebPageHeader(
            title: 'Mensajes',
            subtitle: noLeidos > 0
                ? '$noLeidos mensaje${noLeidos > 1 ? 's' : ''} sin leer'
                : 'Todo leído',
            actions: [
              OutlinedButton.icon(
                onPressed: _loading ? null : _cargar,
                style: OutlinedButton.styleFrom(
                  foregroundColor: _purple,
                  side: BorderSide(color: _purple.withOpacity(0.3)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Actualizar'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (_loading)
            const WebStateMessage.loading()
          else if (_mensajes.isEmpty)
            const WebCard(
              child: WebStateMessage(
                icon: Icons.mark_email_read_outlined,
                message: 'No tienes mensajes',
              ),
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 380,
                  child: WebCard(
                    padding: EdgeInsets.zero,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Column(
                        children: [
                          for (final m in _mensajes) _buildItemWeb(m),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(child: _buildLecturaWeb()),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildItemWeb(dynamic m) {
    final leido = m['leido'] as bool;
    final activo = _seleccionado != null && m['id'] == _seleccionado['id'];
    return Material(
      color: activo
          ? _purple.withOpacity(0.08)
          : (leido ? Colors.white : const Color(0xFFFBF7FE)),
      child: InkWell(
        onTap: () => _seleccionarWeb(m),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: activo ? _purple : Colors.transparent,
                width: 3,
              ),
              bottom: BorderSide(color: Colors.grey.shade100),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 5, right: 10),
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: leido ? Colors.transparent : _purple,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            m['titulo'] ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: leido
                                  ? FontWeight.w500
                                  : FontWeight.bold,
                              fontSize: 13.5,
                              color: const Color(0xFF2D1040),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _formatFecha(m['fecha'] ?? ''),
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      m['contenido'] ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                        height: 1.4,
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

  Widget _buildLecturaWeb() {
    final m = _seleccionado;
    if (m == null) {
      return const WebCard(
        child: WebStateMessage(
          icon: Icons.drafts_outlined,
          message: 'Selecciona un mensaje',
          detail: 'Elige un mensaje de la lista para leerlo aquí.',
        ),
      );
    }
    return WebCard(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: _purple.withOpacity(0.12),
                child: const Icon(
                  Icons.notifications_rounded,
                  color: _purple,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'RR.HH',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: kWebText,
                      ),
                    ),
                    Text(
                      'Recursos Humanos',
                      style: TextStyle(fontSize: 12, color: Colors.black45),
                    ),
                  ],
                ),
              ),
              Text(
                _formatFecha(m['fecha'] ?? ''),
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            m['titulo'] ?? '',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D1040),
            ),
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 16),
          SelectableText(
            m['contenido'] ?? '',
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey.shade800,
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }

  // ────────────────────────── Layout móvil ──────────────────────────

  Widget _buildCard(dynamic m) {
    final leido = m['leido'] as bool;
    return GestureDetector(
      onTap: () => _abrirMensaje(m),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: leido
              ? null
              : Border.all(color: _purple.withOpacity(0.4), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: _purple.withOpacity(leido ? 0.05 : 0.12),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: leido
                      ? Colors.grey.shade100
                      : _purple.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  leido
                      ? Icons.mark_email_read_outlined
                      : Icons.mark_email_unread_rounded,
                  color: leido ? Colors.grey.shade400 : _purple,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            m['titulo'],
                            style: TextStyle(
                              fontWeight: leido
                                  ? FontWeight.w500
                                  : FontWeight.bold,
                              fontSize: 14,
                              color: const Color(0xFF2D1040),
                            ),
                          ),
                        ),
                        if (!leido)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: _purple,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      m['contenido'],
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: const Color.fromARGB(213, 158, 158, 158),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.person_outline,
                          size: 12,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'RR.HH',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade400,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          _formatFecha(m['fecha']),
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade400,
                          ),
                        ),
                      ],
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
}

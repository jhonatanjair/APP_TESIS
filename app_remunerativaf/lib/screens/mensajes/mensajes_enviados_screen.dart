import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/web_components.dart';
import '../../widgets/web_shell.dart';
import 'enviar_mensaje_screen.dart';

class MensajesEnviadosScreen extends StatefulWidget {
  final String nombres;
  const MensajesEnviadosScreen({super.key, required this.nombres});

  @override
  State<MensajesEnviadosScreen> createState() => _MensajesEnviadosScreenState();
}

class _MensajesEnviadosScreenState extends State<MensajesEnviadosScreen> {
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
    final data = await ApiService.getMensajesEnviados();
    setState(() {
      _mensajes = data;
      _loading = false;
    });
  }

  Future<void> _confirmarEliminar(int id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Eliminar mensaje',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          '¿Estás seguro de eliminar este mensaje? Los usuarios que aún no lo leyeron no podrán verlo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Eliminar',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ApiService.eliminarMensaje(id);
      _cargar();
    }
  }

  String _formatFecha(String fecha) {
    try {
      final dt = DateTime.parse(fecha);
      return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    } catch (_) {
      return fecha;
    }
  }

  String _labelDestino(String rol) {
    switch (rol) {
      case 'TRAB':
        return 'Trabajadores';
      case 'DIR':
        return 'Directorio';
      default:
        return 'Todos';
    }
  }

  IconData _iconDestino(String rol) {
    switch (rol) {
      case 'TRAB':
        return Icons.people_rounded;
      case 'DIR':
        return Icons.business_center_rounded;
      default:
        return Icons.groups_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) return _buildWebLayout();
    return Scaffold(
      backgroundColor: _bg,
      body: Column(
        children: [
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
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mensajes Enviados',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Historial de recordatorios enviados',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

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
                          Icons.outbox_rounded,
                          size: 64,
                          color: Colors.grey.shade300,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No has enviado mensajes',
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
                      itemBuilder: (context, i) {
                        final m = _mensajes[i];
                        final leidosCount = m['leidos_count'] as int? ?? 0;
                        final destino = m['rol_destino'] as String? ?? 'todos';

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: _purple.withOpacity(0.07),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _purple.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            _iconDestino(destino),
                                            color: _purple,
                                            size: 13,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            _labelDestino(destino),
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: _purple,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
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
                                    const SizedBox(width: 8),
                                    GestureDetector(
                                      onTap: () => _confirmarEliminar(m['id']),
                                      child: Icon(
                                        Icons.delete_outline_rounded,
                                        color: Colors.red.shade300,
                                        size: 20,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  m['titulo'],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Color(0xFF2D1040),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  m['contenido'],
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                const Divider(height: 1),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.remove_red_eye_outlined,
                                      size: 14,
                                      color: _green,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '$leidosCount ${leidosCount == 1 ? 'persona leyó' : 'personas leyeron'} este mensaje',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: _green,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  // ─────────────────────────── Layout web ───────────────────────────

  Widget _buildWebLayout() {
    return WebShell(
      nombres: widget.nombres,
      activeRoute: 'mensajes_enviados',
      title: 'Mensajes Enviados',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WebPageHeader(
            title: 'Mensajes Enviados',
            subtitle: 'Historial de recordatorios y avisos enviados.',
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
              ElevatedButton.icon(
                onPressed: () => Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        EnviarMensajeScreen(nombres: widget.nombres),
                  ),
                  (route) => route.isFirst,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _purple,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(
                  Icons.add_rounded,
                  color: Colors.white,
                  size: 18,
                ),
                label: const Text(
                  'Nuevo mensaje',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          WebCard(
            padding: EdgeInsets.zero,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Column(
                children: [
                  const WebTableHeader(
                    columns: [
                      ('Mensaje', 6),
                      ('Destinatarios', 2),
                      ('Fecha', 2),
                      ('Lecturas', 2),
                      ('', 1),
                    ],
                  ),
                  if (_loading)
                    const WebStateMessage.loading()
                  else if (_mensajes.isEmpty)
                    const WebStateMessage(
                      icon: Icons.outbox_rounded,
                      message: 'No has enviado mensajes',
                      detail: 'Los mensajes que envíes aparecerán aquí.',
                    )
                  else
                    for (var i = 0; i < _mensajes.length; i++)
                      _buildFilaWeb(_mensajes[i], i.isOdd),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilaWeb(dynamic m, bool odd) {
    final leidosCount = m['leidos_count'] as int? ?? 0;
    final destino = m['rol_destino'] as String? ?? 'todos';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: odd ? const Color(0xFFFBF9FD) : Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 6,
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    m['titulo'] ?? '',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Color(0xFF2D1040),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    m['contenido'] ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: _purple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_iconDestino(destino), color: _purple, size: 14),
                    const SizedBox(width: 5),
                    Text(
                      _labelDestino(destino),
                      style: const TextStyle(
                        fontSize: 12,
                        color: _purple,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              _formatFecha(m['fecha'] ?? ''),
              style: const TextStyle(fontSize: 13, color: Colors.black54),
            ),
          ),
          Expanded(
            flex: 2,
            child: Row(
              children: [
                const Icon(
                  Icons.remove_red_eye_outlined,
                  size: 15,
                  color: _green,
                ),
                const SizedBox(width: 5),
                Text(
                  '$leidosCount ${leidosCount == 1 ? 'lectura' : 'lecturas'}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: _green,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 1,
            child: Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                tooltip: 'Eliminar',
                onPressed: () => _confirmarEliminar(m['id']),
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: Colors.red.shade300,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

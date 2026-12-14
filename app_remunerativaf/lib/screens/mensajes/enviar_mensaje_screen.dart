import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/web_components.dart';
import '../../widgets/web_shell.dart';

class EnviarMensajeScreen extends StatefulWidget {
  final String nombres;
  const EnviarMensajeScreen({super.key, required this.nombres});

  @override
  State<EnviarMensajeScreen> createState() => _EnviarMensajeScreenState();
}

class _EnviarMensajeScreenState extends State<EnviarMensajeScreen> {
  final _tituloController = TextEditingController();
  final _contenidoController = TextEditingController();
  String _rolDestino = 'TRAB';
  bool _enviando = false;

  static const Color _purple = Color(0xFF6B2D8B);
  static const Color _purpleDark = Color(0xFF3A1060);
  static const Color _green = Color(0xFF7DC242);
  static const Color _bg = Color(0xFFF4F0F8);

  @override
  void dispose() {
    _tituloController.dispose();
    _contenidoController.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (_tituloController.text.trim().isEmpty ||
        _contenidoController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Completa todos los campos.'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _enviando = true);

    try {
      final result = await ApiService.enviarMensaje(
        titulo: _tituloController.text.trim(),
        contenido: _contenidoController.text.trim(),
        rolDestino: _rolDestino,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Mensaje enviado.'),
            backgroundColor: _green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
        _tituloController.clear();
        _contenidoController.clear();
        setState(() => _rolDestino = 'TRAB');
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error al enviar. Intenta de nuevo.'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) return _buildWebLayout();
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
                        'Nuevo Mensaje',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Enviar recordatorio o aviso',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.send_rounded, color: Colors.white70, size: 22),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Destinatario
                  _buildLabel('Destinatarios'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildChipDestino(
                        'TRAB',
                        'Trabajadores',
                        Icons.people_rounded,
                      ),
                      const SizedBox(width: 10),
                      _buildChipDestino(
                        'DIR',
                        'Directorio',
                        Icons.business_center_rounded,
                      ),
                      const SizedBox(width: 10),
                      _buildChipDestino('todos', 'Todos', Icons.groups_rounded),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Info destinatario seleccionado
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _purple.withOpacity(0.07),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _purple.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: _purple,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _rolDestino == 'TRAB'
                                ? 'El mensaje llegará a todos los Trabajadores.'
                                : _rolDestino == 'DIR'
                                ? 'El mensaje llegará a todos los miembros de Directorio.'
                                : 'El mensaje llegará a Trabajadores y Directorio.',
                            style: TextStyle(
                              fontSize: 12,
                              color: _purple.withOpacity(0.8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Título
                  _buildLabel('Asunto'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _tituloController,
                    maxLength: 100,
                    decoration: InputDecoration(
                      hintText: 'Ej: Recordatorio de actualización de datos',
                      hintStyle: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade400,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      counterText: '',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: _purple,
                          width: 1.5,
                        ),
                      ),
                      prefixIcon: const Icon(
                        Icons.title_rounded,
                        color: _purple,
                        size: 20,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Contenido
                  _buildLabel('Mensaje'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _contenidoController,
                    maxLines: 7,
                    decoration: InputDecoration(
                      hintText:
                          'Escribe aquí el contenido del mensaje o recordatorio...',
                      hintStyle: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade400,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: _purple,
                          width: 1.5,
                        ),
                      ),
                      contentPadding: const EdgeInsets.all(14),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Botón enviar
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: _enviando ? null : _enviar,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _green,
                        disabledBackgroundColor: _green.withOpacity(0.5),
                        elevation: 2,
                        shadowColor: _green.withOpacity(0.4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: _enviando
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(
                              Icons.send_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                      label: Text(
                        _enviando ? 'Enviando...' : 'Enviar Mensaje',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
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

  // ─────────────────────────── Layout web ───────────────────────────

  Widget _buildWebLayout() {
    return WebShell(
      nombres: widget.nombres,
      activeRoute: 'enviar_mensaje',
      title: 'Enviar Mensaje',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const WebPageHeader(
            title: 'Enviar Mensaje',
            subtitle: 'Envía un recordatorio o aviso a trabajadores, '
                'directorio o a todos.',
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 3, child: _buildFormularioWeb()),
              const SizedBox(width: 20),
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    _buildDestinatariosWeb(),
                    const SizedBox(height: 20),
                    _buildVistaPreviaWeb(),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFormularioWeb() {
    return WebCard(
      title: 'Nuevo mensaje',
      icon: Icons.edit_note_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLabel('Asunto'),
          const SizedBox(height: 8),
          TextField(
            controller: _tituloController,
            maxLength: 100,
            style: const TextStyle(fontSize: 14),
            decoration: webInputDecoration(
              hint: 'Ej: Recordatorio de actualización de datos',
              icon: Icons.title_rounded,
            ),
          ),
          const SizedBox(height: 8),
          _buildLabel('Mensaje'),
          const SizedBox(height: 8),
          TextField(
            controller: _contenidoController,
            minLines: 10,
            maxLines: 16,
            style: const TextStyle(fontSize: 14, height: 1.5),
            decoration: webInputDecoration(
              hint: 'Escribe aquí el contenido del mensaje o recordatorio...',
            ).copyWith(contentPadding: const EdgeInsets.all(16)),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: _enviando
                    ? null
                    : () {
                        _tituloController.clear();
                        _contenidoController.clear();
                      },
                child: const Text(
                  'Limpiar',
                  style: TextStyle(color: Colors.black54),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: _enviando ? null : _enviar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _green,
                    disabledBackgroundColor: _green.withOpacity(0.5),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: _enviando
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(
                          Icons.send_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                  label: Text(
                    _enviando ? 'Enviando...' : 'Enviar mensaje',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDestinatariosWeb() {
    const opciones = [
      ('TRAB', 'Trabajadores', Icons.people_rounded,
          'Todos los trabajadores'),
      ('DIR', 'Directorio', Icons.business_center_rounded,
          'Todos los miembros de Directorio'),
      ('todos', 'Todos', Icons.groups_rounded,
          'Trabajadores y Directorio'),
    ];
    return WebCard(
      title: 'Destinatarios',
      icon: Icons.group_add_rounded,
      child: Column(
        children: [
          for (final (valor, label, icono, detalle) in opciones)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: _rolDestino == valor
                    ? _purple.withOpacity(0.08)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => setState(() => _rolDestino = valor),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _rolDestino == valor
                            ? _purple
                            : Colors.grey.shade200,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(icono, color: _purple, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                label,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: kWebText,
                                ),
                              ),
                              Text(
                                detalle,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.black45,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          _rolDestino == valor
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_off_rounded,
                          color: _rolDestino == valor
                              ? _purple
                              : Colors.grey.shade400,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildVistaPreviaWeb() {
    return WebCard(
      title: 'Vista previa',
      icon: Icons.visibility_outlined,
      child: AnimatedBuilder(
        animation: Listenable.merge([_tituloController, _contenidoController]),
        builder: (context, _) {
          final titulo = _tituloController.text.trim();
          final contenido = _contenidoController.text.trim();
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _bg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _purple.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.campaign_rounded,
                    color: _purple,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titulo.isEmpty ? 'Asunto del mensaje' : titulo,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: titulo.isEmpty ? Colors.black38 : kWebText,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        contenido.isEmpty
                            ? 'El contenido aparecerá aquí.'
                            : contenido,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: contenido.isEmpty
                              ? Colors.black38
                              : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ────────────────────────── Layout móvil ──────────────────────────

  Widget _buildLabel(String texto) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 16,
          decoration: BoxDecoration(
            color: _purple,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          texto,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: Color(0xFF2D1040),
          ),
        ),
      ],
    );
  }

  Widget _buildChipDestino(String valor, String label, IconData icono) {
    final selected = _rolDestino == valor;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _rolDestino = valor),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            gradient: selected
                ? const LinearGradient(
                    colors: [_purpleDark, _purple],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            color: selected ? null : Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: selected
                    ? _purple.withOpacity(0.3)
                    : Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            children: [
              Icon(icono, size: 20, color: selected ? Colors.white : _purple),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: selected ? Colors.white : _purple,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

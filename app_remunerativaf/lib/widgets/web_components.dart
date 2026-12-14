import 'package:flutter/material.dart';

/// Componentes visuales compartidos por los layouts web (dentro de
/// [WebShell]) para que todas las pantallas tengan el mismo aspecto:
/// encabezado de página con migas de pan, tarjetas blancas y estados vacíos.

const Color kWebPurple = Color(0xFF6B2D8B);
const Color kWebPurpleDark = Color(0xFF3A1060);
const Color kWebText = Color(0xFF1A1A2E);
const Color kWebBg = Color(0xFFF4F0F8);

/// Título de la página + migas de pan ("Inicio › Sección") + acciones a la
/// derecha (botones, filtros rápidos, etc.).
class WebPageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget> actions;

  /// Niveles intermedios de las migas de pan, entre "Inicio" y [title].
  /// Si traen un callback se muestran como enlace (p. ej. volver al listado).
  final List<(String, VoidCallback?)> parents;

  const WebPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.parents = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: kWebText,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    Icons.home_rounded,
                    size: 13,
                    color: Colors.grey.shade500,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Inicio',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),
                  for (final (label, onTap) in parents) ...[
                    _separador(),
                    InkWell(
                      onTap: onTap,
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 12,
                          color: onTap != null
                              ? kWebPurple
                              : Colors.grey.shade500,
                          fontWeight: onTap != null
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  ],
                  _separador(),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black54,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 8),
                Text(
                  subtitle!,
                  style: const TextStyle(fontSize: 13, color: Colors.black54),
                ),
              ],
            ],
          ),
        ),
        for (final a in actions) ...[const SizedBox(width: 10), a],
      ],
    );
  }

  Widget _separador() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: Text('›', style: TextStyle(fontSize: 12, color: Colors.grey.shade400)),
  );
}

/// Tarjeta blanca con sombra suave, usada como contenedor de secciones.
class WebCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final String? title;
  final IconData? icon;
  final Widget? trailing;

  const WebCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.title,
    this.icon,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: kWebPurple.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null) ...[
              Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18, color: kWebPurple),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      title!,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: kWebText,
                      ),
                    ),
                  ),
                  if (trailing != null) trailing!,
                ],
              ),
              const SizedBox(height: 16),
            ],
            child,
          ],
        ),
      ),
    );
  }
}

/// Indicador de carga / estado vacío con altura fija, pensado para ir
/// dentro del scroll del [WebShell] (no usa Expanded).
class WebStateMessage extends StatelessWidget {
  final IconData icon;
  final String message;
  final String? detail;
  final bool loading;

  const WebStateMessage({
    super.key,
    this.icon = Icons.inbox_rounded,
    this.message = '',
    this.detail,
    this.loading = false,
  });

  const WebStateMessage.loading({super.key})
    : icon = Icons.hourglass_empty_rounded,
      message = '',
      detail = null,
      loading = true;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 70),
      child: Center(
        child: loading
            ? const CircularProgressIndicator(color: kWebPurple)
            : Column(
                children: [
                  Icon(icon, size: 56, color: Colors.grey.shade300),
                  const SizedBox(height: 12),
                  Text(
                    message,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: kWebText,
                    ),
                  ),
                  if (detail != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      detail!,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}

/// Estilo de campo de texto/dropdown usado en las barras de filtros web.
InputDecoration webInputDecoration({
  required String hint,
  IconData? icon,
}) {
  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400),
    prefixIcon: icon != null ? Icon(icon, size: 18, color: kWebPurple) : null,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(vertical: 13, horizontal: 12),
    filled: true,
    fillColor: kWebBg,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: kWebPurple, width: 1.5),
    ),
  );
}

/// Encabezado de columna para tablas web.
class WebTableHeader extends StatelessWidget {
  final List<(String, int)> columns;
  const WebTableHeader({super.key, required this.columns});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: kWebPurple.withOpacity(0.06),
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          for (final (label, flex) in columns)
            Expanded(
              flex: flex,
              child: Text(
                label.toUpperCase(),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                  letterSpacing: 0.6,
                  color: kWebPurple,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

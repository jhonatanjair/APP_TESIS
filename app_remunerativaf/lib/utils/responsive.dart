import 'package:flutter/material.dart';

/// Breakpoints y helpers compartidos para adaptar las pantallas (pensadas
/// originalmente para móvil) a tablet/desktop cuando corren en web.
class Responsive {
  static const double mobileMax = 600;
  static const double tabletMax = 1024;

  /// Ancho máximo que puede ocupar el contenido de una pantalla en
  /// pantallas grandes, para que no se estire de borde a borde.
  static const double contentMaxWidth = 1100;

  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < mobileMax;

  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= mobileMax && width < tabletMax;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= tabletMax;

  /// Número de columnas sugerido para grids de tarjetas/módulos.
  static int gridColumns(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= tabletMax) return 4;
    if (width >= mobileMax) return 3;
    return 2;
  }
}

/// Centra y limita el ancho del contenido en pantallas anchas, sin afectar
/// el layout en móvil (donde el ancho disponible ya es menor al máximo).
class ResponsiveContent extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const ResponsiveContent({
    super.key,
    required this.child,
    this.maxWidth = Responsive.contentMaxWidth,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

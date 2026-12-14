import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/web_components.dart';
import '../../widgets/web_shell.dart';

class ValuacionScreen extends StatefulWidget {
  final Map<String, dynamic> usuario;
  final String nombres;
  const ValuacionScreen({
    super.key,
    required this.usuario,
    required this.nombres,
  });

  @override
  State<ValuacionScreen> createState() => _ValuacionScreenState();
}

class _ValuacionScreenState extends State<ValuacionScreen> {
  Map<String, dynamic>? _valuacion;
  bool _loading = true;

  static const List<Map<String, dynamic>> _subfactores = [
    {
      'key': 'formacion_profesional',
      'label': 'Formación Profesional',
      'factor': 'COMPETENCIAS',
    },
    {
      'key': 'investigacion',
      'label': 'Investigación',
      'factor': 'COMPETENCIAS',
    },
    {'key': 'experiencia', 'label': 'Experiencia', 'factor': 'COMPETENCIAS'},
    {
      'key': 'excelencia_servicio',
      'label': 'Excelencia de servicio y atención al cliente',
      'factor': 'COMPETENCIAS',
    },
    {
      'key': 'capacidad_resolutiva',
      'label': 'Capacidad resolutiva',
      'factor': 'COMPETENCIAS',
    },
    {
      'key': 'emprendimiento',
      'label': 'Emprendimiento',
      'factor': 'COMPETENCIAS',
    },
    {'key': 'innovacion', 'label': 'Innovación', 'factor': 'COMPETENCIAS'},
    {
      'key': 'competencia_digital',
      'label': 'Competencia Digital',
      'factor': 'COMPETENCIAS',
    },
    {'key': 'mental', 'label': 'Mental', 'factor': 'ESFUERZO'},
    {'key': 'emocional', 'label': 'Emocional', 'factor': 'ESFUERZO'},
    {'key': 'fisico', 'label': 'Físico', 'factor': 'ESFUERZO'},
    {
      'key': 'cumplimiento_metas',
      'label': 'Cumplimiento de metas',
      'factor': 'RESPONSABILIDAD',
    },
    {
      'key': 'responsabilidades_financieras',
      'label': 'Responsabilidades financieras',
      'factor': 'RESPONSABILIDAD',
    },
    {
      'key': 'prestacion_servicios',
      'label': 'Prestación de servicios',
      'factor': 'RESPONSABILIDAD',
    },
    {
      'key': 'confidencialidad',
      'label': 'Confidencialidad',
      'factor': 'RESPONSABILIDAD',
    },
    {
      'key': 'manejo_materiales',
      'label': 'Manejo de materiales, financieros y tecnológicos',
      'factor': 'RESPONSABILIDAD',
    },
    {
      'key': 'manejo_personas',
      'label': 'Manejo de personas',
      'factor': 'RESPONSABILIDAD',
    },
    {
      'key': 'riesgo_ambiental',
      'label': 'Físico - Riesgos ambientales',
      'factor': 'CONDICIONES DE TRABAJO',
    },
    {
      'key': 'riesgo_psicologico',
      'label': 'Riesgo psicológicos',
      'factor': 'CONDICIONES DE TRABAJO',
    },
  ];

  @override
  void initState() {
    super.initState();
    _cargarValuacion();
  }

  Future<void> _cargarValuacion() async {
    final data = await ApiService.getValuacion(widget.usuario['id']);
    setState(() {
      _valuacion = data;
      _loading = false;
    });
  }

  int get _total {
    if (_valuacion == null) return 0;
    return _subfactores.fold(
      0,
      (sum, sf) => sum + ((_valuacion![sf['key']] ?? 0) as int),
    );
  }

  Color _colorFactor(String factor) {
    switch (factor) {
      case 'COMPETENCIAS':
        return const Color(0xFF6B2D8B);
      case 'ESFUERZO':
        return const Color(0xFF2196F3);
      case 'RESPONSABILIDAD':
        return const Color(0xFF7DC242);
      case 'CONDICIONES DE TRABAJO':
        return const Color(0xFFFF9800);
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) return _buildWebLayout();
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Column(
        children: [
          Container(
            color: const Color(0xFF6B2D8B),
            padding: const EdgeInsets.only(
              top: 50,
              left: 20,
              right: 20,
              bottom: 16,
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                Text(
                  'Hola ${widget.nombres.split(' ').first}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          _loading
              ? const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                )
              : _valuacion == null
              ? const Expanded(
                  child: Center(child: Text('Sin valuación para este puesto')),
                )
              : Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Valuación de Factores',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Tabla
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              // Encabezado
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                child: Row(
                                  children: const [
                                    Expanded(
                                      flex: 4,
                                      child: Text(
                                        'Sub-Factor',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        'Puntaje',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Divider(height: 1),

                              // Filas agrupadas por factor
                              Builder(
                                builder: (_) {
                                  String? factorAnterior;
                                  List<Widget> filas = [];
                                  for (final sf in _subfactores) {
                                    if (sf['factor'] != factorAnterior) {
                                      factorAnterior = sf['factor'];
                                      filas.add(
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                            12,
                                            8,
                                            12,
                                            4,
                                          ),
                                          child: Text(
                                            sf['factor'],
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12,
                                              color: _colorFactor(sf['factor']),
                                            ),
                                          ),
                                        ),
                                      );
                                    }
                                    final valor = _valuacion![sf['key']] ?? 0;
                                    filas.add(
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              flex: 4,
                                              child: Text(
                                                sf['label'],
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              flex: 2,
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 12,
                                                      vertical: 4,
                                                    ),
                                                decoration: BoxDecoration(
                                                  border: Border.all(
                                                    color: Colors.grey.shade300,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  '$valor',
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                    filas.add(
                                      const Divider(
                                        height: 1,
                                        indent: 12,
                                        endIndent: 12,
                                      ),
                                    );
                                  }
                                  return Column(children: filas);
                                },
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Puntuación total
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF6B2D8B),
                              width: 2,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Puntuación Total',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Color(0xFF6B2D8B),
                                ),
                              ),
                              Text(
                                '$_total/ 1000',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Color(0xFF6B2D8B),
                                ),
                              ),
                            ],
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

  /// Puntaje máximo de cada sub-factor (tabla de Calibración de Factores).
  static const Map<String, int> _maximos = {
    'formacion_profesional': 100,
    'investigacion': 50,
    'experiencia': 100,
    'excelencia_servicio': 50,
    'capacidad_resolutiva': 50,
    'emprendimiento': 50,
    'innovacion': 50,
    'competencia_digital': 50,
    'mental': 50,
    'emocional': 50,
    'fisico': 50,
    'cumplimiento_metas': 50,
    'responsabilidades_financieras': 60,
    'prestacion_servicios': 50,
    'confidencialidad': 50,
    'manejo_materiales': 40,
    'manejo_personas': 50,
    'riesgo_ambiental': 20,
    'riesgo_psicologico': 30,
  };

  int _valor(String key) => (_valuacion?[key] ?? 0) as int;

  Widget _buildWebLayout() {
    final nombre = widget.usuario['nombres'] ?? '';
    return WebShell(
      nombres: widget.nombres,
      activeRoute: 'usuarios',
      title: 'Valuación del Puesto',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WebPageHeader(
            title: 'Valuación del Puesto',
            subtitle: 'Puntaje por factor y sub-factor de $nombre.',
            parents: [
              (
                'Gestión de Usuarios',
                () => Navigator.of(context)
                  ..pop()
                  ..maybePop(),
              ),
              ('Detalle', () => Navigator.maybePop(context)),
            ],
          ),
          const SizedBox(height: 20),
          if (_loading)
            const WebStateMessage.loading()
          else if (_valuacion == null)
            const WebCard(
              child: WebStateMessage(
                icon: Icons.assessment_outlined,
                message: 'Sin valuación para este puesto',
              ),
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 2, child: _buildTablaWeb()),
                const SizedBox(width: 20),
                Expanded(child: _buildResumenWeb()),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildTablaWeb() {
    final filas = <Widget>[];
    String? factorAnterior;
    for (final sf in _subfactores) {
      final factor = sf['factor'] as String;
      final color = _colorFactor(factor);
      if (factor != factorAnterior) {
        factorAnterior = factor;
        filas.add(
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            color: color.withOpacity(0.08),
            child: Text(
              factor,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                letterSpacing: 0.4,
                color: color,
              ),
            ),
          ),
        );
      }
      final valor = _valor(sf['key']);
      final max = _maximos[sf['key']] ?? 100;
      filas.add(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 5,
                child: Text(
                  sf['label'],
                  style: const TextStyle(fontSize: 13, color: Color(0xFF333333)),
                ),
              ),
              Expanded(
                flex: 4,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: max == 0 ? 0 : (valor / max).clamp(0.0, 1.0),
                    minHeight: 8,
                    backgroundColor: color.withOpacity(0.1),
                    color: color,
                  ),
                ),
              ),
              SizedBox(
                width: 90,
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '$valor',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                      TextSpan(
                        text: ' / $max',
                        style: const TextStyle(color: Colors.black38),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return WebCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Column(
          children: [
            const WebTableHeader(
              columns: [('Sub-factor', 5), ('Avance', 4), ('Puntaje', 1)],
            ),
            ...filas,
          ],
        ),
      ),
    );
  }

  Widget _buildResumenWeb() {
    final factores = <String, (int, int)>{};
    for (final sf in _subfactores) {
      final f = sf['factor'] as String;
      final (v, m) = factores[f] ?? (0, 0);
      factores[f] = (v + _valor(sf['key']), m + (_maximos[sf['key']] ?? 0));
    }
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [kWebPurpleDark, kWebPurple],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              const Text(
                'Puntuación total',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: 130,
                height: 130,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: (_total / 1000).clamp(0.0, 1.0),
                      strokeWidth: 10,
                      backgroundColor: Colors.white.withOpacity(0.15),
                      color: const Color(0xFF7DC242),
                    ),
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$_total',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            'de 1000',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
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
        ),
        const SizedBox(height: 16),
        WebCard(
          title: 'Por factor',
          icon: Icons.donut_small_rounded,
          child: Column(
            children: [
              for (final e in factores.entries) ...[
                Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: _colorFactor(e.key),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        e.key,
                        style: const TextStyle(fontSize: 12.5),
                      ),
                    ),
                    Text(
                      '${e.value.$1} / ${e.value.$2}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: _colorFactor(e.key),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

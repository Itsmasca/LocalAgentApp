import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/utils/formato.dart';
import '../../domain/entities/constancia_reporte.dart';

/// Detalle de una constancia (spec 006, US2-4). Recibe la constancia como
/// argumento de la ruta desde "Reportes emitidos".
class DetalleReporteScreen extends StatelessWidget {
  final ConstanciaReporte reporte;

  /// Base de la página de verificación, p. ej. `http://10.0.2.2:3000/verificar`.
  final String urlVerificacion;

  const DetalleReporteScreen(
      {super.key, required this.reporte, required this.urlVerificacion});

  @override
  Widget build(BuildContext context) {
    final r = reporte;
    final estilos = Theme.of(context).textTheme;
    final esquema = Theme.of(context).colorScheme;
    final g = r.garantiaDias;

    Widget fila(IconData icono, String etiqueta, String valor) => ListTile(
          leading: Icon(icono),
          title: Text(etiqueta, style: estilos.labelMedium),
          subtitle: Text(valor, style: estilos.bodyLarge),
        );

    return Scaffold(
      appBar: AppBar(title: Text(r.folio)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          // Código de verificación, grande y fácil de dictar.
          Card(
            margin: const EdgeInsets.all(16),
            color: esquema.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text('Código de verificación', style: estilos.labelLarge),
                  const SizedBox(height: 8),
                  SelectableText(r.codigo,
                      style: estilos.headlineMedium?.copyWith(
                          letterSpacing: 4, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    icon: const Icon(Icons.copy),
                    label: const Text('Copiar enlace de verificación'),
                    onPressed: () async {
                      await Clipboard.setData(
                          ClipboardData(text: '$urlVerificacion/${r.codigo}'));
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Enlace copiado')));
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          fila(
            r.registrada ? Icons.cloud_done_outlined : Icons.schedule,
            'Estado',
            r.registrada
                ? 'Registrada en el servidor'
                : 'Pendiente: se registrará cuando haya conexión',
          ),
          fila(Icons.place_outlined, 'Lugar', r.lugar),
          fila(Icons.access_time, 'Emitido', formatearFecha(r.emitidoEn)),
          fila(Icons.photo_library_outlined, 'Contenido',
              '${r.entradas} ${r.entradas == 1 ? 'entrada' : 'entradas'} · '
              '${r.fotos} ${r.fotos == 1 ? 'foto' : 'fotos'}'),
          fila(Icons.event_outlined, 'Próxima visita sugerida',
              r.proximaVisita == null ? 'Sin fecha' : formatearSoloFecha(r.proximaVisita!)),
          fila(Icons.verified_user_outlined, 'Garantía',
              g == null ? 'No indicada' : g == 0 ? 'Sin garantía' : '$g ${g == 1 ? 'día' : 'días'}'),
          fila(Icons.my_location, 'Coordenadas',
              r.tieneCoordenadas
                  ? formatearCoordenadas(r.latitud!, r.longitud!)
                  : 'No se incluyeron'),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../core/utils/formato.dart';
import '../../domain/entities/constancia_reporte.dart';
import '../../domain/usecases/consultar_reportes.dart';
import '../widgets/app_drawer.dart';
import '../widgets/estado_vista.dart';

/// "Reportes emitidos" (spec 006, US2): consulta el servidor por medio del
/// servicio web y muestra las constancias; sin conexión, las del teléfono.
class ReportesEmitidosScreen extends StatefulWidget {
  final ConsultarReportes consultar;

  const ReportesEmitidosScreen({super.key, required this.consultar});

  @override
  State<ReportesEmitidosScreen> createState() => _ReportesEmitidosScreenState();
}

class _ReportesEmitidosScreenState extends State<ReportesEmitidosScreen> {
  late Future<ConsultaReportes> _futuro;

  @override
  void initState() {
    super.initState();
    _futuro = widget.consultar();
  }

  void _recargar() {
    setState(() {
      _futuro = widget.consultar();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportes emitidos'),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            onPressed: _recargar,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      drawer: const AppDrawer(rutaActual: AppRoutes.reportes),
      body: FutureBuilder<ConsultaReportes>(
        future: _futuro,
        builder: (context, s) {
          if (s.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (s.hasError) {
            return VistaError(error: s.error, onReintentar: _recargar);
          }
          final c = s.data!;
          return RefreshIndicator(
            onRefresh: () async {
              _recargar();
              await _futuro;
            },
            child: ListView(
              // Para que se pueda jalar y recargar aunque la lista esté vacía.
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                if (!c.desdeServidor) _AvisoSinConexion(onReintentar: _recargar),
                if (c.desdeServidor && c.pendientes > 0)
                  _AvisoPendientes(pendientes: c.pendientes),
                if (c.reportes.isEmpty)
                  const SizedBox(
                    height: 420,
                    child: VistaVacia(
                      icono: Icons.receipt_long_outlined,
                      mensaje: 'Aún no hay reportes emitidos.\n'
                          'Cuando envíes un reporte formal desde un lugar, '
                          'su constancia aparecerá aquí.',
                    ),
                  )
                else
                  for (final r in c.reportes) _TarjetaReporte(reporte: r),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TarjetaReporte extends StatelessWidget {
  final ConstanciaReporte reporte;

  const _TarjetaReporte({required this.reporte});

  @override
  Widget build(BuildContext context) {
    final r = reporte;
    final esquema = Theme.of(context).colorScheme;
    final extras = [
      if (r.proximaVisita != null)
        'Próx. visita ${formatearSoloFecha(r.proximaVisita!)}',
      if (r.garantiaDias != null) 'Garantía ${r.garantiaDias} d',
    ];
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Tooltip(
          message: r.registrada ? 'Registrada en el servidor' : 'Pendiente de registrar',
          child: Icon(
            r.registrada ? Icons.cloud_done_outlined : Icons.schedule,
            color: r.registrada ? esquema.primary : esquema.tertiary,
          ),
        ),
        title: Text('${r.folio} · ${r.lugar}',
            maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text([
          '${formatearFecha(r.emitidoEn)} · '
              '${r.entradas} ${r.entradas == 1 ? 'entrada' : 'entradas'} · '
              '${r.fotos} ${r.fotos == 1 ? 'foto' : 'fotos'}',
          if (extras.isNotEmpty) extras.join(' · '),
        ].join('\n')),
        isThreeLine: extras.isNotEmpty,
        trailing: const Icon(Icons.chevron_right),
        // Pasa la constancia a la pantalla de detalle.
        onTap: () => Navigator.pushNamed(context, AppRoutes.detalleReporte,
            arguments: r),
      ),
    );
  }
}

class _AvisoSinConexion extends StatelessWidget {
  final VoidCallback onReintentar;

  const _AvisoSinConexion({required this.onReintentar});

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: ListTile(
          leading: const Icon(Icons.cloud_off_outlined),
          title: const Text('Sin conexión con el servidor'),
          subtitle: const Text('Se muestran los reportes guardados en este teléfono.'),
          trailing: TextButton(onPressed: onReintentar, child: const Text('Reintentar')),
        ),
      );
}

class _AvisoPendientes extends StatelessWidget {
  final int pendientes;

  const _AvisoPendientes({required this.pendientes});

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
        child: ListTile(
          leading: const Icon(Icons.schedule),
          title: Text(pendientes == 1
              ? '1 constancia no se pudo registrar'
              : '$pendientes constancias no se pudieron registrar'),
          subtitle: const Text('Se volverá a intentar la próxima vez.'),
        ),
      );
}

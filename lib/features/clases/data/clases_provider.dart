import 'package:dio/dio.dart';
import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ------------------------------------------------------------------ Modelos

class Espacio {
  final String id;
  final String nombre;
  const Espacio({required this.id, required this.nombre});

  factory Espacio.fromJson(Map<String, dynamic> json) =>
      Espacio(id: json['id'].toString(), nombre: json['nombre'] as String);
}

/// Reserva o clase existente que choca con el horario pedido.
class ConflictoEspacio {
  /// Texto listo para mostrar, ej. "Reserva de competencia".
  final String descripcion;
  final TimeOfDay inicio;
  final TimeOfDay fin;
  const ConflictoEspacio(
      {required this.descripcion, required this.inicio, required this.fin});

  factory ConflictoEspacio.fromJson(Map<String, dynamic> json) =>
      ConflictoEspacio(
        descripcion: json['descripcion'] as String,
        inicio: _parseHora(json['inicio'] as String),
        fin: _parseHora(json['fin'] as String),
      );
}

class ResultadoDisponibilidad {
  final ConflictoEspacio? conflicto;

  /// Otros espacios libres en la misma fecha y franja.
  final List<Espacio> alternativas;
  const ResultadoDisponibilidad({this.conflicto, this.alternativas = const []});

  factory ResultadoDisponibilidad.fromJson(Map<String, dynamic> json) =>
      ResultadoDisponibilidad(
        conflicto: json['conflicto'] == null
            ? null
            : ConflictoEspacio.fromJson(
                json['conflicto'] as Map<String, dynamic>),
        alternativas: ((json['alternativas'] as List?) ?? const [])
            .map((e) => Espacio.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

/// Clave de consulta: con == y hashCode para que el provider no repita
/// la petición si los datos son los mismos.
class ConsultaDisponibilidad {
  final String espacioId;
  final DateTime fecha;
  final TimeOfDay inicio;
  final TimeOfDay fin;
  ConsultaDisponibilidad({
    required this.espacioId,
    required DateTime fecha,
    required this.inicio,
    required this.fin,
  }) : fecha = DateTime(fecha.year, fecha.month, fecha.day);

  @override
  bool operator ==(Object other) =>
      other is ConsultaDisponibilidad &&
      other.espacioId == espacioId &&
      other.fecha == fecha &&
      other.inicio == inicio &&
      other.fin == fin;

  @override
  int get hashCode => Object.hash(espacioId, fecha, inicio, fin);
}

class EspacioNoDisponibleException implements Exception {
  const EspacioNoDisponibleException();
}

// -------------------------------------------------------------- Repositorio

abstract class ClasesRepository {
  /// Espacios (canchas, piscinas, etc.) registrados en la sucursal.
  Future<List<Espacio>> obtenerEspacios();

  Future<ResultadoDisponibilidad> consultarDisponibilidad(
      ConsultaDisponibilidad consulta);

  /// Lanza [EspacioNoDisponibleException] si la franja ya no está libre.
  Future<void> programarClase({
    required String grupo,
    required String profesor,
    required ConsultaDisponibilidad franja,
  });
}

/// IMPLEMENTACIÓN DE EJEMPLO con Dio. Las rutas y los campos JSON son
/// supuestos: ajústalos a tu API.
///
/// GET  /espacios                 -> [{"id": 1, "nombre": "Cancha 1"}, ...]
/// GET  /espacios/disponibilidad  -> {"conflicto": {"descripcion": "...",
///        "inicio": "17:30", "fin": "18:30"} | null,
///        "alternativas": [{"id": 2, "nombre": "Cancha 1"}]}
/// POST /clases                   -> 409 si el espacio ya está ocupado
class ClasesRepositoryDio implements ClasesRepository {
  final Dio _dio;
  ClasesRepositoryDio(this._dio);

  @override
  Future<List<Espacio>> obtenerEspacios() async {
    final res = await _dio.get('/espacios');
    return (res.data as List)
        .map((e) => Espacio.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<ResultadoDisponibilidad> consultarDisponibilidad(
      ConsultaDisponibilidad c) async {
    final res = await _dio.get('/espacios/disponibilidad', queryParameters: {
      'espacioId': c.espacioId,
      'fecha': _fechaIso(c.fecha),
      'inicio': _hhmm(c.inicio),
      'fin': _hhmm(c.fin),
    });
    return ResultadoDisponibilidad.fromJson(res.data as Map<String, dynamic>);
  }

  @override
  Future<void> programarClase({
    required String grupo,
    required String profesor,
    required ConsultaDisponibilidad franja,
  }) async {
    try {
      await _dio.post('/clases', data: {
        'grupo': grupo,
        'profesor': profesor,
        'espacioId': franja.espacioId,
        'fecha': _fechaIso(franja.fecha),
        'inicio': _hhmm(franja.inicio),
        'fin': _hhmm(franja.fin),
      });
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        throw const EspacioNoDisponibleException();
      }
      rethrow;
    }
  }
}

// ---------------------------------------------------------------- Providers

/// Conéctalo a tu Dio existente, por ejemplo:
/// clasesRepositoryProvider.overrideWith((ref) => ClasesRepositoryDio(ref.read(dioProvider)))
/// o escribe aquí directamente el Provider con tu instancia.
final clasesRepositoryProvider = Provider<ClasesRepository>((ref) {
  throw UnimplementedError('Configura clasesRepositoryProvider con tu Dio');
});

final espaciosProvider = FutureProvider.autoDispose<List<Espacio>>(
  (ref) => ref.watch(clasesRepositoryProvider).obtenerEspacios(),
);

final disponibilidadProvider = FutureProvider.autoDispose
    .family<ResultadoDisponibilidad, ConsultaDisponibilidad>(
  (ref, consulta) =>
      ref.watch(clasesRepositoryProvider).consultarDisponibilidad(consulta),
);

// ------------------------------------------------------------------ Helpers

String _hhmm(TimeOfDay t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

String _fechaIso(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

TimeOfDay _parseHora(String s) {
  final p = s.split(':');
  return TimeOfDay(hour: int.parse(p[0]), minute: int.parse(p[1]));
}
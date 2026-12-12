import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:nucleo/nucleo.dart';

/// Descarga páginas y ficheros por HTTP con límites de tiempo y tamaño, y
/// traduce cada fallo a un [ErrorDescarga] con su causa.
class ClienteWebHttp implements ClienteWeb {
  /// Crea el cliente.
  ///
  /// Args:
  ///   cliente: cliente HTTP (inyectable en pruebas).
  ///   espera: tiempo máximo de la descarga.
  ///   maximoBytes: tamaño máximo aceptado para una página.
  ///   maximoFichero: tamaño máximo aceptado para un PDF o una imagen.
  ClienteWebHttp({
    http.Client? cliente,
    this.espera = const Duration(seconds: 15),
    this.maximoBytes = 3 * 1024 * 1024,
    this.maximoFichero = 20 * 1024 * 1024,
  }) : _cliente = cliente ?? http.Client();

  final http.Client _cliente;

  /// Tiempo máximo de la descarga.
  final Duration espera;

  /// Tamaño máximo aceptado para una página, en bytes.
  final int maximoBytes;

  /// Tamaño máximo aceptado para un fichero, en bytes.
  final int maximoFichero;

  /// Identificación genérica, sin datos del usuario.
  static const agente = 'QueHagoDeComer/1.0 (lector de recetas)';

  @override
  Future<String> descargar(Uri url) async {
    final respuesta = await _pedir(url, 'text/html,application/xhtml+xml');
    final tipo = respuesta.headers['content-type'] ?? '';
    if (_esFichero(tipo)) {
      throw ErrorDescarga(MotivoDescarga.noEsPagina, tipo: tipo);
    }
    if (respuesta.bodyBytes.length > maximoBytes) {
      throw const ErrorDescarga(MotivoDescarga.demasiadoGrande);
    }
    return utf8.decode(respuesta.bodyBytes, allowMalformed: true);
  }

  @override
  Future<Uint8List> descargarFichero(Uri url) async {
    final respuesta = await _pedir(url, 'application/pdf,image/*');
    if (respuesta.bodyBytes.length > maximoFichero) {
      throw const ErrorDescarga(MotivoDescarga.demasiadoGrande);
    }
    return respuesta.bodyBytes;
  }

  static bool _esFichero(String tipo) {
    final t = tipo.toLowerCase();
    return t.startsWith('application/pdf') || t.startsWith('image/');
  }

  Future<http.Response> _pedir(Uri url, String acepta) async {
    if (!const {'http', 'https'}.contains(url.scheme)) {
      throw const FormatException('Solo se admiten enlaces http o https.');
    }
    final http.Response respuesta;
    try {
      respuesta = await _cliente
          .get(url, headers: {'User-Agent': agente, 'Accept': acepta})
          .timeout(espera);
    } on TimeoutException {
      throw const ErrorDescarga(MotivoDescarga.tiempo);
    } on SocketException catch (e) {
      throw ErrorDescarga(
        e.message.contains('host lookup') ||
                e.osError?.message.contains('host') == true
            ? MotivoDescarga.noEncontrada
            : MotivoDescarga.sinConexion,
      );
    } on http.ClientException catch (e) {
      throw ErrorDescarga(
        e.message.contains('host lookup')
            ? MotivoDescarga.noEncontrada
            : MotivoDescarga.sinConexion,
      );
    }
    if (respuesta.statusCode != 200) {
      throw ErrorDescarga(
        MotivoDescarga.respuesta,
        codigo: respuesta.statusCode,
      );
    }
    return respuesta;
  }
}

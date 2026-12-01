import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class EnderecoService {
  final _cache = <String, ({String cidade, String bairro})>{};
  DateTime? _ultimaConsulta;

  Future<({String cidade, String bairro})> consultar(LatLng ponto) async {
    final lat = ponto.latitude.toStringAsFixed(5);
    final lon = ponto.longitude.toStringAsFixed(5);
    final chave = '$lat,$lon';
    final salvo = _cache[chave];
    if (salvo != null) return salvo;

    final ultima = _ultimaConsulta;
    if (ultima != null) {
      final espera =
          const Duration(seconds: 1) - DateTime.now().difference(ultima);
      if (espera > Duration.zero) await Future<void>.delayed(espera);
    }
    _ultimaConsulta = DateTime.now();
    const host = String.fromEnvironment(
      'GEOCODING_HOST',
      defaultValue: 'nominatim.openstreetmap.org',
    );
    final resposta = await http
        .get(
          Uri.https(host, '/reverse', {
            'format': 'jsonv2',
            'lat': lat,
            'lon': lon,
            'zoom': '17',
            'accept-language': 'pt-BR',
          }),
          headers: {
            if (!kIsWeb) 'User-Agent': 'BicoLocal/br.edu.unidavi.bicolocal',
          },
        )
        .timeout(const Duration(seconds: 8));
    if (resposta.statusCode != 200) {
      throw StateError('Serviço de endereços indisponível.');
    }
    final json =
        jsonDecode(utf8.decode(resposta.bodyBytes)) as Map<String, dynamic>;
    final dados = json['address'] as Map<String, dynamic>?;
    if (dados == null) throw StateError('Endereço indisponível.');

    final cidade =
        (dados['city'] ??
                dados['town'] ??
                dados['municipality'] ??
                dados['village'] ??
                '')
            as String;
    final bairro =
        (dados['suburb'] ??
                dados['city_district'] ??
                dados['neighbourhood'] ??
                dados['quarter'] ??
                '')
            as String;
    return _cache[chave] = (cidade: cidade, bairro: bairro);
  }
}

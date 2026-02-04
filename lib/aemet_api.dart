import 'dart:convert';
import 'package:http/http.dart' as http;

Future<String> primeraPeticion(String idMunicipio) async {
  final url = Uri.parse(
    'https://opendata.aemet.es/opendata/api/prediccion/especifica/municipio/diaria/$idMunicipio',
  );

  final response = await http.get(
    url,
    headers: {
      'api_key':
          'eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJqb2FxdWluLmRhbTI0QGdtYWlsLmNvbSIsImp0aSI6Ijg3YzA5Y2ZmLTExODUtNDZiMy1hYjBiLTk3NDNhMzQ0NGU0ZSIsImlzcyI6IkFFTUVUIiwiaWF0IjoxNzY5NTMxOTc2LCJ1c2VySWQiOiI4N2MwOWNmZi0xMTg1LTQ2YjMtYWIwYi05NzQzYTM0NDRlNGUiLCJyb2xlIjoiIn0.t28cypg9Q8RT4-y3Pcz05Jh1R5Z89WpjViBfsE2iLyQ',
    },
  );

  if (response.statusCode != 200) {
    throw Exception('Error HTTP');
  }

  final jsonRespuesta = json.decode(response.body);

  if (jsonRespuesta['descripcion'] != 'exito') {
    throw Exception('La API no devolvió éxito');
  }

  return jsonRespuesta['datos'];
}

Future<dynamic> segundaPeticion(String urlDatos) async {
  final response = await http.get(Uri.parse(urlDatos));

  if (response.statusCode != 200) {
    throw Exception('Error al obtener datos reales');
  }

  return json.decode(response.body);
}

Future<void> obtenerPrediccion(String idMunicipio) async {
  final urlDatos = await primeraPeticion(idMunicipio);
  final prediccion = await segundaPeticion(urlDatos);

  print(prediccion);
}

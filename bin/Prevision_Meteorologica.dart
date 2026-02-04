import 'package:http/http.dart'
    as http; // Importamos el paquete para hacer peticiones web
import 'dart:convert'; // Importamos la utilidad para transformar JSON en Mapas de Dart

class PrevisionMeteorologica {
  // Atributos con 'final' porque el nombre y código no cambiarán tras crear el objeto
  final String municipio;
  final String codigo;

  // Atributos con '?' (Nullable) porque al empezar no tienen valor hasta que responda la API
  int? tMax;
  int? tMin;
  String? estado;
  String? periodo;
  int? precipitacion;

  // Constructor simplificado de Dart (asigna los parámetros automáticamente a los atributos)
  PrevisionMeteorologica(this.municipio, this.codigo);

  // Future<bool> indica que es una tarea asíncrona que devolverá si tuvo éxito o no
  Future<bool> obtenerPrevision() async {
    // Definimos la API Key (En una empresa real iría en un archivo oculto .env)
    const String apiKey =
        "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJqb2FxdWluLmRhbTI0QGdtYWlsLmNvbSIsImp0aSI6Ijg3YzA5Y2ZmLTExODUtNDZiMy1hYjBiLTk3NDNhMzQ0NGU0ZSIsImlzcyI6IkFFTUVUIiwiaWF0IjoxNzY5NTMxOTc2LCJ1c2VySWQiOiI4N2MwOWNmZi0xMTg1LTQ2YjMtYWIwYi05NzQzYTM0NDRlNGUiLCJyb2xlIjoiIn0.t28cypg9Q8RT4-y3Pcz05Jh1R5Z89WpjViBfsE2iLyQ";

    // Construimos la URL usando interpolación de strings ($codigo y $apiKey)
    final url = Uri.parse(
      'https://opendata.aemet.es/opendata/api/prediccion/especifica/municipio/diaria/$codigo?api_key=$apiKey',
    );

    try {
      // await detiene la ejecución hasta que el servidor responda (sin bloquear la app)
      final response = await http.get(url);

      // Si el código no es 200 (OK), algo ha ido mal.
      if (response.statusCode != 200) return false;

      // Transformamos el texto plano (String) de la respuesta en un Mapa (JSON)
      final bodyJSON = jsonDecode(response.body);

      // La API de AEMET devuelve una URL temporal en el campo "datos" donde están los valores reales
      final String urlDatos = bodyJSON["datos"];

      // Segunda petición para obtener los datos meteorológicos finales
      final responseData = await http.get(Uri.parse(urlDatos));
      if (responseData.statusCode != 200) return false;

      // Decode de la lista de datos (AEMET devuelve una lista en la raíz [])
      final List infoMeteo = jsonDecode(responseData.body);

      // Accedemos al primer día de predicción disponible
      final diaActual = infoMeteo[0]["prediccion"]["dia"][0];

      // Mapeo de datos: Extraemos los valores del mapa JSON y los guardamos en nuestra clase
      // Accedemos a la lista de probabilidad de precipitación (primer valor)
      precipitacion = diaActual["probPrecipitacion"][0]["value"];

      // Extraemos temperaturas máxima y mínima
      tMax = diaActual["temperatura"]["maxima"];
      tMin = diaActual["temperatura"]["minima"];

      // Cogemos el primer estado del cielo de la lista de franjas horarias
      final estadoCielo = diaActual["estadoCielo"][0];
      estado = estadoCielo["descripcion"];
      periodo = estadoCielo["periodo"];

      return true; // Todo ha salido bien
    } catch (e) {
      // Si hay un error de red o de parseo, lo capturamos aquí para que la app no explote
      print("Error detectado: $e");
      return false;
    }
  }

  void mostrar() {
    print("=======================================");
    print("LOCALIZACIÓN: $municipio. CP: $codigo");

    // Verificamos si tMax tiene valor para asegurar que se llamó a obtenerPrevision
    if (tMax != null) {
      print("TEMPERATURAS: $tMin°C - $tMax°C");
      print("ESTADO CIELO: $estado (Periodo: $periodo)");
      print("LLUVIA: $precipitacion%");
    } else {
      print("error, No hay datos cargados.");
    }
    print("=======================================");
  }
}

// Punto de entrada de la aplicación
void main() async {
  // Creamos la instancia
  final alicante = PrevisionMeteorologica("Alicante", "03001");

  print("Consultando a la AEMET...");

  // Ejecutamos la petición y esperamos el resultado
  bool exito = await alicante.obtenerPrevision();

  if (exito) {
    alicante.mostrar(); // Si hubo éxito, imprimimos
  } else {
    print("Error: No se pudo obtener el clima.");
  }
}

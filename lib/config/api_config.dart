import 'package:flutter/foundation.dart' show kIsWeb;

// Si ejecutas en el navegador (Chrome) o en desktop local, usa 127.0.0.1 (tu backend Django).
// Si ejecutas en el emulador Android usa 10.0.2.2 para alcanzar el host desde el emulador.
// Para un dispositivo físico, reemplaza por la IP de tu PC en la red local, p.ej. 'http://192.168.1.12:8000'
final String apiBaseUrl = kIsWeb ? 'http://127.0.0.1:8000' : 'http://10.0.2.2:8000';


# Prisma Music

Reproductor nativo para macOS, escrito en Swift y SwiftUI. Versión estable **0.23.0**.

[Descargar la versión estable 0.23.0 para Apple Silicon](https://github.com/josue758/PrismaMusic/releases/tag/v0.23.0) · [Ver el código](https://github.com/josue758/PrismaMusic)

## Instalar y probar

Requiere **macOS 26 o posterior**. El instalador incluido contiene una compilación para **Apple Silicon**.

1. Abre `Prisma-Music-0.23.0.dmg` y arrastra **Prisma Music** a **Aplicaciones**.
2. Abre la aplicación y sigue la bienvenida para elegir idioma, biblioteca y estilo. Incluye tres piezas instrumentales originales de 24 segundos, etiquetadas y listas para reproducir.
3. Pulsa **Añadir música** o `⌘O`: puedes elegir archivos, carpetas y volúmenes de red.
4. Haz doble clic en una canción o pulsa el botón de reproducción. También puedes abrir archivos de audio con la aplicación desde Finder.

En este Mac se actualiza en `/Applications/Prisma Music.app`. Si Prisma estaba abierta, ciérrala por completo (`⌘Q`) y vuelve a abrirla para cargar la versión 0.11. La actualización conserva tus datos.

## Añadir canciones nuevas del NAS

Prisma revisa las carpetas aproximadamente cada minuto y medio mientras está abierta. Puedes desactivar la búsqueda automática en **Ajustes → Biblioteca**. Para buscar en ese momento, usa **Archivo → Buscar canciones nuevas** o pulsa **⌘ + R**. Prisma recorre las carpetas y lee las etiquetas de los archivos nuevos. Si cambiaste etiquetas o eliminaste archivos, usa **Ajustes → Biblioteca → Volver a leer todas las etiquetas**.

## Actualizar Prisma Music

En el menú **Prisma Music → Buscar actualizaciones…**, revisa la versión y sus cambios. Descarga y abre el DMG desde Prisma. Luego cierra Prisma Music, arrástrala a Aplicaciones y vuelve a abrirla.

Si el NAS se desconecta al abrir una pista, usa **Reconectar y reintentar** e indica el recurso original. Completa la conexión en Finder. Para mover la biblioteca a otro disco o carpeta, usa **Ajustes → Biblioteca → Reubicar fuente…** y selecciona la carpeta nueva con la misma estructura.

## Novedades de la versión 0.11

El botón de pantalla completa abre una sala de escucha en otra ventana y otro espacio de macOS, con carátula, letra y controles del mismo reproductor. Volver a la biblioteca o Esc cierran esa ventana; no cambian tu filtro ni posición de navegación.

**Español junto al original** muestra traducciones automáticas bajo cada verso. Apple procesa la traducción en el Mac. Inglés y japonés se probaron con los modelos instalados; otros idiomas dependen de la compatibilidad de macOS. Si faltan modelos, **Activar traducción de este idioma** permite solicitar su descarga en el diálogo del sistema. El menú permite corregir el idioma detectado. Si la traducción falla, el original permanece visible. Las traducciones no sobrescriben etiquetas ni letras del archivo y se conservan solo en una caché de memoria limitada. Se puede desactivar en Letras o Ajustes → Letras y visualizador.

La búsqueda usa LRCLIB para letras originales en distintos idiomas. Normaliza Unicode japonés y acentos portugueses, prueba consultas sin el álbum y comprueba título, artista, duración y marcas de directo/remix. No sustituye una letra local válida y no garantiza que el catálogo tenga todas las canciones.

La traducción automática puede perder matices. En letras que mezclan idiomas se puede seleccionar la lengua principal; no se promete una traducción correcta de cada lengua dentro de una misma canción.

El instalador de esta versión utiliza firma ad hoc.

## Novedades de la versión 0.10

Selecciona una fila y usa ↑/↓ para recorrer la lista sin iniciar reproducción; Intro reproduce la selección. ⌘F enfoca la búsqueda y Esc la vacía y sale. Los controles no interceptan combinaciones con modificadores destinadas a otros atajos. Las filas exponen selección y acciones de reproducción/álbum a accesibilidad. ⌘I conserva la canción seleccionada en el inspector.

Reducir transparencia utiliza superficies opacas que respetan el tema del sistema. La versión de la interfaz, los paquetes y las peticiones de red proviene de un único manifiesto. GitHub Actions ejecuta pruebas, compila y verifica el instalador en macOS 26 con Apple Silicon.

## Novedades de la versión 0.9

**Álbumes con su propia página.** Pulsar una carátula o su título abre sus canciones; el botón de reproducción es independiente. La ficha muestra portada cuadrada, artista, año, duración y controles para reproducir o mezclar el álbum. Lee números de disco y pista de FLAC, ID3 y MP4; si faltan, utiliza el prefijo numérico del archivo y su nombre. Los álbumes de artistas distintos conservan su identidad y las colaboraciones separadas por `;` se reúnen bajo su primer artista.

**Fotografías de artistas.** La cuadrícula utiliza retratos reales cuando están disponibles y unas iniciales cuando no hay foto. Las fichas priorizan fotografías de Wikimedia vinculadas al artista por Wikidata, resolución, encuadre y fecha. Incluyen encuadre que considera los rostros, fondo difuminado y colores de la fotografía. **Cambiar foto** permite elegir entre las imágenes encontradas y guardar la elección en este Mac; cada opción enlaza a su autor y licencia. No se garantiza que Wikimedia tenga una fotografía adecuada para todos los artistas.

**Navegación coherente.** Canciones, favoritos, recientes, playlists y fichas comparten filas y controles. Se corrigen títulos, recuentos, filtros y la salida de una ficha al navegar o buscar. Las fotos se cargan de forma progresiva, con descargas serializadas y cachés limitadas; la nueva lectura del orden se limita al álbum abierto y conserva tus favoritos y etiquetas editadas.

Con internet activado, la sección Artistas consulta nombres en Wikipedia/Wikimedia al mostrar sus fichas e imágenes. No envía archivos de audio ni la biblioteca completa. Las elecciones se guardan en `artist-photo-choices.json`, dentro de los datos personales de Prisma, fuera del repositorio y del instalador.

## Novedades de la versión 0.8

**DAC y salidas de audio.** El botón de altavoz de la barra y Ajustes → Sonido permiten elegir una salida Core Audio por su identificador persistente, ver canales y frecuencia y seguir la salida predeterminada de macOS. Se actualiza al conectar/desconectar dispositivos; una salida elegida que desaparece pausa la reproducción y no la desvía silenciosamente a otros altavoces.

**Salida directa para uso bit-perfect.** Omite físicamente el EQ, balance y velocidad en el grafo, utiliza ganancia unitaria y solicita la frecuencia nativa de la canción. El acceso exclusivo es opcional y se muestra solo si el dispositivo lo concede. Se rechazan rutas inalámbricas o frecuencias/canales incompatibles; se intenta restaurar la frecuencia anterior y liberar la reserva al cambiar de ruta o cerrar. El volumen de Prisma queda al 100 % en este modo: ajusta primero el volumen físico del equipo. Tus ajustes DSP se conservan al volver al modo normal. La prueba de renderizado confirma igualdad exacta de muestras PCM de 24 bits dentro de Prisma; no certifica los bits entregados por un DAC físico ni los efectos del controlador o del sistema.

**AirPlay.** Botón nativo de selección de destinos, conectado a un reproductor AVPlayer real. Esta ruta usa el transporte del sistema; no aplica el EQ, balance ni la salida directa del motor Core Audio. El panel permite volver a la salida local. La aparición y funcionamiento de receptores depende de macOS, la red y los dispositivos disponibles.

**Artistas.** Pulsar un artista abre su ficha con biografía, fotografía atribuida cuando está disponible, álbumes, canciones, géneros y duración de tu colección. Puedes reproducir todo, mezclar, seleccionar un álbum, consultar una canción o marcar favoritos. Las colaboraciones etiquetadas con `;` aparecen en las fichas de cada participante. Desde la versión 0.9, Wikipedia y Wikimedia se consultan al mostrar artistas o abrir una ficha con internet activado; se envía el nombre del artista, no tu colección. Las coincidencias ambiguas o no musicales se omiten y la biblioteca local sigue disponible.

## Novedades de la versión 0.7.1

La apertura del audio se realiza en segundo plano, con una sola apertura simultánea y cancelación de solicitudes que ya no interesan. Si el NAS tarda, la interfaz sigue disponible y muestra la canción pendiente. Puedes cancelar desde el botón de reproducción. Una respuesta antigua no reemplaza la selección más reciente, y pulsar Siguiente varias veces avanza desde la canción pendiente.

Los archivos con extensión FLAC cuyo contenido corresponde a otro formato se identifican por sus datos y se entregan a AVFoundation con el tipo correcto. Se muestra el códec real y se evita clasificar AAC como sin pérdida por el nombre del archivo.

La restauración de sesión recupera selección y posición sin abrir el archivo hasta que se solicita reproducir. Los errores de apertura distinguen el fallo del audio sin etiquetar todos los errores como desconexiones. La barra, el minirreproductor, la escucha inmersiva y la fila pendiente muestran el estado de carga. Se acorta el nombre de Recientes en la barra lateral para evitar recortes.

Las llamadas de apertura del sistema pueden tardar en terminar aunque se cancele: Prisma descarta el resultado y limita la concurrencia, pero no interrumpe por la fuerza la operación SMB. La construcción y el control del motor permanecen en el hilo principal.

## Novedades de la versión 0.7

La nueva bienvenida permite elegir español, inglés o portugués, añadir música local o conectar un NAS, leer/editar etiquetas de biblioteca, probar tres estilos de cristal y ajustar la pantalla inicial, la recuperación de sesión y las búsquedas online. Se puede reabrir desde el menú de Prisma Music o Ajustes. Los estilos conservan el ecualizador y los ajustes de sonido.

**Reintentar archivos con error**, en Ajustes → Biblioteca, vuelve a leer los fallos del último informe sin eliminar canciones ajenas al reintento.

La importación de colecciones grandes en NAS usa un recorrido de directorios que evita consultas repetidas por cada nombre de archivo. La comprobación de fechas/tamaños y la lectura de etiquetas se distribuyen entre un máximo configurable de dos, cuatro u ocho archivos simultáneos (cuatro por defecto). Los resultados se guardan por lotes y las canciones sin cambios se omiten al volver a escanear.

Los FLAC se leen mediante sus cabeceras STREAMINFO, comentarios Vorbis y bloques de imagen, con límites de tamaño y validación de longitudes. Se extraen título, artista, álbum, género, fecha, letras, carátula, duración, canales y profundidad, sin decodificar ni copiar el audio completo. El bitrate mostrado es una estimación del flujo comprimido. Los casos no compatibles conservan la vía de AVFoundation. Esto valida la lectura de metadatos y cabeceras; no acredita cada muestra de audio de cada archivo.

El recorrido identifica una sola vez por carpeta los archivos `cover.jpg`, `folder.jpg`, `cover.png`, `.lrc` y `.txt`, sin distinguir mayúsculas. Se comprueba el tamaño de las imágenes externas antes de cargarlas. La importación conserva favoritos, historial y etiquetas editadas incluso cuando se actualizan durante el escaneo.

La validación de una colección real encontró los 7.854 archivos de su inventario independiente: 7.813 importados y 41 incidencias identificadas, sin omisiones fuera del informe. El reintento confirmó archivos con cabecera a cero, lecturas vacías y rutas que el NAS listaba pero no permitía abrir. Los originales se conservaron.

**Ajustes → Biblioteca** muestra el progreso y el resumen de lectura. **Mostrar informe de lectura** revela `scan-report.json` en la carpeta de datos, con los totales y las rutas de los archivos que dieron error. El informe se conserva entre sesiones. Es un archivo personal y no debe publicarse junto al código.

Al restaurar un bookmark cuya ruta cambia, se trasladan también las referencias de canciones, playlists, etiquetas editadas y sesión.

Si detienes **Buscar música nueva**, Prisma guarda las canciones ya importadas, las carpetas pendientes y los archivos encontrados que todavía faltan por leer. Pulsa **Continuar buscando canciones nuevas** en el informe o vuelve a abrir Prisma con la búsqueda al iniciar activada. Si el sistema identifica la ubicación como un volumen distinto, Prisma inicia una búsqueda nueva en esa fuente y conserva la biblioteca. Una búsqueda posterior recoge archivos añadidos a carpetas que ya se habían recorrido antes de la pausa.

## Novedades de la versión 0.5.1

La prueba con un NAS SMB real reprodujo y decodificó un FLAC de 24 bits/96 kHz, avanzó a otra posición y reanudó después de pausar. También se probó su control desde el minirreproductor y se exportó una copia JSON con la carátula incorporada. Esto verifica ese archivo y esas operaciones, no todos los formatos ni una desconexión real durante la reproducción.

La exploración muestra la carpeta y el número de audios encontrados, con cancelación directa en la barra de estado. Durante la lectura de etiquetas, los resultados llegan por lotes de hasta 32 archivos o aproximadamente cada segundo, después de completar cada lectura individual. Las llamadas de red del sistema pueden tardar antes de devolver el control al cancelar.

Se recuperan bitrate y profundidad de origen mediante AudioToolbox cuando no están disponibles en la descripción habitual del flujo; la vista inmersiva muestra bits y kHz. El indicador de origen muestra NAS para las pistas identificadas como volumen de red al leer sus metadatos. Los FLAC antiguos sin estos datos se vuelven a leer en el próximo escaneo.

Los álbumes destacados conservan tres columnas cuando hay pocas portadas para evitar una carátula enorme. La telemetría del reproductor se actualiza a 15 Hz; el reloj visual mantiene su animación independiente. La restauración de sesión respeta una reproducción iniciada mientras se escaneaba, y las consultas de metadatos no reemplazan el estado del escaneo.

29 pruebas aprobadas con las opciones de NAS e internet activadas: permisos denegados y recuperación, fuentes superpuestas, audio dañado, SQLite corrupto, invalidación de consultas, progreso/cancelación, metadatos FLAC de 24 bits y decodificación real desde SMB, además de la cobertura anterior.

## Novedades de la versión 0.5

- Guardado incremental en segundo plano, con transacciones SQLite y consolidación de cambios pendientes. Al salir se espera la escritura; un error impide cerrar sin avisar.
- Migración desde JSON que conserva una copia `library-v0.4-backup.json`. Una biblioteca dañada muestra un error y bloquea el reemplazo automático.
- Carátulas compartidas por contenido, reducidas hasta 1024 px. Cachés con objetivos de 8 MiB para datos y 32 MiB para imágenes decodificadas; son límites orientativos de NSCache, no una garantía de RAM total.
- Filtros, agrupaciones y estadísticas reutilizan resultados mientras no cambien los datos. En pausa se evitan publicaciones continuas de posición y nivel sin cambios.
- Una lectura incompleta, cancelada o de una ubicación que cambió de identidad conserva las entradas existentes. El escaneo permite cancelar y muestra el estado de cada fuente. No se monta un NAS automáticamente al restaurar bookmarks.
- Abrir un audio desde Finder lo importa y reproduce. Reproducir/pausar usa `⇧⌘P`, evitando capturar los espacios de la búsqueda. Las copias JSON incorporan sus carátulas y se escriben en segundo plano.
- Respuestas de proveedores limitadas a 8 MiB y cancelables.

En 0.5.1 se realizó una prueba de streaming con un archivo FLAC desde un NAS real montado en Finder. Para usar tu servidor, móntalo en Finder mediante `smb://servidor/carpeta` y añade su carpeta de música. Las pruebas con directorios locales complementan la cobertura de errores y desconexión. La apertura inicial del decodificador y algunas operaciones del sistema pueden tardar si el servidor no responde.

## Novedades de la versión 0.4

Esta versión refina la respuesta de la interfaz:

- Transiciones suaves entre biblioteca, escucha y visualizador; el indicador de selección acompaña el cambio de sección. Los paneles laterales aparecen con una transición breve.
- Carátulas y tarjetas con iluminación y profundidad sutil al pasar el cursor. Los botones responden a la presión y los corazones cambian de estado con una animación corta.
- Fundido entre portadas al cambiar de canción, también en la barra inferior y el minirreproductor. El icono de reproducción cambia con una transición nativa.
- El fondo y la carátula conservan la fase de su movimiento al pausar; al reanudar continúan desde allí, sin volver a una posición inicial.
- Barra temporal con previsualización de tiempo bajo el cursor. Al arrastrar, la posición se confirma al soltar para evitar reiniciar el audio en cada movimiento. Una vez enfocada permite saltos de cinco segundos con las flechas; conserva los atajos de siguiente/anterior con Comando.
- Avisos breves para favoritos, cola y playlists, con **Deshacer** en las acciones compatibles. Una eliminación de playlist puede deshacerse durante el aviso. Las acciones antiguas no pueden deshacer un aviso más reciente, y deshacer un cambio de cola conserva la canción activa.

Los controles **Animaciones de la interfaz**, **Reflejos y profundidad con el cursor** y **Avisos breves con Deshacer** están en Ajustes → Apariencia. El movimiento de fondo sigue teniendo sus propios controles. La opción global **Reducir movimiento** retira las transiciones espaciales y el paralaje. No se agregan sonidos de interfaz que interrumpan la música.

## Carátulas, color y movimiento

La sala de pantalla completa da protagonismo a la carátula y a las letras. Se abre haciendo clic en la carátula del reproductor o en el botón de pantalla completa.

Los colores se extraen de la carátula local en segundo plano, sin enviar la imagen a servicios externos. Una transición suave acompaña los cambios de canción. Cuando no hay imagen, se utiliza la paleta de la portada generativa de Prisma; la interfaz indica su procedencia. Las imágenes blancas, negras o transparentes tienen tratamiento específico.

El fondo y la carátula tienen un movimiento suave modulado por el nivel RMS real del audio, no por una detección de tempo ni por datos inventados. La animación se limita a 24 fps, se detiene en pausa y respeta **Reducir movimiento**. **Reducir transparencia** desactiva el fondo decorativo translúcido y usa materiales más opacos.

En **Ajustes → Apariencia** puedes activar o desactivar por separado los colores adaptativos, el movimiento del fondo y la animación de la carátula, además de regular transparencia y luz ambiental. Elegir uno de los ocho colores manuales desactiva la adaptación de color; puedes reactivarla con su interruptor. Los ajustes de sonido y biblioteca de 0.2 se migran sin restablecerlos.

La sala de escucha muestra la calidad del archivo y permite consultar las letras, con sincronización cuando está disponible.

## Novedades de la versión 0.2

- Diseño renovado: pantalla de inicio editorial, álbumes en primer plano, estadísticas reales de la colección, barra lateral flotante y controles con Liquid Glass nativo. Nuevas carátulas generativas vectoriales para archivos sin imagen.
- Panel de configuración en siete secciones: Sonido, Reproducción, Biblioteca, Metadatos e internet, Apariencia, Letras y visualizador, Atajos y acerca de.
- Motor de audio AVAudioEngine con ecualizador de diez bandas, seis presets y modo personalizado, preamplificación y compensación automática de realces. Balance estéreo y velocidad 0,5×–1,5× conservando el tono.
- Cola editable: reproducir a continuación, añadir, subir/bajar y quitar canciones pendientes.
- Playlists locales, favoritos, historial de escucha y vista de formatos sin pérdida.
- La luna del reproductor y de pantalla completa abre el temporizador. También está en el menú **Reproducir**. Elige 15, 30, 60 o 90 minutos, o detente al terminar la canción actual. En **Ajustes → Reproducción** puedes escribir una duración de 1 a 240 minutos. Elegir un modo sustituye al anterior.
- Recuperación de la canción y posición en pausa al abrir. Opción de evitar el reposo del sistema mientras se reproduce.
- Ocho colores, material suave/cristalino, luz ambiental, densidad de filas, tamaño de álbumes, indicadores de calidad y pantalla de inicio configurable.
- Letras con tamaño configurable, ajuste de sincronización ±10 segundos y seguimiento opcional del verso.
- Tres visualizadores reactivos al RMS: Aurora, Órbita y Ondas. Sensibilidad y 24/30/60 fps configurables; respeta Reducir movimiento.
- Minirreproductor con nivel flotante y visibilidad en todos los escritorios configurables.
- Búsqueda de carátulas y letras activable por separado; relectura completa de etiquetas, escaneo con/sin subcarpetas y exportación de biblioteca JSON o selección M3U8.

La vista Sin pérdida clasifica el **archivo de origen**. Ajustes → Sonido muestra las opciones de salida directa y acceso exclusivo compatibles con el dispositivo. La compensación de EQ reserva margen según el mayor realce. La copia JSON es una exportación de la biblioteca.

## Qué incluye

- Controles nativos y material Liquid Glass mediante `glassEffect` y estilos `glass` de SwiftUI.
- Biblioteca persistente; búsqueda por palabras y filtros combinados por artista, género y año. Busca también por título y álbum.
- Vistas de canciones, álbumes, artistas y favoritos; orden por título, artista, álbum o año.
- Reproducción, pausa, anterior/siguiente, búsqueda temporal, volumen, aleatorio y repetición de biblioteca o canción.
- Controles multimedia integrados con Now Playing y MPRemoteCommandCenter.
- Información técnica por canción: contenedor y códec, bitrate estimado del flujo de audio, tamaño del archivo (y bytes exactos), frecuencia de muestreo, canales y profundidad de bits cuando el formato la expone. Pulsa `⌘I`, el botón ⓘ o clic secundario → **Información del archivo**. El formato y bitrate también aparecen en la lista y en el reproductor.
- Ocho colores de acento, apariencia clara/oscura/sistema e idiomas español, inglés y portugués.
- Pantalla completa nativa (`⌃⌘F`). Visualizadores inspirados en los visualizadores de iTunes: responde al nivel RMS real del audio, con respeto a Reducir movimiento. No es un analizador FFT.
- Minirreproductor flotante (`⇧⌘M`), visible en los escritorios y sobre otras aplicaciones. **Es una ventana de audio tipo PiP; no implementa el PiP de vídeo del sistema.**
- Lectura automática de título, artista, álbum, género, año, carátulas y letras desde los metadatos del archivo al importar. En los siguientes inicios, revisa los cambios de las ubicaciones guardadas.
- Carátulas locales `cover.jpg`, `folder.jpg`, `Folder.jpg` y `cover.png`; letras `.lrc` o `.txt` con el mismo nombre base del audio. Las letras LRC se sincronizan y permiten saltar a un verso.
- Búsqueda de carátulas en iTunes y letras en LRCLIB al reproducir una canción que tenga datos faltantes. Se puede desactivar en Ajustes. También hay búsqueda manual en el menú contextual y el panel Letras.
- Edición de título, artista, álbum, género y año en la biblioteca: clic secundario → Editar etiquetas de biblioteca.

**Los cambios de etiquetas y los resultados de internet se guardan en la biblioteca de Prisma. No se reescriben las etiquetas de los archivos originales.** La primera versión no incluye un servicio de identificación acústica de canciones sin etiquetas.

El escáner reconoce MP3, M4A, AAC, AIFF, WAV, FLAC, CAF, MP4 y ALAC; la reproducción y extracción concretas dependen del códec que admita AVFoundation en el sistema. Los archivos DRM no están soportados. Las pruebas de audio incluidas verifican M4A/AAC.

## Finder y NAS

Pulsa **Conectar a un NAS…**, introduce `smb://servidor/recurso` y abre la dirección en Finder. Finder gestiona la autenticación y el montaje; no almacenes contraseñas en la dirección. Después pulsa **Añadir música** y selecciona la carpeta montada en **Ubicaciones** o `/Volumes`.

Prisma recuerda las ubicaciones con bookmarks. Si el NAS está desconectado, conserva la biblioteca y muestra un aviso. Vuelve a montar el recurso en Finder y pulsa Actualizar biblioteca (`⌘R`). No incorpora descubrimiento automático, cliente SMB propio ni almacenamiento de contraseñas. Se verificó la reproducción de un FLAC desde un NAS SMB real en 0.5.1; otros formatos y la desconexión real durante la reproducción quedan pendientes.

Para quitar una carpeta, clic secundario en su nombre → **Quitar ubicación**. Esto solo elimina su referencia de Prisma; no borra los archivos.

## Datos e internet

La biblioteca se guarda de forma incremental en `~/Library/Application Support/PrismaMusic/library.sqlite` (SQLite con WAL) y las carátulas compartidas en `Artwork/`; los ajustes de escucha se guardan en `preferences.json` y la sesión pausada en `playback.json`, junto a la biblioteca. El color, idioma, tema y volumen se guardan con el identificador `local.prisma.music`. Se conservan la biblioteca, favoritos y etiquetas de la versión 0.1.

La opción **Completar desde internet** está activada inicialmente. Envía título y artista a iTunes; título, artista, álbum y duración a LRCLIB. No se envían archivos de audio, rutas locales ni credenciales del NAS. Las búsquedas solo aceptan coincidencia de título/artista para carátulas; las letras usan la consulta exacta de LRCLIB y alternativas de búsqueda que comprueban título, artista, duración y versión. La disponibilidad depende del catálogo y de la conexión. Los resultados pueden requerir revisión para versiones en directo o remasterizadas. Se muestra la procedencia de letras y un enlace a iTunes cuando hay carátula en línea.

Las piezas demo no realizan búsquedas en internet.

## Desarrollar

No tiene dependencias externas de Swift. Requiere Xcode 26+ / Swift 6.2+ y el SDK de macOS 26 o posterior.

```bash
swift test
./scripts/build.sh
open "build/Prisma Music.app"
```

Abre `Package.swift` en Xcode para editar el proyecto. `./scripts/build.sh debug` crea un paquete de depuración. El script genera el `.app`, copia el bundle de recursos y aplica una firma ad hoc local. El `.app` entregado no está notarizado ni firmado con un certificado Developer ID; para distribución pública será necesario configurar la firma y notarización de Apple.

Pruebas de proveedores en internet, opcionales:

```bash
PRISMA_LIVE_NETWORK=1 swift test
```

Para repetir la comprobación con un audio de tu NAS ya montado:

```bash
PRISMA_NAS_FILE="/Volumes/TuNAS/Musica/prueba.flac" PRISMA_LIVE_NETWORK=1 swift test
```

El archivo se abre solo para lectura y se decodifica mediante renderizado offline, sin modificar el audio ni hacer sonar los altavoces. Sin las variables correspondientes, se omiten diez pruebas externas.

Las pruebas ordinarias no necesitan internet. También verifican la migración desde 0.1, playlists/cola, persistencia de ajustes y que el ecualizador atenúe una señal real de 1 kHz mediante renderizado offline sin activar los altavoces. Cubren filtros y acentos, parser LRC, lectura de etiquetas y decodificación de tres audios reales, persistencia de edición/favoritos y comportamiento con una ubicación desconectada o archivos borrados.

## GitHub

Repositorio público: [josue758/PrismaMusic](https://github.com/josue758/PrismaMusic), bajo licencia MIT. Las descargas están en [Releases](https://github.com/josue758/PrismaMusic/releases).

Para descargar el código y ejecutar las pruebas en un Mac con las herramientas indicadas arriba:

```bash
git clone https://github.com/josue758/PrismaMusic.git
cd PrismaMusic
swift test
./scripts/build.sh
```

Los archivos personales de biblioteca (`library.sqlite`, `library.json`, `Artwork/`) y tu música no forman parte del proyecto y no deben agregarse al repositorio.

Los binarios de instalación deben adjuntarse a una Release, no al historial de código. El proyecto incluye únicamente las tres piezas demo originales, que se pueden redistribuir bajo la licencia del proyecto.

## Referencias de APIs

- [Apple: aplicar Liquid Glass a vistas personalizadas](https://developer.apple.com/documentation/swiftui/applying-liquid-glass-to-custom-views)
- [Apple: medición de audio con AVAudioEngine](https://developer.apple.com/documentation/avfaudio/avaudioplayer/updatemeters())
- [Apple: iTunes Search API](https://performance-partners.apple.com/search-api)
- [LRCLIB: documentación](https://lrclib.net/docs)


## Revisar y corregir la colección

En **Ajustes → Biblioteca → Revisión de etiquetas**, elige etiquetas faltantes, variantes de álbumes o posibles duplicados. Las coincidencias se basan en etiquetas y duración; no se borra música. Selecciona las pistas de un grupo y abre **Vista previa de edición**. Activa solamente los campos que quieras cambiar y comprueba la vista previa antes de aplicar. En Canciones también puedes seleccionar varias filas con ⌘ o Mayús y abrir **Editar etiquetas por lotes** desde su menú contextual.

Se pueden corregir artista, álbum, artista del álbum, género, año y disco, y numerar las pistas. El editor individual añade título y número de pista. Año, disco y pista admiten valores de 1 a 9999 o vacíos. Las correcciones se guardan por campo en Prisma y se conservan al reescanear. **Deshacer edición de etiquetas** recupera el último lote durante la sesión, conservando favoritos y estadísticas posteriores. **Recuperar etiquetas del archivo**, en el editor individual, vuelve a leer el original. Puedes activar **Guardar también en los archivos FLAC** en el editor individual o por lotes. Prisma guarda los cambios en cada FLAC seleccionado con permiso de escritura, conservando el audio codificado. En una lista de canciones puedes arrastrar sobre los títulos, ampliar la selección con Mayús y las flechas o seleccionarlas todas con ⌘A.

**Ver informe del escaneo** abre las incidencias dentro de la app: busca un archivo, ruta o mensaje y reintenta ese archivo o todas las incidencias. Tras una interrupción, **Continuar buscando canciones nuevas** recorre las carpetas y omite las etiquetas de pistas ya incorporadas. La reubicación de una fuente muestra avance y permite cancelar sin cambiar la ubicación guardada.

Prisma comprueba SQLite al abrir y conserva hasta siete copias diarias en **Mostrar carpeta de datos → Backups**. Si detecta corrupción, recupera una copia válida y conserva los originales en una carpeta `Damaged-…`. La copia puede ser anterior a los cambios más recientes y no incluye la música ni las carátulas. La exportación JSON manual sigue disponible.

La ficha de cada artista muestra hasta cinco canciones más reproducidas, según el contador local de Prisma, y botones para ir a sus canciones y álbumes.

## Mejoras de la versión 0.15.0

- En **Listas → + → Nueva lista inteligente**, combina criterios como género, formato, frecuencia y pistas sin reproducir. La lista se actualiza con la biblioteca. **Agregadas este mes** usa las fechas registradas a partir de esta versión.
- En **Ajustes → Sonido → ReplayGain**, activa la normalización por pista o álbum para FLAC con etiquetas compatibles. La salida directa y AirPlay omiten este procesamiento.
- Prisma prepara la pista siguiente para una transición continua cuando ambas tienen el mismo formato de procesamiento y la misma ganancia. Cambios de frecuencia, salida o ganancia pueden introducir una pausa.
- Si la pista del NAS deja de estar accesible, Prisma muestra el estado de la conexión. Pulsa **Reanudar pista** cuando vuelva a estar disponible para continuar en la misma posición y con la misma cola.

### Fuentes, cola y migración

- Selecciona varias canciones con ⌘, Mayús o arrastrando sobre los títulos. **Acciones de selección** y el clic secundario en las canciones seleccionadas permiten enviarlas a la cola, crear o completar una playlist, exportar a M3U8 y editar etiquetas por lotes. Las pistas se añaden en el orden en que aparecen.
- En **Editar lista**, selecciona varias pistas con ⌘ o Mayús. Usa **Subir**, **Bajar** o arrástralas a otra posición. También puedes quitar el grupo con el botón o la tecla de borrar. Pulsa **Guardar** para aplicar los cambios.
- En **Canciones** o **Álbumes**, abre **Todas las fuentes** para mostrar el NAS, los archivos locales o una carpeta concreta. Con una carpeta elegida, **Buscar canciones nuevas aquí** limita el escaneo a esa ubicación.
- En **Calidad de audio**, elige el códec y la frecuencia de muestreo. Los dos criterios se combinan con la búsqueda y con los demás filtros. La búsqueda incluye el artista del álbum. El botón **Limpiar filtros** de la barra conserva la consulta escrita.
- Abre **Análisis de audio** desde la barra lateral o desde **Calidad de audio**. Puedes limitar el informe a una fuente y usar la búsqueda de la biblioteca. Pulsa un grupo para abrir las canciones correspondientes. **Datos de audio incompletos** reúne pistas sin formato o frecuencia registrados y pistas sin pérdida a las que les falta la profundidad de bits.
- Usa **Verificar archivos** para revisar las canciones de la fuente o el filtro activo. También está en **Acciones de selección**. **Rápida** decodifica muestras del inicio y del final. **Completa** lee el audio entero en silencio y consume más tiempo y tráfico si la biblioteca está en red. Puedes detener la lectura y guardar un informe de texto con los totales y hasta 500 incidencias. La comprobación lee los archivos y conserva sus etiquetas y los datos de la biblioteca.

### Escuchar sin conexión

Con el NAS conectado, elige **Guardar sin conexión** en el menú de una canción, en **Acciones de selección** o con el botón de descarga de un álbum. Prisma copia el archivo en su formato original. Las descargas terminadas aparecen en **Sin conexión**, desde donde puedes reproducirlas con el NAS apagado.

La sección muestra el espacio que ocupan las copias en el Mac y el progreso de las descargas. En **Administrar copias** puedes liberar espacio quitándolas. Se conservan los archivos del NAS y las referencias de la biblioteca. Si cambias un archivo en el NAS, puedes quitar su copia y volver a guardarla para actualizarla.
- Elige **Actualizar datos de audio** en el mismo panel para releer los datos técnicos del grupo. Los resultados se guardan en la biblioteca de Prisma. Los archivos, las etiquetas y los favoritos se conservan. Si detienes la lectura, Prisma guarda los resultados completados.
- Puedes abrir las canciones de una fuente desde **Ubicaciones**. Su menú contextual permite buscar música nueva y abrir su informe. En el informe puedes alternar entre una carpeta y el último escaneo general.
- En **Cola**, selecciona varias pistas de **A continuación** con ⌘ o Mayús. Arrástralas sobre una pista para colocarlas antes de ella o suéltalas al final. Los botones de flecha permiten moverlas con teclado. Puedes deshacer un cambio de orden o una eliminación, y guardar las próximas pistas como una lista.
- La duración junto al contador suma las próximas pistas. El botón de papelera quita solo las próximas canciones de la cola. Si tienes activados los avisos con Deshacer, puedes recuperar la cola desde el aviso.
- Abre **Sesiones guardadas** con el icono de marcador en la cola. Ponle nombre a la sesión actual para conservar la pista, su posición, el orden de la cola, el modo aleatorio y la repetición. **Cargar en pausa** sustituye la cola y espera a que pulses Reproducir. Si la pista guardada ya no figura en la biblioteca, Prisma prepara la primera que todavía figure.
- Para pasar tu biblioteca de Windows a Mac, exporta el JSON de Prisma en Windows y agrega tus carpetas de música en Mac. Luego abre **Ajustes → Biblioteca → Importar biblioteca de Prisma…** y revisa los favoritos, listas, correcciones y rutas reconocidas antes de confirmar. Prisma conserva las correcciones que ya hiciste en Mac y deja pendientes las rutas ambiguas o faltantes.

### Historial de escucha

Abre **Historial** en la barra lateral y elige los últimos 7 o 30 días. El gráfico y los rankings cuentan los inicios de reproducción. La búsqueda filtra por título, artista o álbum. Puedes volver a reproducir una canción que siga en tu biblioteca desde la lista de actividad.

Prisma guarda localmente hasta los 5.000 registros más recientes en `listening-history.json`. El menú del panel permite desactivar el registro o borrar el historial detallado. Los contadores de las pistas y **Escuchado recientemente** se conservan. El registro detallado empieza con 0.17.0 y se guarda por separado de la biblioteca SQLite.

Pulsa **Historial → Crear mezcla** para previsualizar hasta 10, 25 o 50 canciones. **Más escuchadas** ordena por reproducciones y **Artistas variados** los alterna dentro del periodo seleccionado. **Redescubrir** incluye canciones escuchadas hace al menos 30 días y da prioridad a los favoritos. Puedes añadir la mezcla a la cola, reproducirla según el ajuste de aleatorio o guardar una playlist con el orden de la vista previa.

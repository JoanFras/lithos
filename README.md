# JoanBlocks

Puzzle de gemas que caen, hecho con **Godot 4.7**. Encaja las piezas, completa líneas y aguanta la velocidad.

## Jugar

- **Windows:** en la pestaña *Releases* descarga `JoanBlocks.exe` y ábrelo (no necesita instalación).
- **Mac (Intel y Apple Silicon):** descarga `JoanBlocks-macOS.zip`, descomprímelo y arrastra `JoanBlocks.app` a Aplicaciones. Como la app no está notarizada por Apple, la primera vez macOS la bloquea: haz clic derecho sobre ella → *Abrir* → *Abrir*. Si dice que "está dañada", ejecuta en Terminal `xattr -cr /Applications/JoanBlocks.app` y vuelve a abrirla.
- **Desde el código:** abre esta carpeta con Godot 4.7 y pulsa F5.

## Qué tiene

- Rotación SRS con *wall kicks*, bolsa de 7 piezas, pieza fantasma, reserva y 5 piezas siguientes.
- Retardo de bloqueo de 500 ms (hasta 15 reinicios), DAS/ARR ajustados para juego competitivo.
- Puntuación por líneas (×nivel), combos con tono que sube, *back-to-back* (×1,5), bonus de tablero limpio, caída suave y rápida, 20 niveles de velocidad.
- Gemas con bisel, brillo especular y resplandor HDR; estela en la caída rápida, destello al asentar, pausa de impacto y vibración en los golpes grandes; marcador que sube rodando.
- **Ocho estilos** que cambian solos cada 40 s con fundido (`B` para pasar al siguiente, o fija uno en Ajustes). Cada uno cambia la escena animada del fondo, la canción, el sonido de ambiente, el material de los bloques (gema, papel, obsidiana, neón, laca, manga, nube, cristal o medusa), el efecto al completar línea (fundido, quemado, glitch, tajo de katana, tinta, nube, hiperespacio o burbuja), la paleta, las chispas, las motas que vuelan por la pantalla y el color de la interfaz:
  - **Lo-fi nocturno:** ventana con lluvia, ciudad con ventanas que se encienden, gato en el alféizar y planta.
  - **Dark fantasy:** castillo con velas, luna roja, niebla, árboles muertos y murciélagos.
  - **Synthwave:** sol a rayas, rejilla de neón que avanza, montañas y palmeras.
  - **Japón samurái:** Fuji, pagoda, torii, samurái con capa, cerezo y pétalos con campanillas de viento.
  - **Manga:** líneas de velocidad, tramas y viñetas entintadas con cigarras de fondo.
  - **Cielo de ballenas:** ballenas entre nubes, isla flotante con cascada, pájaros y cantos de ballena.
  - **Espacio profundo:** nebulosa, planeta con anillos y estrellas fugaces.
  - **Abismo marino:** medusas que laten, cáusticas y burbujas.
- **Postprocesado por estilo:** gradación de color, aberración cromática suave, grano de película, líneas de escaneo en synthwave y ondas de choque que deforman la pantalla al completar líneas.
- **Estela de la caída rápida propia de cada estilo:** humo, fuego, contornos de neón, tinta con pétalos, líneas de velocidad, nubes, cometa o burbujas.
- **Música real con licencia CC0** de OpenGameArt, una canción por estilo (lista en `music/CREDITS.md`).
- **Vida en pantalla:** el fondo se acelera con el nivel y se ilumina al completar líneas; un barrido de luz recorre la pila y salen destellos sobre las gemas; cuando la pila llega arriba la pantalla se tiñe de rojo, el pozo late y suena un corazón.
- **T-spins** con la regla de las tres esquinas (completos y mini), con sus puntos y su *back-to-back*.
- **22 logros**, 4 de ellos ocultos, con aviso al desbloquearlos y pantalla para verlos.
- **Resumen al terminar:** tiempo, piezas por segundo, combo máximo, cuádruples, T-spins y distancia a tu récord.
- **Mejores partidas:** las 10 mejores con fecha y estilo.
- **Ajustes** guardados en disco: volúmenes por separado; DAS y ARR; vibración del mando; estilo fijo o automático; pieza fantasma; número de piezas siguientes; modo daltónico con un símbolo en cada gema; reducir efectos; vibración de pantalla; pantalla completa; teclas reasignables; español o inglés.
- Icono propio y pantalla de marca al arrancar.
- Paneles de cristal esmerilado; los efectos y los sonidos de ambiente se sintetizan al arrancar.
- Mando compatible (cruceta, A/B para girar, gatillos para reservar, Start para pausa).
- Récord guardado en disco. Se pausa sola si cambias de ventana.

## Controles

| Tecla | Acción |
|---|---|
| ← → (o A D) | Mover |
| ↓ (o S) | Caída suave |
| ↑ / X (o W) | Girar |
| Z / Ctrl | Girar al revés |
| Espacio | Caída rápida |
| C / Shift | Reservar |
| P / Esc | Pausa |
| M | Sonido |
| B | Cambiar fondo |
| F11 | Pantalla completa |

## Compilar

Cada push a `main` genera `JoanBlocks.exe` y `JoanBlocks-macOS.zip` con GitHub Actions (artefacto descargable). Al subir una etiqueta `v*` se publica en *Releases*.

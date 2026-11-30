# Lithos

Puzzle de gemas que caen, hecho con **Godot 4.7**. Encaja las piezas, completa líneas y aguanta la velocidad.

## Jugar

- **Descargar:** en la pestaña *Releases* está `Lithos.exe` para Windows (no necesita instalación).
- **Desde el código:** abre esta carpeta con Godot 4.7 y pulsa F5.

## Qué tiene

- Rotación SRS con *wall kicks*, bolsa de 7 piezas, pieza fantasma, reserva y 5 piezas siguientes.
- Retardo de bloqueo de 500 ms (hasta 15 reinicios), DAS/ARR ajustados para juego competitivo.
- Puntuación por líneas (×nivel), combos con tono que sube, *back-to-back* (×1,5), bonus de tablero limpio, caída suave y rápida, 20 niveles de velocidad.
- Gemas con bisel, brillo especular y resplandor HDR; estela en la caída rápida, destello al asentar, pausa de impacto y vibración en los golpes grandes; marcador que sube rodando.
- **Cinco ambientes** que cambian solos cada 40 s con fundido (`B` para pasar al siguiente). Cada uno cambia el fondo, la paleta de gemas, las chispas, las motas que flotan por la pantalla, el color de la interfaz, la música y el sonido de fondo:
  - Nebulosa: polvo estelar y zumbido espacial.
  - Aurora boreal: nieve, gemas de hielo y viento.
  - Ocaso en mar abierto: brasas, tonos cálidos y olas.
  - Abismo marino: burbujas, gemas perladas y profundidad.
  - Ciudad bajo la lluvia: neón, lluvia y música lo-fi.
- **Vida en pantalla:** el fondo se acelera con el nivel y se ilumina al completar líneas; un barrido de luz recorre la pila y salen destellos sobre las gemas; cuando la pila llega arriba la pantalla se tiñe de rojo, el pozo late y suena un corazón.
- **16 logros** con aviso al desbloquearlos y pantalla para verlos (botón *Logros* en el menú).
- **Ajustes** guardados en disco: volumen de música, efectos y ambiente; DAS y ARR; ambiente fijo o automático; vibración de pantalla; pantalla completa; y teclas reasignables.
- Paneles de cristal esmerilado; todo el sonido se sintetiza al arrancar.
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

Cada push a `main` genera `Lithos.exe` con GitHub Actions (artefacto descargable). Al subir una etiqueta `v*` se publica en *Releases*.

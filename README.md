# Lithos

Puzzle de gemas que caen, hecho con **Godot 4.7**. Encaja las piezas, completa líneas y aguanta la velocidad.

## Jugar

- **Descargar:** en la pestaña *Releases* está `Lithos.exe` para Windows (no necesita instalación).
- **Desde el código:** abre esta carpeta con Godot 4.7 y pulsa F5.

## Qué tiene

- Rotación SRS con *wall kicks*, bolsa de 7 piezas, pieza fantasma, reserva y 5 piezas siguientes.
- Retardo de bloqueo de 500 ms (hasta 15 reinicios), DAS/ARR ajustados para juego competitivo.
- Puntuación por líneas (×nivel), combos, caída suave y rápida, 20 niveles de velocidad.
- Gemas con bisel, brillo especular y resplandor HDR; partículas al limpiar líneas; vibración de pantalla.
- **Cinco fondos vivos generados por shader** que cambian solos cada 40 s con fundido: nebulosa, aurora boreal, ocaso en el mar, abismo marino y ciudad bajo la lluvia (`B` para cambiar).
- Paneles de cristal esmerilado, música ambiental y efectos de sonido sintetizados.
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

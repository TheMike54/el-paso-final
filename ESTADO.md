# Estado (se sobrescribe; ver `CLAUDE.md`)

## Ahora (30-nov-2026)

- `main` en `f0b5de3`: arte y música de Las Raíces (#67, #68, #69, #74, #75) y el PR #76 (#70 y #71).
- PR #77, rama `feature/contenido-arte-raices`: arte de las salas y enemigos de Las Raíces (#53), pizarrones de puerta y
  banco (#72, #73) y la utilidad de las pruebas. Espera revisión.
- Sprint 4 (23 al 29-nov): #44 a #58 y #60 a #63 en el tablero. Ian #44 a #47, Vic #48 a #52 y #60, Miguel (lo hace Claude) #53 a #58 y #61 a #63.
- Workflow `Release` sin corridas (`release-play`, #61); el entorno `play` (fase B) y subir por la API esperan.
- Google Play: prueba cerrada Alpha desde el 2-nov-2026 (`versionCode` 1, `1e2c94c`); el update (#16) espera; índice: #17.

## Decidido
- Las cerradas están en `docs/manual/decisiones.md` y en los planes cerrados; una nueva va aquí y al cerrarse pasa allá.
- 30-nov: cerrar lo que se pueda en la rama del #77. «quiero cerrar todos los pendientes que tengamos y que sean, o sea, que sea posible cerrarlos ahorita»,
  «antes de cerrar el número 77. Ahí vamos a hacer los commits de todo». Detalle: plan `contenido-arte-raices`.

## Pruebas manuales pendientes
- Hechas: `enemigo-cucaracha-telefono` (S21, 13-nov) y `enemigo-hongo-escupidor-telefono` (S20, 15-nov), video en #34 y #35.
- Las Raíces con su arte: recorrer las ocho salas en el teléfono (cómo se ve, pizarrones de puerta y banco) y FPS en S50 y S20 (#29).
- Falta ver el arranque sin logo en el S50 (`arranque-sin-logo`) y, en el S50, el equipo y la dirección de privacidad
  sin navegador (`creditos-privacidad`).
- S21: Menús en gis y La Celda en alto (`menus-gis-telefono`, `sala-celda-1-telefono`). Claude, con el S21
  conectado: `video-reproductor` y `recursos-memoria-android`.
- Dormir en los bancos de `raices_3` y `raices_7` (`docs/pruebas.md`, «Banco de Las Raíces»). #71: mover el tamaño en un teléfono. Oír «Música de Las Raíces».
- Menús de pausa (plan cerrado `nucleo-menus-pausa`): flechas del marco, letra de Amuletos, cupos de la mochila, símbolos
  del Inventario y botón de vista del mapa. Las Raíces: «primera mitad», «segunda mitad», tienda, Polilla, zona
  oculta de `raices_4` y «Pantalla de cierre» (con el dedo y el control). «Pizarrones de La Celda».
- Con control (Ian, Vic): touchpad, íconos, tienda, estaciones, `aviso-accion-telefono`, Puerta C y cerrar menús con B.
- Claude: `medicion-rendimiento` y `hook-al-compactar-decisiones` (tras /compact, citar una decisión de un plan activo).
  `mutar-local` sigue en false: su comprobación nombra `nucleo/sala_equipo`, que no cubre
  `entregar()` (con `nucleo/estado_sala` da MATADA); cambiar el texto lo decide Miguel (#58). Firma: `paquete-publicacion`, `menu-desarrollo`, `recursos-medicion-publicacion`.

## Planes activos
- `herramientas-publicar-play`: falta la corrida verde de `Release` (#61) y la fase B; las dos las lanza la persona.
- `contenido-arte-raices`: falta verlo en el teléfono y los FPS (#29).

## Siguiente
- Medición de base (auditoría de nov-2026, pendiente 11): preguntas de si el APK ya está instalado. Meta: 0. Al 15-nov:
  2 instalaciones con `instalar-apk.ps1` (S21 el 13-nov, S20 el 15-nov), cada una con su línea `INSTALADO`, y 0 preguntas.

## Conocido, sin arreglar

- Guiones que fallaron alguna vez sin causa hallada (#56): no se reproducen (100 de 100 cada uno, 30-nov-2026). Si vuelven a
  fallar, el log queda en `.godot/guiones-fallidos/`: `docs/errores/2026-11-22-guiones-intermitentes.md`.

## Decisiones abiertas (la persona)

- Notas de versión con Las Raíces (texto público). Dos filas de `contenido/CLAUDE.md`, el material de la `Silla` y los dos colgantes del frente de `celda_1`, los acentos de
  tres comprobaciones de `funciones.json` y el texto de `mutar-local`.

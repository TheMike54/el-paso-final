ACTIVO (aprobado por la persona el 30-nov-2026)

# Arte de Las Raíces en las salas, puertas y bancos que se entienden solos (#53, #72, #73)

## Alcance
1. #53, capas y piezas: en `raices_1` a `raices_8`, las capas de fondo del kit (profundo, lejana, media, frente), el
   suelo, y el arte de las piezas con colisión (vaivén, techos rompibles, espinas, tienda, pizarrones). No cambia
   ninguna forma de colisión.
2. #53, enemigos: Polilla, Hongo escupidor y Cucaracha con sus animaciones atadas a los estados de su script. La
   caminata de la Cucaracha no existe (issue #44): mientras llega, camina con el cuadro de `recuperarse`.
3. #72: el pizarrón que ya enseña acciones muestra «arriba» en la primera puerta de pared; después queda solo el
   triángulo de `Interactuable`.
4. #73: un pizarrón junto al primer banco enseña a descansar, una vez por partida; los demás bancos siguen sin aviso.
5. #29: APK de desarrollo para medir en el S50 y el S20.

No entra: la caminata de la Cucaracha, el muro rompible y `suelo_raices` (salieron de #75).

## Cómo se comprueba
- `validar.ps1` en `fallos=0`, presupuesto por sala, `correr-guiones.ps1` en `MALOS=0`.
- Capturas de cada sala en 1280x720, 1920x1080 y 2560x1440.
- El aspecto y la sensación en el teléfono los confirma la persona.

## Decidido
- 30-nov-2026: hacer #70, #71, #53, #72, #73 y #29 de seguido y en ese orden. «seguimos ese orden, como vez si ponemos
  tod en un solo pr, y realizalo de seguido en ese orden pero seguido»
- 30-nov-2026: dos PR, A con #70 y #71 y B con #53, #72 y #73. «sale vamos con dos y adelante»
- 30-nov-2026: la tanda sigue en modo bypass (el aviso iba en la primera línea). «sale vamos con dos y adelante»
- 30-nov-2026, #53: la Cucaracha usa el cuadro de `recuperarse` como cuadro fijo de caminar. «sale vamos con dos y adelante»
- 30-nov-2026, #72: pizarrón en la primera puerta, sin cambiar las puertas. «respecto a las deciciones tomo tus recomendaciones»
- 30-nov-2026, #73: pizarrón en el primer banco, sin encender el triángulo. «respecto a las deciciones tomo tus recomendaciones»
- 30-nov-2026, hallazgo en #72: `celda_1` ya tenía el pizarrón «Entrar» desde el 2-nov (`182e1cb`), en la versión probada;
  la propuesta se hizo sin saberlo. Su zona llega a x 4260 y la puerta está en 4300. Decide Claude: la zona llega a la
  puerta. El modo `SIEMPRE` no se toca (lo pidió la persona el 26-oct para La Celda); si se va al usarla queda abierto.
- 30-nov-2026, sigue como tanda autónoma; al final, auditar la documentación y entregar el reporte con lo hecho y las
  decisiones. «sale te dejo en tanda autonoma, al finalizar todo, quiero q audites la documentacion y revises si esta al
  dia, y me entragas en  reporte final con todo lo q realizaste y si tomaste desisciones con el por q»
- 30-nov-2026, #73, decide Claude: el primer banco de la partida es el de `celda_1`.
- 30-nov-2026, #53, decide Claude: golpe y muerte de los enemigos en `contenido/enemigos/dibujo_enemigo.gd` (son tres
  casos; `nucleo/` no se toca); la muerte es un dibujo suelto porque el Enemigo se libera al morir. `cucaracha_aviso` queda
  sin usar: en ese estado la Cucaracha es invisible.
- 30-nov-2026, #53, decide Claude, cada una por lo que se vio en las capturas:
  - paredes, techos y bloques en tierra lisa con la tira `suelo` encima: el kit no trae piezas de pared ni de techo;
  - el objeto del impulso de `raices_7` sigue como cuadro celeste y la salida de `raices_8` es una luz: no hay arte de ellos;
  - repisa de `raices_5` con `plataforma_vaiven.png`: la pieza con su forma más parecida del kit;
  - hongos con luz (`hongos_luz`) en orillas y huecos: sin ellos no se leía el borde; su brillo va detrás del jugador;
  - pizarrón de raíces a 1,5 veces: a su tamaño la nota más larga se salía del marco;
  - `FondoOculto` tras las dos repisas ocultas: al romper el techo se veía el bosque dentro de la tierra;
  - `Piso` bajo la capa media: en las salas altas se abría una franja al subir la cámara;
  - salas de prueba en caja gris: sus guiones miden la lógica sin arte. Ninguna colisión cambió.
- 30-nov-2026, auditoría de la documentación (dos lecturas y su refutación: 28 candidatos, 27 ciertos), decide Claude: se
  corrige lo que el código contradice; las salas dejan de cambiar hijos de piezas (`pasillo_derecha`, `medio_tira` y
  `medio_piso`), porque lo prohíbe `docs/arte-y-rendimiento.md`. Quedan para la persona: las dos filas de
  `contenido/CLAUDE.md`, las notas de versión (decían que La Celda tiene enemigos), los acentos de tres comprobaciones de
  `funciones.json`, el material de la `Silla` de `celda_1` y sus dos colgantes del frente (cambian un hijo, de antes).
- 30-nov-2026, revisión del subagente `revisor`: colisiones, puertas e ids sin cambio; se corrigen el pizarrón de `raices_7`
  (salía de la orilla y tapaba el banco), las líneas en la orilla de las sombras, la sombra de los fosos (del ancho del
  hueco), las espinas (sin luz, encendidas), el frente de `raices_1` y `raices_6` y la comprobación de las rutas. Las capturas
  de 2560x1440 salen de 2560x1421: la ventana no cabe en el monitor, así que esa medida no quedó comprobada.
- 30-nov-2026, #73, límite que se deja: `AvisoAccion` da por hecho «Descansa aquí» al pulsar `interactuar` en la sala aunque
  no sea en el banco (es su contrato); cambiarlo tocaría `nucleo/`.
- 30-nov-2026: `AvisoDescansar` con `tamano` de 640 para cubrir los dos lados del banco; la zona por omisión alcanza el lado
  por el que llega el guion, así que quitarla no lo hace fallar.
- 30-nov-2026, #72: el pizarrón «Entrar» se queda como está (modo `SIEMPRE`). «¿entrar desaparece después de usarlo? ¿Se queda
  como está? Yo digo que se quede como está.»
- 30-nov-2026, misma respuesta: cerrar lo que se pueda cerrar ahora, en esta rama y antes de fusionar #77. «quiero cerrar
  todos los pendientes que tengamos y que sean, o sea, que sea posible cerrarlos ahorita», «antes de cerrar el número 77.
  Ahí vamos a hacer los commits de todo»
- 30-nov-2026, misma respuesta: ejecutar y cerrar `herramientas-publicar-play` y `herramientas-utilidad-pruebas`. «Hay que
  cerrar los planes abiertos, que es el herramientas publicar play y el herramientas utilidad pruebas»
- 30-nov-2026, misma respuesta: usar el teléfono conectado (S50), workflows y tanda autónoma, y al final revisar la
  documentación. «El teléfono ya lo tienes conectado por si lo quieres usar», «te dejo en tanda autónoma», «lanza workflows»
- 30-nov-2026: el plan sigue activo hasta verlo en el teléfono y medir los FPS (#29): el S50 estuvo conectado hasta las 12:30 con 1 a
  19 % de batería, sin medir, y a las 16:53 ya no aparecía en adb.
- 30-nov-2026, decide Claude: las notas de versión dejan de decir que La Celda tiene enemigos (no los tiene). Anunciar Las
  Raíces en ellas es texto público y espera a la persona.

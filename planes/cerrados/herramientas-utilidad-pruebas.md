CERRADO (30-nov-2026; del paso 13 de `planes/cerrados/nucleo-auditoria-codigo.md`)

# Utilidad de las pruebas

Comprobar que las pruebas atrapan fallos reales y quitar las que no. Nada de esto cambia lo que ve el jugador, por eso no
frena la publicación.

## Pasos

1. Mutaciones: en una copia del proyecto, unas 60 roturas del núcleo; se anota qué prueba atrapa cada una. Se borran las
   pruebas que no atrapan nada ni cubren lógica que pueda romperse, y se agregan las que falten. Con los créditos de la API
   hace falta el trabajo commiteado (solo ven lo commiteado); también lo puede hacer Sol en un worktree.
2. H17 a H19: partir los `_ready` largos. Medidos el 1-nov: `prueba_menu_configuracion` 447 líneas, `prueba_guardado` 259,
   `prueba_tactil` 235, `prueba_piezas_sala` 204, `prueba_icono_boton` 193.
3. Guion `doble_salto_recupera`: hoy solo el pogo detecta que `_recuperar_aire` deje de devolver el doble salto. Antes, ver
   si `habilidad_doble_salto` ya lo cubre.
4. Ver si `nucleo/sala_puerta_b_pared` es intermitente: no terminó una vez antes de `--quit-after` (18-oct) y sigue en
   «Conocido» de `ESTADO.md`, junto con `habilidad_caida_en_picada_desde_suelo`.
5. Un caso que cambie el dispositivo con el árbol pausado y compruebe que el `IconoBoton` de un menú se pone al día.
6. `MenuTienda`, `MenuEstaciones` y `CobroEstacion` liberados sin `cerrar()` quedan en `paused` y el HUD en ALWAYS. Hoy nada
   lo dispara; una salida en `_exit_tree` lo cerraría. Es código del juego: lleva su guion.
7. El borrado de `Partida.RUTA_PRUEBAS` (`user://prueba_partida.json`) en cada corrida: lo hace `_restaurar_partida` en las once
   pruebas que llaman a `_aislar_partida()` sin ruta. Ver si hace falta en todas.

Cada fallo de una prueba durante el trabajo se anota en este plan.

## Decidido

- 30-nov-2026: se ejecuta y se cierra. «Hay que cerrar los planes abiertos, que es el herramientas publicar play y el
  herramientas utilidad pruebas».
- 30-nov-2026, sigue en el modo bypass ya confirmado en la misma sesión («sale vamos con dos y adelante»); la orden nueva
  es «te dejo en tanda autónoma, ya sabes». Decide Claude.
- 30-nov-2026 12:14: todo en pausa a las 12:30. «12:30 l;e pones pausa a todo».
- Las mutaciones se corren en copias fuera del repo con `APPDATA` y `.godot` propios, para poder correr en paralelo; los
  casos nuevos se confirman con `mutar.ps1` sobre el repo. Decide Claude.
- No se borra ninguna prueba: que 60 roturas no maten un caso no demuestra que el caso no sirva. Decide Claude.

## Avance (30-nov-2026)

| Paso | Estado |
|---|---|
| 1 | Hecho: 60 medidas, tabla abajo |
| 2 | Hecho: los cinco `_ready` miden entre 25 y 60 líneas, con los mismos casos |
| 3 | Hecho: `habilidad_doble_salto` no lo cubría; `nucleo/doble_salto_recupera` muere con M01 (`MATADA`) |
| 4 | Hecho: no se reprodujo. 100 de 100 cada guion con 9 corridas a la vez, y sin fallos suyos en 19 baterías completas; en «Conocido» de `ESTADO.md` queda la nota de que no se reproducen, y el detalle en `docs/errores/2026-11-22-guiones-intermitentes.md` (#56, abierto) |
| 5 | Hecho: `nucleo/icono_boton`, 72 casos; `PROCESS_MODE_PAUSABLE` en `UltimaEntrada` lo hace fallar (`MATADA`) |
| 6 | Hecho: `ModalPausa._exit_tree`; sin él falla `nucleo/tienda` (`MATADA`). `docs/errores/2026-11-30-modal-liberado-en-pausa.md` |
| 7 | Hecho: `_aislar_partida()` sin ruta usa `user://prueba_aislada.json` y no toca la partida de la zona de pruebas |

Comprobado: `validar.ps1` dio `fallos=0` a las 12:17 y `correr-guiones.ps1`, `total=244 OK=244 MALOS=0` a las 12:29, con
`docs/pruebas.md` ya al día. Pausado a las 12:30 y retomado a las 16:53 («continua»).

## Mutaciones

| Guion que la detecta | Mutaciones |
|---|---|
| Ya la detectaba | M01, M02 (con el caso del paso 3 o 6) · M04 `jugador_curar` · M05 `jugador_curar_soltar` · M06 `efectos_amuletos` · M07 `efectos_amuletos` o `efectos_utiles` · M08 `jugador_pogo` · M09 `habilidad_salto_en_pared_despegue` · M10 `parry_ventana` · M13 `mapa_cuentas` · M14 `guardado` · M15, M16, M51 `ranuras` · M18 `enemigo_base` · M21, M39, M53, M60 `plataformas` (M39 o `lo_perdido`) · M22, M23, M34 `muro_rompible` · M24 `sala_jefe` · M25 `dialogo_no` · M26 `npc` o `dialogo` · M27 `reto` · M28, M29, M59 `tienda` · M30 `banco` · M31 `cambio_de_sala` · M32 `estaciones` · M33 `lo_perdido` · M35, M36, M37 `estado_sala` · M38 `combate_chico_cuentas` · M40 `jugador_reaparecer` · M42 `zona_camara` · M43 `transicion` · M46 `sonido` · M48, M49 `guardado` · M52 `amuletos` · M55 `aviso_accion` · M56 `video` · M57 `menu_configuracion` · M58 `efectos_utiles` |
| No la detectaba nada; caso nuevo (`MATADA` con `mutar.ps1`) | M11 `impulso_uno_en_el_aire` · M12 `lo_perdido` · M17 `enemigos_moviles` · M19, M20 `enemigo_enganches` · M41 `zona_camara` · M44, M45 `marco` · M47, M54 `musica` · M50 `controles_tactiles` |
| Equivalente | M03: `IconoBoton` se refresca también con `NOTIFICATION_THEME_CHANGED` al entrar al árbol |

Qué rompe cada una: M04 curar no devuelve vida · M05 soltar curar no devuelve Inspiración · M06 amuleto de invulnerabilidad ·
M07 suela · M08 pogo en pinchos · M09 salto de pared al revés · M10 parry sin invulnerabilidad · M11 impulsos sin límite en el
aire · M12 lo perdido donde se murió · M13 el banco mapea sin mapa · M14 útiles al cargar · M15 respaldo de una partida
dañada · M16 respaldo que no escribe · M17 enemigo fuera de la sala · M18 enemigos que reaparecen · M19 ven al jugador
muerto · M20 ataque que no se retira · M21 punto seguro bajo un aplastador · M22 bola y muros · M23 portón cerrado al volver ·
M24 arena sin cerrar · M25 cancelar el diálogo cuenta · M26 etapa del NPC · M27 reto a medias · M28 compra repetida · M29
atrás en la compra · M30 sala del banco · M31 cruzar la puerta al revés · M32 estación gratis · M33 meta justa de la mochila ·
M34 muro por el lado cerrado · M35 suelo frágil · M36 recogibles repetidos · M37 recompensa justa · M38 congelado corto · M39
punto seguro móvil · M40 reaparecer sin vidas · M41 temblor apagado · M42 zona de cámara · M43 morir en un viaje · M44 pausa
sobre otra pantalla · M45 salir sin guardar · M46 efecto repetido · M47 volumen al salir del panel · M48 volúmenes cruzados ·
M49 vibración apagada · M50 dos dedos en un botón · M51 continuar sin respaldo · M52 equipar de pie · M53 aplastador de
lejos · M54 región en el mismo tick · M55 aviso repetido · M56 temporizador del video · M57 botón doble · M58 monedas · M59
fila apagada · M60 plataforma delgada. M01, M02 y M03 son los pasos 3, 6 y 5.

## Comprobación

`validar.ps1` con `fallos=0`, `correr-guiones.ps1` con `MALOS=0` y la tabla de mutaciones en este plan.

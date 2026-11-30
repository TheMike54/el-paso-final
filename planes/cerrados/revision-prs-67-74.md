CERRADO (30-nov-2026: #67, #68, #69, #74 y #75 fusionados; oír el volumen queda en `docs/pruebas.md`, «Música de Las Raíces»)

# Revisión de los PR #67, #68, #69, #74 y #75 antes de fusionarlos

Auditoría de solo lectura de los cuatro PR abiertos el 27-nov-2026 (integración de las cuatro ramas sin commit:
`OK  VALIDACION archivos=456 fallos=0`, `RESUMEN total=241 OK=241 MALOS=0`; revisión del subagente `revisor`). Ningún
PR trae código duplicado, muerto ni archivos de más; los arreglos son documentación, un guion y textos de PR. Se hacen
en la rama de cada PR. Orden de fusión: #67, #68, #69, #74, #75 (los
arreglos de #75 son imágenes).

## Alcance
1. #68 (`feature/contenido-capas-raices`): solo el texto del PR (salida de `validar.ps1`, campos de la plantilla,
   imagen `montaje_raices_4` repetida, título `feat:` en vez de `design:`).
2. #69 (`feature/contenido-musica-cierre`): el validador revisa que el `TEMA` de la pantalla de cierre se repite
   (`herramientas/validar.gd`, `docs/validador.md`); «pantalla de cierre» en la lista de `FUNDIDO_CORTO`
   (`nucleo/musica.gd`, `docs/audio.md`).
3. #74 (`feat/musica-raices`):
   - guion `contenido/raices_8_puertas`: el tema de Las Raíces suena y no vuelve a empezar al cruzar la puerta, a -10 dB;
   - su entrada en `contenido/funciones.json`;
   - `docs/uso-de-ia.md`, fila «Música»: vuelve «con un script escrito con Claude Code» al tema del menú y junta los
     temas de cierre y de Las Raíces;
   - `docs/manual/continuar.md` y `docs/guias/sonido-y-musica.md` (ya hay más temas que el del menú y no se guardan en
     `nucleo/sonidos/`); mención del tema en `docs/sala.md` y `docs/manual/recorrido.md`; prueba manual en
     `docs/pruebas.md`;
   - el texto del PR nombra la herramienta de IA.
4. Conflictos esperados al fusionar #74 después de #69: la fila «Música» de `docs/uso-de-ia.md` (queda la de #74) y
   el final de `contenido/funciones.json` (quedan las dos entradas).
5. #75 (`design/arte-raices-enemigos-piezas`, agregado el 29-nov): reducir los PNG al tamaño del juego, igualar la
   escala entre cuadros y recortar; `cucaracha_caminar` no se aprueba (el cuerpo sube y baja y las patas no caminan) y
   se pide otra vez; salen el muro rompible y `suelo_raices` de Las Raíces; `docs/uso-de-ia.md` y el texto del PR, con
   los tamaños finales.

## Pendiente de la persona
- Volumen de Las Raíces (`volumen_musica_db = -10.0`, unos 12 dB por debajo del menú): se decide oyéndolo en el
  teléfono con un APK de desarrollo de `main` (#74 ya está fusionado).

## Decidido
- 27-nov-2026: auditar los PR antes de fusionarlos, arreglos en la rama de cada PR, el volumen de #74 se decide de
  oído y las imágenes de #68 entran ya como kit. «adelante  y lo de las desisiones tomo lo recomendado»
- 28-nov-2026: hacer todos los arreglos, obligatorios y opcionales. «adelante con obligatorios y opcionales»
- 29-nov-2026: auditar los PR pendientes (#74 y #75) antes de fusionarlos. «adelante adita los pr q tenemos pendioentes
  ya para fucionarlos»
- 29-nov-2026: en #75, lo que se arregla cortando o escalando se arregla; lo que hay que volver a generar no se aprueba
  y se pide otra vez. «respecto a las imagenes si lo podemos solucionar facil osea tu cortandfo o algo asi, resuelvelo,
  sino y se necesita regenerar no se prueba y se pide q se haga otravez»
- 29-nov-2026: en #74 se agrega la comprobación del volumen (-10 dB); oírlo en el teléfono queda para después. «lo de
  la musica anadelo y despues loporbare»
- 29-nov-2026: #75 se fusiona sin la caminata de la Cucaracha, que llega en otro PR. «ya quedo el primero y tomo tus rtecomendaciones del #75»
- 29-nov-2026: el muro rompible (entero y roto) sale de #75: ninguna sala tiene muro contra qué medirlo. «ya quedo el primero y tomo tus rtecomendaciones del #75»
- 29-nov-2026: `suelo_raices` de Las Raíces sale de #75: repite el piso de `suelo.png`. «ya quedo el primero y tomo tus rtecomendaciones del #75»

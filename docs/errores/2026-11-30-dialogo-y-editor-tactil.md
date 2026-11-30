# Opciones largas fuera de la pantalla (#70) y deslizador de tamaño que no se movía (#71, por confirmar)

## Opciones largas (#70)

**Síntoma.** En la caja de preguntas de «Lo perdido», una respuesta larga empujaba la tercera opción fuera del borde
derecho (Galaxy S25 Ultra, `dev-2026-11-23`).

**Causa.** Cada opción era un botón con ancho mínimo fijo y sin partir su texto, en un `HBoxContainer`: la fila crecía
con el texto y pasaba del ancho de la caja.

**Arreglo.** `CajaDialogo._medir_opciones` da a cada opción su parte de la fila como máximo, parte el texto en renglones
y hace crecer la fila hacia arriba.

**Qué lo cubre.** `herramientas/guiones/nucleo/dialogo.guion`: todas las preguntas de la mochila en 960×720, 1280×720 y
1280×590.

## Deslizador de tamaño (#71)

**Síntoma.** En el editor de botones táctiles, el deslizador de tamaño no se movía (Galaxy S25 Ultra y Galaxy Tab S9 FE).

**Causa.** No confirmada en el teléfono. Con un botón elegido, en la PC el deslizador se mueve con el ratón y con toques
simulados. La captura del issue lo muestra sin ningún botón elegido, estado en que estaba apagado, pero sus pasos dicen que
se tocó un botón antes: eso no explica el fallo por sí solo. Además medía 48 px de alto, menos que `Tema.ALTO_TOQUE`, y
quedaba a 16 px del borde de arriba, donde el sistema puede quedarse con el arrastre (no comprobado).

**Arreglo.** Siempre hay un botón seleccionado (al abrir, Saltar); los dos deslizadores usan la barra ancha de los menús
y la barra baja a 48 px del borde. Los deslizadores van en una fila para que la barra no tape el centro de la pantalla.

**Qué lo cubre.** `herramientas/guiones/nucleo/controles_configurables.guion`; en el teléfono, «Botones configurables» de
`docs/pruebas.md`, pendiente.

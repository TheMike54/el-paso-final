# Un menú liberado sin cerrarse dejaba el juego detenido

- **Síntoma:** si `MenuTienda`, `MenuEstaciones` o `CobroEstacion` se liberaban sin pasar por `cerrar()` (con su sala o
  con quien los abrió), el árbol quedaba en pausa, el `Hud` seguía en el modo de la tienda y la `Tienda` o la `Estacion`
  guardaban el menú ya liberado. No se vio en el juego: hoy nada lo dispara; lo anotó
  `planes/cerrados/herramientas-utilidad-pruebas.md`.
- **Causa:** solo `ModalPausa.cerrar()` quitaba la pausa y avisaba del cierre; salir del árbol no hacía nada.
- **Arreglo:** `nucleo/modal_pausa.gd`, `_exit_tree` llama a `_terminar()`, que quita la pausa, avisa y emite `cerrado` una
  sola vez, también si ya lo hizo `cerrar()`.
- **Lo cubre:** `nucleo/tienda` («liberado sin cerrar, el menu quita la pausa, suelta el HUD y la tienda vuelve a
  abrirse») y `nucleo/estaciones` (el menú y el cobro liberados sin cerrar). Quitar la pausa de `_terminar()` los hace fallar
  (`MATADA`).

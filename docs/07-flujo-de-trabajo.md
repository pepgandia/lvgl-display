# 07 · Flujo de trabajo: validar, compilar, flashear y depurar

## Objetivo

Aprender el ciclo de desarrollo completo con el ESPHome Device Builder y cómo
se resolvieron los problemas reales de este proyecto.

## El ciclo

```
editar YAML ─► Validate ─► Install (OTA) ─► observar logs ─► iterar
                  │              │
             errores de     compilación C++
             configuración  (minutos) + subida
             (segundos)     por WiFi + reinicio
```

1. **Editar**: el YAML del dispositivo, en el Builder o en este repositorio.
2. **Validate**: comprueba sintaxis y esquema en segundos, *sin compilar*.
   Es gratis: úsalo tras cada cambio.
3. **Install → Wirelessly**: compila el firmware (C++ generado + ESP-IDF) y lo
   sube por OTA. El dispositivo reinicia con la versión nueva.
4. **Logs**: el Builder muestra el log en vivo por red — imprescindible para
   depurar (`ESP_LOGI` en las lambdas aparece aquí).

## Tiempos de compilación: la caché importa

La primera compilación de este proyecto (salto de ESPHome 2025.12 a 2026.7)
reconstruyó **todo ESP-IDF: ~1800 ficheros, decenas de minutos**. La segunda,
con la caché caliente, tardó una fracción: solo recompiló lo que cambió.

**Lección**: no borres el directorio de build sin motivo, y agrupa los cambios
para no pagar compilaciones de más.

## Caso real 1: cambio de sintaxis entre versiones

Al validar con ESPHome 2026.7 una configuración escrita para 2025.12:

```
'tick_style' can't be applied if the enclosing scale has no 'ticks' configured.
```

Los `meter` declaraban `tick_style` (el degradado de color) en la escala de la
aguja, que no tiene `ticks`. La corrección fue moverlo a la escala que sí los
tiene — que era además la intención visual original.

**Lección**: al actualizar el framework, ejecuta *Validate* antes de nada y lee
el mensaje de error completo: ESPHome señala el punto exacto del YAML.

## Caso real 2: opción inexistente

```
[pad_row] is an invalid option for [pages]. Did you mean [pad_top]?
```

`pad_row`/`pad_column` (espaciado entre elementos flex) no son válidos a nivel
de página. Se eliminaron y se ajustaron los anchos de las tarjetas para encajar
con el espaciado por defecto del tema. El validador sugiere alternativas —
léelas, suelen acertar la intención.

## Verificación tras flashear

No basta con «ha terminado sin errores». Comprobaciones de este proyecto:

- El dispositivo vuelve a estado **online** en el Builder.
- La **versión desplegada** coincide con la del Builder (2026.7.4).
- El **hash de configuración** desplegado coincide con el esperado
  (`deployed_config_hash == expected_config_hash`) — garantiza que lo que corre
  es exactamente lo que hay escrito.
- Prueba funcional en pantalla: navegación, un toggle, el teclado PIN.

## Seguridad operativa

- **Safe mode**: si el firmware nuevo falla al arrancar, ESPHome entra en un
  modo mínimo (WiFi + OTA) que permite reflashear. Es la razón por la que
  actualizar por OTA un panel en la pared es razonablemente seguro.
- **Historial de versiones**: el Builder guarda cada versión del YAML; se puede
  restaurar cualquiera.
- **Secretos**: `secrets.yaml` (credenciales WiFi) queda fuera del repositorio.
  La clave API y la contraseña OTA van en el YAML: repositorio privado.

## Publicar el proyecto en Gitea

```bash
git init
git add .
git commit -m "Panel LVGL waveshare-touch: Aires + Casa + Seguridad con PIN"
git remote add origin ssh://git@TU_GITEA/usuario/lvgl-display.git
git push -u origin main
```

El `.gitignore` del repositorio excluye secretos y artefactos de compilación.

## Ejercicio final del curso

Partiendo de este repositorio: añade un sensor nuevo de tu instalación a la
página Casa, pasa *Validate*, instala por OTA, verifica el hash desplegado y
documenta el cambio en un commit con mensaje descriptivo. Ese ciclo completo
—editar, validar, desplegar, verificar, versionar— es el flujo de trabajo
profesional con microcontroladores.

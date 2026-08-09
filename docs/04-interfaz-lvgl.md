# 04 · La interfaz con LVGL

## Objetivo

Construir una interfaz táctil multipágina: páginas, layouts flexibles,
widgets, tema visual y tipografías.

## Estructura general

```yaml
lvgl:
  displays: [my_display]
  touchscreens: [my_touch]
  theme: ...          # estilos por defecto de cada tipo de widget
  pages:              # cada página es una "pantalla" completa
    - id: main_page        # Aires
    - id: casa_page        # Estado de la casa
    - id: seguridad_page   # Armado/desarmado con PIN
```

Se navega con la acción `lvgl.page.show: <id>` desde cualquier botón. Las tres
páginas comparten el mismo patrón de cabecera (reloj + fecha + botones de
navegación), lo que da coherencia y hace que el usuario nunca se pierda.

## Layouts: flex en vez de coordenadas

Colocar widgets con `x`/`y` absolutos se rompe en cuanto cambias un tamaño.
LVGL ofrece **flexbox** (como CSS):

```yaml
- id: casa_page
  layout:
    type: flex
    flex_flow: row_wrap    # en fila, saltando de línea al llenarse
  pad_all: 5
  widgets:
    - obj: { width: 100%, height: 62 }   # cabecera: ocupa toda la fila
    - obj: { width: 186, height: 100 }   # tarjeta 1 ┐
    - obj: { width: 186, height: 100 }   # tarjeta 2 ├─ 4 por fila
    ...
```

Con 790 px útiles (800 − 2×5 de padding), cuatro tarjetas de 186 px + los
huecos entre ellas encajan por fila. **Lección**: dimensiona los hijos para que
el layout haga el trabajo; no posiciones a mano.

En la página de Aires cada tarjeta es un `obj` contenedor con su propio layout
`flex_flow: column`, apilando termómetro y botón — un layout dentro de otro.

## Widgets usados

| Widget | Uso en el proyecto |
|---|---|
| `obj` | Contenedores y tarjetas de estado (color de fondo = estado) |
| `label` | Textos: títulos, valores, reloj |
| `button` (+`checkable`) | Controles on/off con estado visual propio |
| `meter` | Termómetros de aguja de los aires |

El `meter` merece parada: se compone de **escalas** superpuestas. Una escala
invisible de −100 a 400 mueve la aguja (los valores llegan multiplicados ×10
para ganar resolución con enteros), y otra de −10 a 40 dibuja los ticks y las
etiquetas visibles, con un degradado azul→rojo:

```yaml
scales:
  - range_from: -100        # escala de la aguja
    range_to: 400
    indicators:
      - line: { id: temperature_needle1, color: 0xFF0000 }
  - range_from: -10         # escala visible
    range_to: 40
    indicators:
      - tick_style:         # degradado de color en los ticks
          color_start: 0x0000bd
          color_end: 0xbd0000
    ticks: { count: 51, ... }
```

⚠️ **Cambio de sintaxis (2026.x)**: `tick_style` debe declararse en una escala
que tenga `ticks`; en versiones antiguas se toleraba en cualquier escala. Este
proyecto se topó con ese error al actualizar — ver
[07-flujo-de-trabajo.md](07-flujo-de-trabajo.md).

## Tema y estados

```yaml
theme:
  button:
    bg_color: 0x333333
    checked: { bg_color: 0x0000FF }   # azul cuando está ON
    pressed: { border_color: 0xff6600 }
```

El tema evita repetir estilos botón a botón. Los botones `checkable: true`
tienen dos estados visuales (normal/checked) que el código sincroniza con el
estado real de la entidad en HA.

## Tipografías y acentos

```yaml
font:
  - file: "gfonts://Roboto"    # se descarga en tiempo de compilación
    id: roboto20
    size: 20
    bpp: 4                     # 16 niveles de antialiasing
    glyphsets: [GF_Latin_Core] # incluye á é í ó ú ñ ¡ ...
```

Las fuentes se **rasterizan al compilar**: cada tamaño es un juego de mapas de
bits en flash. Por defecto solo se incluye ASCII básico; `glyphsets:
GF_Latin_Core` añade los caracteres del español (sin él, «Mié» o «¡FUGA!»
saldrían con huecos). **Lección**: en sistemas embebidos los caracteres
también ocupan flash; se incluye únicamente lo que se usa.

## Ahorro de pantalla con despertar por presencia

```yaml
lvgl:
  on_idle:
    timeout: !lambda "return (id(display_timeout).state * 1000);"
    then:
      - if:
          condition:
            binary_sensor.is_on: bs_radar_ocu     # ¿hay alguien delante?
          then:
            - lambda: lv_disp_trig_activity(NULL); # pospone el apagado
          else:
            - lambda: id(display_backlight).digital_write(0);  # backlight off
            - lvgl.pause:                                      # congela el render
```

Tras N segundos sin tocar (configurable desde HA), se apaga el backlight y se
pausa LVGL (ahorra CPU y alarga la vida del LED). Pero antes de apagar se
consulta el **radar de presencia de la zona**: si detecta ocupación,
`lv_disp_trig_activity(NULL)` reinicia el contador de inactividad de LVGL y el
apagado se pospone un ciclo — la pantalla no se duerme con alguien delante.

El camino inverso también es automático: el `on_press` del sensor de presencia
despierta la pantalla al acercarse alguien (backlight + `lvgl.resume`), igual
que hace un toque (`on_release` del táctil). Como LVGL está pausado mientras
duerme, ni el toque que despierta ni el radar pueden activar un botón por
accidente. El *antiburn* nocturno completa la protección del TFT.

**Lección**: combinar un sensor externo (vía Home Assistant) con el API C de
LVGL (`lv_disp_trig_activity`) da comportamientos que ninguno de los dos
sistemas ofrece por sí solo.

## Ejercicio propuesto

Añade una cuarta página con un único `slider` LVGL que regule el brillo de una
luz de tu HA (`light.turn_on` con `brightness_pct`). Necesitarás: la página, el
botón de navegación en una cabecera y la acción en `on_release` del slider.

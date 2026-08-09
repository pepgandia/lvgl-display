# 02 · Hardware: Waveshare ESP32-S3-Touch-LCD-4.3

## Objetivo

Conocer los componentes físicos de la placa y entender por qué cada bloque del
YAML de hardware está escrito como está.

## La placa

La **[Waveshare ESP32-S3-Touch-LCD-4.3](https://www.waveshare.com/esp32-s3-touch-lcd-4.3.htm)**
integra en una sola PCB:

| Componente | Modelo | Bus | Papel |
|---|---|---|---|
| Microcontrolador | ESP32-S3R8 (dual-core LX7 a 240 MHz) | — | Ejecuta el firmware |
| PSRAM | 8 MB octal (apilada en el SoC) | SPI interno | Framebuffer de la pantalla |
| Flash | **8 MB reales** (la wiki anuncia 16) | SPI | Firmware, fuentes rasterizadas |
| Pantalla | TFT 4,3" 800×480, 65K colores | **RGB paralelo (DPI)** | Salida gráfica |
| Táctil | GT911 capacitivo | I²C | Entrada |
| Expansor de E/S | CH422G | I²C | Reset/backlight de pantalla y táctil |

Un apunte interesante para el aula: Waveshare usa la **misma resolución
(800×480) y la misma arquitectura** (RGB paralelo + GT911 + CH422G) en sus
modelos de 4,3", 5" y 7". La configuración ESPHome es prácticamente idéntica
entre ellos; solo cambian la densidad de píxeles (más fina en 4,3") y, en
algunos modelos, tiempos de sincronismo. Vale la pena comprobar los porches
recomendados en la wiki de cada placa.

## Flash: no te fíes de la etiqueta

La wiki de Waveshare anuncia esta placa como **N16R8** (16 MB de flash), pero
esta unidad monta **8 MB reales**. Con `flash_size: 16MB` el firmware compila y
flashea sin quejas… y el bootloader aborta en bucle al arrancar:

```
Detected size(8192k) smaller than the size in the binary image header(16384k)
```

La configuración correcta es `flash_size: 8MB` (deja ~3,9 MB por partición de
aplicación; este firmware ocupa ~35 %). **Lección**: verifica la flash real por
puerto serie (`esptool flash_id` o el log del bootloader) antes de particionar;
un `flash_size` mayor que el chip provoca un arranque imposible y, si llegó por
OTA, obliga a reflashear por USB.

## Sensores externos: BME280 y LDR

Al panel se le añadieron dos sensores aprovechando los conectores de expansión:

- **BME280** (temperatura, humedad y presión) en el conector **I²C**, dirección
  `0x76`. Contrastado con un sensor Aqara de referencia: sin offset ni
  autocalentamiento apreciables.
- **LDR** de luz ambiente en el conector **Sensor AD** (GPIO6, ADC1): divisor
  con la LDR de 3V3→AD y 10 kΩ de AD→GND (más luz = más voltaje). Alimenta el
  *modo noche* del panel.

Un intento previo de añadir un APDS9960 (luz + gestos) **fracasó por el
CH422G**: este expansor responde a los rangos I²C completos `0x20–0x27` y
`0x30–0x3F` (interpreta el byte de dirección como comando), así que cualquier
dispositivo en esas direcciones — o cerca, como el APDS en `0x39` — es
inutilizable en este bus. **Lección**: antes de colgar un sensor de un bus I²C
compartido, escanea el bus y revisa qué direcciones acaparan los chips ya
presentes.

## PSRAM: el requisito imprescindible

Un framebuffer de 800×480 a 16 bits/píxel ocupa **768 KB** — mucho más que la
SRAM interna del ESP32-S3 (~512 KB). Por eso la placa lleva PSRAM y el YAML la
activa en modo octal a 80 MHz:

```yaml
psram:
  mode: octal
  speed: 80MHz

esphome:
  platformio_options:
    build_flags: "-DBOARD_HAS_PSRAM"
```

Las opciones `sdkconfig` (`CONFIG_SPIRAM_FETCH_INSTRUCTIONS`,
`CONFIG_SPIRAM_RODATA`…) permiten además ejecutar código y constantes desde
PSRAM, liberando SRAM interna. **Lección**: en gráficos embebidos, la memoria
manda; antes de elegir placa, calcula el framebuffer.

## Pantalla RGB paralelo (`rpi_dpi_rgb`)

A diferencia de las pantallas SPI (lentas, un pin de datos), esta pantalla
recibe **16 líneas de datos en paralelo** más señales de sincronismo, como un
monitor VGA en miniatura:

```yaml
display:
  - platform: rpi_dpi_rgb
    dimensions: { width: 800, height: 480 }
    pclk_frequency: 16MHZ      # reloj de píxel
    de_pin: 5                  # data enable
    hsync_pin: 46              # sincronismo horizontal
    vsync_pin: 3               # sincronismo vertical
    data_pins:                 # 5 rojos + 6 verdes + 5 azules = RGB565
      red:   [1, 2, 42, 41, 40]
      green: [39, 0, 45, 48, 47, 21]
      blue:  [14, 38, 18, 17, 10]
```

Los *porches* (`hsync_back_porch`, etc.) son tiempos muertos entre líneas y
cuadros, herencia directa de los tubos de rayos catódicos: cada panel indica
los suyos en su datasheet.

Fíjate en `ignore_strapping_warning: true` en los GPIO 3 y 46: son **pines de
arranque** del ESP32-S3 (deciden el modo de boot). Usarlos es válido una vez
arrancado, pero ESPHome exige reconocer explícitamente que sabes lo que haces.

## El expansor CH422G

La placa se queda sin GPIOs, así que el reset de la pantalla, el *backlight* y
el reset del táctil cuelgan de un expansor I²C:

```yaml
ch422g:
  - id: ch422g_hub

# ...después se referencian así:
reset_pin:
  ch422g: ch422g_hub
  number: 3
```

El backlight se controla desde código con
`id(display_backlight).digital_write(0/1)` — así se apaga la pantalla cuando el
panel lleva un rato sin tocarse.

## Táctil GT911

```yaml
touchscreen:
  platform: gt911
  interrupt_pin: GPIO4     # avisa de toque sin sondear
  reset_pin: { ch422g: ch422g_hub, number: 1 }
```

El pin de interrupción evita preguntar continuamente «¿hay dedo?»: el chip
avisa. El evento `on_release` se aprovecha para despertar la pantalla si estaba
dormida.

## Ejercicio propuesto

Busca el datasheet de tu panel y localiza: resolución, profundidad de color,
frecuencia de píxel recomendada y porches. Calcula el tamaño del framebuffer y
comprueba si tu placa necesita PSRAM.

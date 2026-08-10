# Panel LVGL para Home Assistant — waveshare-touch

Panel de control táctil de 4,3" (800×480) construido con **ESPHome + LVGL** sobre una
**Waveshare ESP32-S3-Touch-LCD-4.3**, integrado con **Home Assistant** e instalado
en una caja de pared impresa en 3D junto a los interruptores Aqara H2 y Lexman Lika.

Muestra y controla el estado centralizado de la vivienda en tres páginas navegables:

| Página | Contenido |
|---|---|
| **Principal** | Reloj y fecha, tarjeta de **clima** (exterior desde HA + temperatura/humedad/presión interiores del BME280) y tarjetas de los nodos **Aire 1** y **Aire 3** (temperatura, humedad, IAQ, CO₂ y botón de encendido) |
| **Casa** | 8 tarjetas de estado (puerta, humo ×5, fugas de agua ×4, presencia, radar, timbre de cámara, TV, gato) y 4 botones de control (WLED, luz, fuente, calefactor) |
| **Seguridad** | Estado de la cámara de vigilancia (robocam) con armado de un toque y **desarmado por PIN de 4 dígitos** con teclado táctil |

El panel incorpora además **sensores físicos propios**: un **BME280**
(temperatura, humedad y presión interiores, bus I²C) y una **LDR** de luz
ambiente (conector Sensor AD, GPIO6), expuestos como entidades en Home Assistant.

La pantalla se apaga sola por inactividad y **despierta por presencia**, usando
la misma señal filtrada del radar que gobierna la luz del recibidor; mientras
detecta a alguien delante no se duerme (la prórroga queda registrada en el log).
De noche funciona el **modo noche**: si la luz ambiente medida por la LDR está
por debajo de un umbral configurable desde HA (`Umbral luz modo noche`), el radar
deja de despertar la pantalla — el toque siempre la despierta. Un **watchdog**
re-arma periódicamente el expansor CH422G (que gobierna el backlight) por si un
microcorte de alimentación le hace perder su registro de modo.

Este repositorio sirve además como **material de formación** en microcontroladores:
la carpeta [docs/](docs/) explica paso a paso cómo se construyó, desde el hardware
hasta el flujo de trabajo OTA.

## Estructura

```
├── wavwshare-touch.yaml    # Configuración ESPHome completa del panel
├── secrets.yaml.example    # Plantilla de secretos (copiar como secrets.yaml)
├── caja-3d/                # Caja de pared impresa en 3D (OpenSCAD + STL)
│   └── README.md           #   cuerpo + marco v0.9.1: arquitectura, cotas y montaje
└── docs/                   # Material formativo paso a paso
    ├── 01-arquitectura.md
    ├── 02-hardware.md
    ├── 03-configuracion-base.md
    ├── 04-interfaz-lvgl.md
    ├── 05-integracion-home-assistant.md
    ├── 06-panel-seguridad-pin.md
    └── 07-flujo-de-trabajo.md
```

La caja está completa e instalada: marco de interruptores v0.9.1 (amarra
emparedando una pestaña bajo el módulo del Aqara H2, como su marco de fábrica)
y cuerpo con la brida v0.10.2 roscada a los separadores M3 de la placa.

> El nombre del fichero YAML conserva el typo original (`wavwshare`) porque así se
> llama en el ESPHome Device Builder; renombrarlo obligaría a re-adoptar el dispositivo.

## Requisitos

- Home Assistant con el add-on **ESPHome Device Builder** (probado con ESPHome 2026.7.4)
- Placa **[Waveshare ESP32-S3-Touch-LCD-4.3](https://www.waveshare.com/esp32-s3-touch-lcd-4.3.htm)** (ESP32-S3R8, 8 MB PSRAM octal, pantalla RGB 800×480 de 4,3", táctil capacitivo GT911). ⚠ La wiki anuncia 16 MB de flash, pero **esta unidad monta 8 MB reales** (`flash_size: 8MB`; con 16 MB el bootloader aborta en bucle — ver [docs/02-hardware.md](docs/02-hardware.md))
- Broker MQTT (Mosquitto) para el armado/desarmado de la cámara
- Un fichero `secrets.yaml` con las claves del equipo (ver `secrets.yaml.example`)

## Puesta en marcha rápida

1. Copia `wavwshare-touch.yaml` al directorio de configuración de ESPHome.
2. Copia `secrets.yaml.example` como `secrets.yaml` y rellena tus valores
   (WiFi, clave API, contraseña OTA y contraseña del hotspot de emergencia).
3. Ajusta en la sección `substitutions` el PIN del panel de seguridad (`pin_seguridad`).
4. Revisa los `entity_id` de Home Assistant (secciones `binary_sensor`, `switch`,
   `text_sensor`, `sensor`) y sustitúyelos por los de tu instalación.
5. Valida (`Validate`) e instala por OTA (`Install → Wirelessly`) desde el Builder.
6. En Home Assistant, permite que el dispositivo ejecute acciones:
   *Ajustes → Dispositivos → ESPHome → waveshare-touch → Configurar →
   «Permitir al dispositivo realizar acciones de Home Assistant»* (necesario para
   `homeassistant.service` y `mqtt.publish`).

## Seguridad

- Todos los secretos (WiFi, clave de cifrado del API, contraseña OTA, hotspot)
  van en `secrets.yaml` vía `!secret`; el fichero está excluido por `.gitignore`
  y nunca debe subirse.
- El PIN por defecto es `1234`: cámbialo en `substitutions.pin_seguridad`.

## Licencia y uso formativo

Material pensado para formación tecnológica en microcontroladores (ESP32, ESPHome,
LVGL, integración domótica). Empieza por [docs/01-arquitectura.md](docs/01-arquitectura.md).

[Curso completo](https://https://expega.es/curso-lvgl/)

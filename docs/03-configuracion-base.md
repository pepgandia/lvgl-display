# 03 · Configuración base de ESPHome

## Objetivo

Entender el esqueleto mínimo de cualquier dispositivo ESPHome: identidad,
plataforma, red, API y actualizaciones OTA.

## Identidad y sustituciones

```yaml
substitutions:
  pin_seguridad: "1234"     # variable reutilizable en todo el YAML

esphome:
  name: waveshare-touch     # hostname en la red (waveshare-touch.local)
  friendly_name: waveshare-touch
```

`substitutions` define constantes que luego se usan como `${pin_seguridad}`.
Es el sitio correcto para valores que un usuario querrá cambiar sin bucear en
el YAML (el PIN del panel, en nuestro caso).

## Plataforma

```yaml
esp32:
  board: esp32-s3-devkitc-1
  variant: esp32s3
  framework:
    type: esp-idf           # framework oficial de Espressif (no Arduino)
```

Con pantallas RGB conviene **ESP-IDF**: mejor gestión de PSRAM y de la caché.
Las `sdkconfig_options` afinan el SoC (CPU a 240 MHz, caché de datos de 64 KB).

## Red y recuperación

```yaml
wifi:
  ssid: !secret wifi_ssid       # los secretos viven en secrets.yaml
  password: !secret wifi_password
  ap:                            # hotspot de emergencia si el WiFi falla
    ssid: "Wavwshare-Touch Fallback Hotspot"
    password: "..."

captive_portal:                  # portal web para reconfigurar el WiFi
```

`!secret` lee de un fichero `secrets.yaml` aparte que **no se sube al
repositorio** (está en `.gitignore`). El punto de acceso de emergencia +
`captive_portal` son la red de seguridad: si el dispositivo no encuentra tu
WiFi, levanta el suyo propio para que puedas reconfigurarlo sin cables.

## API cifrada y OTA

```yaml
api:
  encryption:
    key: "..."          # clave Noise de 32 bytes en base64

ota:
  - platform: esphome
    password: "..."
```

- El **API nativo** es el canal permanente con Home Assistant, cifrado con el
  protocolo Noise. La clave la genera el asistente de ESPHome al crear el
  dispositivo.
- **OTA** (*Over The Air*) permite reflashear por WiFi. Si una actualización
  sale mal, ESPHome arranca en *safe mode* (WiFi + OTA, sin el resto) para
  poder reintentar — por eso es razonablemente seguro actualizar en remoto.

## Hora de red

```yaml
time:
  - platform: sntp
    id: sntp_time
    timezone: Europe/Madrid
    on_time:
      - seconds: 0            # cada minuto, en el segundo 0
        then:
          - script.execute: refresh_reloj
```

Los microcontroladores no tienen reloj con batería: la hora llega por **SNTP**.
`timezone` aplica la zona (con cambio de horario de verano incluido) y
`on_time` funciona como un *cron*: aquí refresca el reloj de pantalla cada
minuto, y en el proyecto también programa el ciclo antiquemado nocturno.

## Servicios de mantenimiento del panel

Dos entidades que el panel expone hacia HA (dirección contraria a lo habitual):

- `switch.waveshare_touch_antiburn` — activa un modo «nieve» que ejercita
  todos los píxeles de madrugada para evitar el quemado del TFT.
- `number.lvgl_screen_timeout` — segundos de inactividad antes de apagar el
  backlight, ajustable desde la interfaz de HA.

**Lección**: un dispositivo ESPHome no solo consume datos de HA; también puede
exponer sus propios mandos de configuración como entidades.

## Ejercicio propuesto

Crea desde el ESPHome Builder un dispositivo nuevo vacío para una placa que
tengas, y localiza en su YAML generado cada bloque de esta lección. Cambia el
`friendly_name` y reinstala por OTA.

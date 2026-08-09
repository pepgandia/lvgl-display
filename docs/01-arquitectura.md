# 01 · Arquitectura del sistema

## Objetivo de esta lección

Entender las piezas que componen un panel domótico basado en microcontrolador y
cómo se comunican entre sí, antes de bajar al detalle de cada una.

## Las piezas

```
┌─────────────────────┐   API nativa cifrada    ┌──────────────────────┐
│   Home Assistant    │◄───────────────────────►│  ESP32-S3 (panel)    │
│  (servidor central) │      (puerto 6053)      │  ESPHome + LVGL      │
└──────────┬──────────┘                         └──────────────────────┘
           │ MQTT                                       ▲ táctil
┌──────────▼──────────┐                                 │
│  Mosquitto (broker) │                            usuario
└──────────┬──────────┘
           │ topic retenido robocam/entorno/armado
┌──────────▼──────────┐
│  Robocam (cámara)   │
└─────────────────────┘
```

1. **Home Assistant (HA)** es el cerebro: conoce el estado de todos los sensores
   y actuadores de la casa (puerta, detectores de humo, luces, TV…).
2. **El panel** es un ESP32-S3 con pantalla táctil que ejecuta un firmware
   generado por **ESPHome**. No tiene lógica de negocio propia: *refleja* estados
   de HA y *ordena* acciones a HA.
3. **LVGL** (Light and Versatile Graphics Library) es la biblioteca gráfica
   embebida que dibuja páginas, botones y medidores en la pantalla.
4. **MQTT** interviene solo en un caso especial: el armado de la cámara de
   vigilancia usa un *topic retenido* (`robocam/entorno/armado`), de modo que
   cualquier mando (pulsador de pared, panel, HA) publica ON/OFF en el mismo
   sitio y todos ven el mismo estado.

## Flujo de datos: dos direcciones

**Estado (HA → panel).** El firmware declara sensores «espejo» con
`platform: homeassistant`. HA *empuja* cada cambio por la conexión API en cuanto
ocurre — no hay sondeo (*polling*): si se abre la puerta, la tarjeta se pone
roja al instante.

**Acciones (panel → HA).** Los botones táctiles llaman a
`homeassistant.service` (por ejemplo `light.toggle` o `mqtt.publish`). El panel
no habla nunca directamente con la luz o la cámara: siempre delega en HA.

Esta separación es deliberada y es la primera lección de diseño del proyecto:
**el microcontrolador presenta y ordena; el servidor decide y ejecuta**. Si
mañana cambia la marca de las bombillas, el YAML del panel no se toca.

## Por qué ESPHome y no Arduino/C++ a mano

- La configuración es **declarativa** (YAML): describir *qué* hay, no *cómo*
  programarlo. Un panel completo de tres páginas cabe en ~1000 líneas legibles.
- Actualizaciones **OTA** (por WiFi) integradas, con modo seguro de recuperación.
- La integración con HA (cifrado, reconexión, entidades) viene resuelta.
- Cuando hace falta lógica fina, se inyecta C++ real con `lambda:` — lo veremos
  en el teclado PIN.

## Índice del material

| Doc | Tema |
|---|---|
| [02-hardware.md](02-hardware.md) | La placa, la pantalla RGB y el táctil |
| [03-configuracion-base.md](03-configuracion-base.md) | Esqueleto ESPHome: red, API, OTA |
| [04-interfaz-lvgl.md](04-interfaz-lvgl.md) | Páginas, widgets, layouts y fuentes |
| [05-integracion-home-assistant.md](05-integracion-home-assistant.md) | Sensores espejo y acciones |
| [06-panel-seguridad-pin.md](06-panel-seguridad-pin.md) | Teclado PIN: globals, scripts y MQTT |
| [07-flujo-de-trabajo.md](07-flujo-de-trabajo.md) | Validar, compilar, flashear y depurar |

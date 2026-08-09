# 05 · Integración con Home Assistant

## Objetivo

Conectar la interfaz con datos y acciones reales: sensores «espejo», refresco
reactivo y llamadas a servicios.

## Sensores espejo: el estado llega empujado

Para cada dato de HA que el panel muestra, se declara una entidad espejo:

```yaml
binary_sensor:
  - platform: homeassistant
    id: bs_puerta
    entity_id: binary_sensor.aqara_door_and_window_sensor_puerta
    on_state:
      - script.execute: refresh_casa

text_sensor:
  - platform: homeassistant
    id: ts_jose
    entity_id: person.jose_maria      # estados: "home" / "not_home"

switch:
  - platform: homeassistant
    id: sw_wled
    entity_id: light.wled
    internal: true    # no re-exportar la entidad de vuelta a HA
```

Tres detalles importantes:

- **Push, no polling**: HA notifica cada cambio por el API en cuanto ocurre.
  El `on_state` dispara el script de refresco al instante — una puerta abierta
  se ve en rojo en menos de un segundo.
- **`internal: true`**: sin él, ESPHome volvería a publicar la entidad en HA,
  creando un duplicado sin sentido.
- El tipo se elige según el dato: `binary_sensor` (on/off), `sensor`
  (numérico), `text_sensor` (texto, como el estado de una `person` o un
  `media_player`).

## El patrón de refresco centralizado

En lugar de repartir la lógica visual por todo el YAML, un único script
recalcula toda la página con una `lambda` (C++ real):

```yaml
script:
  - id: refresh_casa
    mode: restart
    then:
      - lambda: |-
          // función auxiliar: pinta una tarjeta según su estado
          auto tile = [](lv_obj_t *o, lv_obj_t *l, bool act,
                         uint32_t col_on, uint32_t col_off,
                         const char *t_on, const char *t_off) {
            lv_obj_set_style_bg_color(o, lv_color_hex(act ? col_on : col_off), LV_PART_MAIN);
            lv_label_set_text(l, act ? t_on : t_off);
          };
          const uint32_t ROJO = 0xC62828, VERDE = 0x1B5E20,
                         AZUL = 0x1565C0, GRIS = 0x2B2B2B;

          // agregado: 5 detectores de humo en una sola tarjeta
          bool humo = id(bs_humo1).state || id(bs_humo2).state || ...;

          tile(id(tile_puerta), id(lbl_puerta), id(bs_puerta).state,
               ROJO, VERDE, "Abierta", "Cerrada");
          tile(id(tile_humo), id(lbl_humo), humo, ROJO, VERDE, "¡HUMO!", "OK");
```

Puntos didácticos:

- Dentro de una `lambda` se llama **directamente al API C de LVGL**
  (`lv_obj_set_style_bg_color`, `lv_label_set_text`): ESPHome expone cada
  widget con `id(...)` como su puntero `lv_obj_t*`.
- Los **agregados** (¿algún detector de humo activo de los cinco?) se calculan
  con un OR en el panel; no hace falta crear helpers en HA.
- El **código de color** es semántico y constante en todo el panel:
  rojo = alerta, verde = seguridad en orden, azul = activo, gris = inactivo.

Un `interval` de 10 s ejecuta también los scripts de refresco como red de
seguridad (cubre el arranque y cualquier evento perdido).

## Acciones: el panel ordena, HA ejecuta

```yaml
- button:
    checkable: true
    id: btn_wled
    on_click:
      then:
        - homeassistant.service:
            service: light.toggle
            data:
              entity_id: light.wled
```

`homeassistant.service` invoca cualquier servicio de HA. Requiere marcar
*«Permitir al dispositivo realizar acciones»* en las opciones de la
integración ESPHome — una medida de seguridad: por defecto un dispositivo no
puede ordenar nada.

Nótese que el botón **no cambia su propio estado** al pulsarse: ordena el
`toggle` y espera a que el nuevo estado real vuelva por el sensor espejo. Si
la orden falla, el botón no miente. Este patrón (*optimistic UI* no, *estado
real* sí) evita paneles desincronizados.

## Ejercicio propuesto

Añade a la página Casa una tarjeta con la temperatura exterior: sensor espejo
del atributo `temperature` de tu entidad `weather.*`
(`platform: homeassistant` + `attribute: temperature`) y una `lvgl.label.update`
en su `on_value`.

# 06 · Panel de seguridad con teclado PIN

## Objetivo

Construir la pieza más completa del proyecto: un teclado numérico táctil que
desarma la cámara de vigilancia solo con PIN correcto, usando estado global,
scripts parametrizados y MQTT retenido.

## Diseño de la interacción

- **Armar**: un toque en el botón ARMAR — sin fricción, como al salir de casa.
- **Desarmar**: teclear 4 dígitos + OK. El PIN protege la acción sensible.
- El PIN vive en una sustitución al principio del YAML:

```yaml
substitutions:
  pin_seguridad: "1234"
```

Es una decisión de **usabilidad asimétrica**: proteger solo la dirección
peligrosa. La misma que usan las alarmas comerciales.

## Estado global: el buffer del PIN

ESPHome permite variables globales C++ que sobreviven entre eventos:

```yaml
globals:
  - id: pin_entrada
    type: std::string
    restore_value: no      # se borra al reiniciar (¡es un PIN!)
    initial_value: '""'
```

## Scripts parametrizados: un solo handler para 10 teclas

Sin parámetros habría que escribir diez scripts casi idénticos. Con ellos:

```yaml
script:
  - id: pin_add
    parameters:
      digito: string
    then:
      - lambda: |-
          if (id(pin_entrada).size() >= 4) return;   // máximo 4 dígitos
          id(pin_entrada) += digito;
      - script.execute: pin_render
```

Y cada tecla del teclado (botones LVGL de 128×64 px, cómodos para el dedo)
solo dice qué dígito es:

```yaml
- button:
    widgets: [ label: { text: "7" } ]
    on_click:
      then:
        - script.execute: { id: pin_add, digito: "7" }
```

## Visor enmascarado

El visor nunca muestra los dígitos, solo `* * _ _`:

```yaml
- id: pin_render
  then:
    - lvgl.label.update:
        id: lbl_pin
        text: !lambda |-
          std::string s;
          for (int i = 0; i < 4; i++) {
            s += (i < (int) id(pin_entrada).size()) ? "*" : "_";
            if (i < 3) s += " ";
          }
          return s;
```

## Verificación y acción

```yaml
- id: pin_try_desarmar
  then:
    - if:
        condition:
          lambda: return id(pin_entrada) == "${pin_seguridad}";
        then:
          - homeassistant.service:
              service: mqtt.publish
              data:
                topic: robocam/entorno/armado
                payload: "OFF"
                retain: "true"
          - lvgl.label.update: { id: lbl_pin_msg, text: "Desarmando..." }
        else:
          - lvgl.label.update: { id: lbl_pin_msg, text: "PIN incorrecto" }
    - script.execute: pin_clear        # el buffer se vacía SIEMPRE
    - script.execute: pin_msg_clear    # el mensaje se borra a los 4 s
```

Detalles de seguridad y UX:

- El buffer se limpia tanto en acierto como en fallo: no queda PIN residual.
- El mensaje de resultado desaparece solo (script con `delay: 4s` y
  `mode: restart` — si llega otro mensaje, el temporizador se reinicia).
- El panel **no cambia el estado visual por su cuenta**: publica el MQTT y
  espera a que `binary_sensor.recibidor_robocam_armado` confirme el cambio
  real. Si la cámara está caída, la tarjeta no mentirá.

## Por qué MQTT retenido y no un switch

La casa ya tenía dos mandos físicos (pulsador de pared y mini pulsador) cuyas
automatizaciones publican en el topic **retenido** `robocam/entorno/armado`.
Un topic retenido guarda el último valor en el broker: quien se (re)conecta
recibe el estado vigente al instante.

El panel publica **en el mismo topic**, convirtiéndose en un mando más sin
tocar nada del resto del sistema:

```
pulsador pared ─┐
pulsador mini  ─┼─► robocam/entorno/armado (retenido) ─► robocam
panel táctil   ─┘                                        │
        ▲                                                ▼
        └────── binary_sensor.recibidor_robocam_armado ◄─┘
```

**Lección de integración**: antes de inventar un mecanismo nuevo, localiza el
que ya existe (aquí, leyendo las automatizaciones) y súmate a él. Todos los
mandos quedan sincronizados gratis.

## Ejercicio propuesto

1. Cambia el PIN en `substitutions` y reinstala.
2. Añade un contador de intentos fallidos en un `global` int; al tercer fallo,
   bloquea el teclado 30 segundos (script con `delay`) y muestra el tiempo
   restante en `lbl_pin_msg`.

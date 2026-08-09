# Caja 3D del panel de pared

Modelo OpenSCAD paramétrico de la caja del panel: Waveshare ESP32-S3-Touch-LCD-4.3
+ interruptor Aqara H2 EU + conmutador Lexman Lika (serie monoblock), según el
concepto v0.10.2 (07-08-2026).

**Estado: impresa e instalada en su ubicación definitiva (09-08-2026)** — marco
v0.9.1 + cuerpo y brida v0.10.2.

Plano acotado de referencia: <https://claude.ai/code/artifact/8b08c794-45d0-4d3f-9237-b8256aee9624>

## Convenio de coordenadas y arquitectura

- Las cotas X del código se leen como **alzado visto desde la habitación** (H2 a
  la izquierda, Lika a la derecha, canal 230 V al lateral izquierdo). Como la
  cara frontal está en z=0 con +Z hacia la pared, la salida emite todas las
  piezas **espejadas en X** (`module espejo`; la v0.6 impresa salió invertida
  por no llevarlo).
- **La trasera del conjunto es un único plano: la pared (z = 32)**. El escalón
  está en el frente: el cuerpo sobresale 32 mm y el marco de interruptores solo
  11 mm (su frontal queda en z = 21, 0,2 por detrás de la cara del módulo H2
  para no estorbar el clipado de sus teclas). La v0.6/0.7 extruía ambas zonas desde el
  mismo plano frontal, dejando la trasera del marco a 20 mm de la pared, en el
  aire — detectado con la primera impresión en PLA.
- Consecuencia del escalón: **dos piezas** (cuerpo y marco), cada una impresa
  con su frontal sobre la cama, sin soportes. Se unen mediante dos lengüetas
  traseras del marco que entran en bolsillos del canto inferior del cuerpo al
  colgarlo (mantienen ambas piezas coplanarias y retienen la junta contra la
  pared).

## Piezas

| `part`      | Pieza | Impresión |
|-------------|-------|-----------|
| `"cuerpo"`  | Zona pantalla + superior, 164 × 112 × 32 | Frontal a la cama. Brim contra el warping. |
| `"marco"`   | Marco de interruptores, 164 × 90 × 11, rótulo EXPEGA en bajorrelieve | Frontal a la cama. |
| `"tapa230"` | Tapa del compartimento 230 V | Plana, 2 tornillos M3 a sus torretas. |
| `"brida"`   | Brida trasera de la pantalla (marco con puentes) | Plana, 3 mm. 4 M3 de máquina a las hembras de la placa + 4 M3 rosca-chapa a las torres. |
| `"preview"` | Conjunto montado (marco, tapa y brida coloreados) | Solo visualización. |

```bash
for p in cuerpo marco tapa230 brida; do
  openscad -o stl/$p.stl -D "part=\"$p\"" caja_panel.scad
done
```

Renders (`frontal` = vista real desde la habitación, cámara desde −Z):

```bash
openscad -o render/frontal.png       -D 'part="preview"' --camera=0,0,0,180,0,180,0 --autocenter --viewall --projection=o --imgsize=1100,1300 caja_panel.scad
openscad -o render/trasera.png       -D 'part="preview"' --camera=0,0,0,35,0,25,0   --autocenter --viewall --imgsize=1100,1300 caja_panel.scad
openscad -o render/conjunto.png      -D 'part="preview"' --camera=0,0,0,205,0,155,0 --autocenter --viewall --imgsize=1100,1300 caja_panel.scad
openscad -o render/marco_detalle.png -D 'part="marco"'   --camera=0,0,0,35,0,20,0   --autocenter --viewall --imgsize=1300,900 caja_panel.scad
openscad -o render/brida_detalle.png -D 'part="brida"'   --camera=0,0,0,25,0,15,0   --autocenter --viewall --imgsize=1300,900 caja_panel.scad
```

## Sujeción de la pantalla (v0.10, fotos del 07-08-2026)

- La placa lleva **separadores hembra M3 de 4 mm** (medidos) en sus taladros
  98×60. La brida es una **placa plana de 3 mm** que se rosca a ellos (M3 de
  máquina) y a **4 torres del cuerpo** con M3 rosca-chapa. Las torres quedan
  **0,2 mm por debajo** del plano de las hembras: el apriete precarga el
  cristal contra el labio frontal — posición determinista, sin topes a ojo.
- Torres hacia las esquinas (antes a ±25, pisaban los conectores): tres a
  **116×56** y la superior del lado USB **subida por encima del módulo**
  (x=131, y=166,5, pasado el canto del cajeado) porque en su esquina pisaba
  el **USB-C acodado** del UART y el pasillo vertical de su cable (v0.10.2).
  No se suprime: las pulsaciones del táctil en esa esquina necesitan apoyo
  detrás — queda a 8,5 mm de su hembra, sin perder fuerza. Los **JST de
  ampliación** (borde izquierdo; se usarán I2C y Sensor AD) sacan sus cables
  hacia el hueco del canal (~6 mm para la curva) y suben por detrás de la
  brida. La banda superior de la brida acaba tras la columna x=131 y un
  brazo corto sube al taladro de la torre.
- Silueta de la brida: la X pura pisaba los **jumpers CAN/RS-485** (capuchones
  más altos que el plano de las hembras) y la lata del ESP32 → **marco de dos
  bandas por los cantos sup./inf.** (debajo solo botones y SD, ≤3 mm, ~1 mm de
  aire) y **dos puentes verticales retranqueados** (lado JST entre la ventana
  del FPC y los cuerpos de los conectores; lado USB salvando los jumpers y
  cruzando sobre los USB-C, que son bajos). Centro abierto: FPC libre y
  botones BOOT/RESET accesibles con la brida puesta.
- Frontal: **asiento 2,2** (labio de 0,8 ante el cristal) y **bisel de 45°**
  que muere en el plano del cristal — sin escalón caja→pantalla, imprime sin
  soportes. El solape de retención más estrecho (bisel superior del cristal)
  conserva ~2,5 mm de apoyo plano.
- Rejilla superior (v0.10.1): **celosía de rombos a 45°** al tresbolillo
  (paso 6,5, hueco de 4,2 de diagonal, barras de ~1,6) en dos bandas a ambos
  lados del tabique 230 V — sustituye a las 7 ranuras de 10×18, que remataban
  en un puente horizontal. Impresa el frontal a la cama la banda queda
  vertical: aristas a 45° y vértice arriba, sin soportes ni puentes. Ojo al
  revisar renders: a través de la banda del CA se ve el suelo del
  compartimento, del mismo color — los huecos son pasantes aunque apenas se
  distingan.

## Marco de interruptores (medidas reales del 07-08-2026)

- La cara 82×82 del Lika sobresale **5 mm** de la pared; cuatro **pads** del
  marco asientan sobre sus esquinas (fuera del recorrido de la tecla).
- El H2 va **sin su marco de fábrica**: placa de pared de ~70 (tornillos de
  cajetín **verticales**) con reborde de asiento a **4 mm** del muro; la cara
  del módulo queda a **11,2 mm** de la pared.
- **Amarre del marco (clona el marco de fábrica del Aqara)**: alrededor de la
  ventana del H2, una falda baja del frontal y termina en una **pestaña de
  1 mm con abertura 54,5** (cotas calcadas del marco de fábrica) que asienta
  en el reborde de la placa y queda **emparedada al atornillar el módulo** a
  sus insertos de latón; las teclas tapan los tornillos. Sin tornillos
  propios, sin accesos ni tapones. Las 8 muescas de paso de los clips (2 por
  lado, a ±18 del centro) son **provisionales: verificar contra el marco de
  fábrica**.
- **Chaflanes frontales a 45° (2 mm)** en ambas ventanas, imprimibles sin
  soportes, y **fondo total de 11** (el frontal queda 0,2 por detrás de la
  cara del módulo H2): sus teclas clipan y basculan libres y la del Lika
  asoma 1,3 (lecciones de las probetas v0.8/v0.9).
- **Rótulo EXPEGA** en bajorrelieve (0,6 mm) en la banda inferior del
  frontal; impreso contra la cama sale nítido.
- El lado Lika no tiene amarre propio: lo retienen las lengüetas de unión al
  cuerpo por arriba y, si hiciera falta, un punto de VHB en las esquinas
  inferiores.

## Montaje

1. Con el módulo H2 desmontado de su placa, presentar el marco perpendicular
   a la pared: la tecla del Lika pasa por su ventana, los pads asientan en su
   cara y la pestaña del H2 apoya en el reborde de la placa.
2. Meter el módulo H2 por su ventana, conectarlo y atornillarlo a los
   insertos: el módulo empareda la pestaña y amarra el marco. Clipar las teclas.
3. Pasar el 230 V desde la caja del H2 por la muesca de la esquina superior
   izquierda del marco.
4. Colgar el cuerpo: sus bolsillos entran en las lengüetas del marco y se fija
   con 2 tacos Ø4 en las orejas de la zona pantalla. El cable entra al canal
   por la muesca coincidente del canto inferior.
5. Conectar a la PCB, atornillarla a sus torretas y cerrar la tapa 230 V.
6. Montar la pantalla en su cajeado (FPC recogido hacia el centro), posar la
   brida sobre las hembras, roscar los 4 M3 de máquina a los separadores y
   los 4 M3 rosca-chapa a las torres (estos asientan el cristal en el labio).

## Parámetros pendientes de ajustar

- `pcb_posts` / `pcb_muesca_w`: **provisionales** hasta rutear la PCB propia.
  Al rutearla, respetar la torre subida del USB (Ø7 en x≈127-135, y≈163-170)
  y el pasillo del cable del USB-C (x>137) bajo el borde inferior de la PCB.
- Alturas de componentes bajo la brida (botones BOOT/RESET, lata del ESP32,
  tarjeta SD): estimadas de fotos y planos, ~1 mm de aire nominal — presentar
  la brida en seco sobre la placa antes de montar. La SD se puede insertar
  con la brida puesta pero queda justa.
- `h2_pest_muesca_*` (muescas de los clips): posicionadas a ojo desde las
  fotos; calcar del marco de fábrica antes de dar por buena la pestaña.
- Consumo Waveshare medido 0,05 A (picos 0,08): re-verificar con pantalla
  encendida a pleno brillo; en cualquier caso la HLK-PM01 (0,6 A) da margen.

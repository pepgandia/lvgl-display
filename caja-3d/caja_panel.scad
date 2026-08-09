// ============================================================================
// Caja de pared — Panel Waveshare 4.3 + Aqara H2 EU + Lexman Lika
// Concepto v0.9 (07-08-2026)
// Plano de referencia: https://claude.ai/code/artifact/8b08c794-45d0-4d3f-9237-b8256aee9624
//
// Sistema de coordenadas: X = ancho, Y = alto (0 abajo), Z = fondo
//                         (z=0 cara frontal del cuerpo; +Z hacia la pared)
// Las cotas X se leen como ALZADO VISTO DESDE LA HABITACIÓN (x crece hacia
// la derecha del observador frente al panel). Como la cara frontal queda en
// z=0 mirando hacia -Z, la salida emite todas las piezas espejadas en X
// (module espejo); sin él, izquierda y derecha quedan invertidas (v0.6).
//
// v0.8: la trasera del conjunto es UN SOLO plano — la pared, en
// z = fondo_cuerpo. El escalón pasa al frente: el cuerpo sobresale 32 mm y
// el marco 12 mm (su frontal queda en z=20). Consecuencia: DOS PIEZAS
// (cuerpo y marco), cada una impresa con su frontal sobre la cama, unidas
// por lengüetas traseras del marco que entran en bolsillos del cuerpo.
// v0.9: el marco se amarra COMO EL MARCO DE FÁBRICA del Aqara — una pestaña
// perimetral de 1 mm alrededor de la ventana del H2 asienta en el reborde de
// su placa de pared (a 4 mm del muro) y queda emparedada al atornillar el
// módulo a sus insertos; las teclas tapan los tornillos. Sin tornillos
// propios ni accesos (los tornillos del cajetín resultaron ser verticales).
// Chaflanes frontales a 45° en ambas ventanas (imprimen sin soportes): las
// teclas del H2 basculan libres y la del Lika no queda hundida.
// Medidas reales (07-08-2026): cara Lika a 5 de pared; cara módulo H2 a
// 11,2; reborde de asiento a 4; marco de fábrica: 1 mm y abertura 54,5.
// v0.9.1: fondo del marco 12 -> 11 (el frontal queda 0,2 por detrás de la
// cara del módulo H2: aire para el clipado de sus teclas) y rótulo EXPEGA
// en bajorrelieve en la banda inferior del frontal.
// v0.10: la placa lleva separadores hembra M3 (h=4, medidos) en los taladros
// 98x60 -> la brida ya no presiona la corona: placa plana de 3 atornillada a
// las hembras y a 4 torres reubicadas hacia las esquinas (a ±25 pisaban los
// USB-C —dcha. en alzado— y los JST de ampliación —izda.—). La X pura pisaba
// los jumpers CAN/RS-485 (capuchones más altos que el plano de las hembras)
// y la lata del ESP32: silueta en marco con bandas por los cantos sup./inf.
// (solo botones y SD debajo, <=3 mm) y puentes verticales retranqueados;
// centro abierto para el FPC y los botones. Torres 0,2 bajo el plano de las
// hembras: el apriete precarga el cristal contra el labio. Bisel frontal 45°
// en la ventana de pantalla y asiento 1,6 -> 2,2 (labio 0,8): sin escalón.
// v0.10.1: rejilla superior en celosía de rombos a 45° (antes 7 ranuras de
// 10x18 que remataban en un puente de 10): huecos tupidos y ningún voladizo
// fuera de 45° — imprime sin soportes ni puentes.
// v0.10.2: la torre superior del lado USB pisaba el USB-C acodado del puerto
// UART y el pasillo del cable hacia el compartimento superior. NO se suprime
// (las pulsaciones del táctil en esa esquina sobreesforzarían el LCD sin
// apoyo detrás): SUBE por encima del módulo, alineada con la columna de su
// hembra (x=131, y=166.5, pasado el canto del cajeado en 162.2) — palanca de
// 8,5 mm a la hembra, sin perder fuerza. La banda superior de la brida se
// recorta tras esa columna y un brazo corto sube al nuevo taladro: el rincón
// del conector y el pasillo vertical del cable (x>137) quedan libres.
// ============================================================================

part = "preview"; // "cuerpo" | "marco" | "tapa230" | "brida" | "preview"
$fn = 48;
eps = 0.01;

/* ==================== Torre ==================== */
ancho        = 164;
alto         = 202;
alto_marco   = 90;    // pieza marco: mecanismos (fondo 12, frontal en z=20)
alto_pant    = 76;    // zona central del cuerpo: pantalla
alto_sup     = 36;    // zona superior del cuerpo: fuente + sensores
fondo_cuerpo = 32;    // z = fondo_cuerpo es LA PARED para todas las piezas
fondo_marco  = 11;    // fondo de la pieza marco: su frontal queda 0.2 por
                      // detrás de la cara del módulo H2 (11.2) para no
                      // estorbar el clipado de las teclas (v0.9.1: era 12)
pared        = 3;
r_esq        = 4;

/* ==================== Pantalla Waveshare ==================== */
// Cotas del plano oficial (docs/Esp32-s3-touch-lcd-4.3-003-*.webp)
ws_w = 106.1;  ws_h = 67.8;     // cristal frontal (106.10 x 67.80 +-0.1)
ws_pcb_w = 106.0; ws_pcb_h = 68.0;  // PCB trasera
ws_act_w = 95.54; ws_act_h = 54.36; // área activa
// el área activa NO está centrada: bisel inf. 9.09 / sup. 4.35, izq. 5.23 / dcha. 5.33
ws_act_off_x = -0.05;           // centro del área activa respecto al centro del módulo
ws_act_off_y = 2.37;            // (positivo = hacia arriba)
ws_vent_margen = 1;             // margen de la ventana alrededor del área activa
ws_espesor = 8.8;               // cristal + PCB (plano oficial)
ws_tol = 0.4;                   // holgura del cajeado
ws_asiento_prof = 2.2;          // rebaje trasero donde asienta el cristal
                                // (v0.10: era 1.6 — labio de 0.8 ante el cristal)
ws_bisel = pared - ws_asiento_prof;  // chaflán 45° del labio: muere en el cristal
ws_tal_dx = 98; ws_tal_dy = 60; // taladros de soporte (a 4 mm de las esquinas de la PCB)
ws_hembra_h = 4;                // altura de los separadores hembra de la placa (medida)
ws_hembra_taladro = 3.4;        // paso de M3 hacia las hembras
ws_post_d = 7;                  // Ø exterior de las torres de la brida
ws_post_taladro = 2.7;          // pretaladro M3 rosca-chapa
ws_post_dx = 116;               // torres fuera del cajeado, hacia las esquinas
ws_post_dy = 56;                // (v0.10: era 50 — a ±25 pisaban USB-C y JST)
ws_cx = ancho/2;
ws_cy = alto_marco + alto_pant/2;          // 128
// brida trasera (v0.10): placa plana atornillada a las 4 hembras M3 de la
// placa (98x60) y a las 4 torres (116x56); las torres quedan brida_precarga
// por debajo del plano de las hembras, de modo que el apriete asienta el
// cristal contra el labio frontal. Silueta en marco: dos bandas por los
// cantos sup./inf. y dos puentes verticales retranqueados que esquivan los
// jumpers CAN/RS-485, la lata del ESP32, el FPC y los cuerpos de USB-C/JST.
brida_precarga = 0.2;
brida_w = 126; brida_h = 69; brida_e = 3;
brida_franja = 7;               // bandas horizontales sup./inf. (portan los taladros)
brida_puente_jst = [-44, -29];  // puente lado JST (izda. alzado): entre la
                                // ventana del FPC y los cuerpos de los JST
brida_puente_usb = [38, 46];    // puente lado USB (dcha.): salva los jumpers
                                // (x<+37) y pasa sobre los USB-C (bajos)
brida_lobulo = 9;               // Ø de los discos en los taladros de torre
// v0.10.2: la torre sup. dcha. (alzado) sube por encima del módulo, en la
// columna de su hembra — el apoyo sigue junto a la esquina del LCD (zona de
// pulsación) y deja libres el USB-C acodado y el pasillo vertical del cable
torre_usb_y   = 166.5;          // centro Y (el cajeado acaba en y=162.2)
brida_top_fin = 55;             // fin de la banda superior tras esa columna
torres_xy = [                   // posiciones de las 4 torres (alzado)
    [ws_cx - ws_post_dx/2, ws_cy - ws_post_dy/2],   // inf. izda.  (24, 100)
    [ws_cx + ws_post_dx/2, ws_cy - ws_post_dy/2],   // inf. dcha. (140, 100)
    [ws_cx - ws_post_dx/2, ws_cy + ws_post_dy/2],   // sup. izda.  (24, 156)
    [ws_cx + ws_tal_dx/2,  torre_usb_y]];           // sup. dcha. (131, 166.5)

/* ==================== Mecanismos (pieza marco) ==================== */
intereje  = 74.4;               // medido, coincide con tornillos de amarre
mec_y     = alto_marco/2;       // 45
h2_cx     = ancho/2 - intereje/2;   // 44.8  (H2 a la izquierda)
lika_cx   = ancho/2 + intereje/2;   // 119.2 (Lika a la derecha)
h2_ventana = 56;                // módulo 55 + holgura (el módulo clipa a través)
lika_vw = 59;  lika_vh = 51;    // tecla 58 x 50 + holgura
tornillos_caja = 60;            // separación de tornillos de amarre por caja
// Medidas reales tomadas en la instalación (07-08-2026):
lika_cara   = 82;               // cara frontal del monoblock Lika
lika_cara_alt = 5;              // ... sobresale 5 de la pared (sin la tecla)
h2_placa_w  = 70;               // placa de pared del H2 (tornillos de cajetín VERTICALES)
h2_cara_alt = 11.2;             // cara frontal del módulo H2 sobre la pared
h2_asiento_alt = 4;             // pared -> reborde de la placa donde asienta la pestaña
// Amarre del marco: pestaña que clona el marco de fábrica del Aqara — queda
// emparedada entre el reborde de la placa y el módulo al atornillarlo a sus
// insertos (1,5 de hueco medido); las teclas tapan los tornillos.
h2_pest_e  = 1.0;               // espesor de la pestaña (= marco de fábrica medido)
h2_pest_ap = 54.5;              // abertura interior (= marco de fábrica medido)
h2_pest_muesca_w  = 8;          // muescas de paso de los clips del módulo:
h2_pest_muesca_p  = 0.9;        // ... 2 por lado a +-18 del centro de cada lado
h2_pest_muesca_off = 18;        //     — VERIFICAR contra el marco de fábrica
h2_falda_e = 2.4;               // falda que baja del frontal hasta la pestaña
pad_lika  = 6;                  // pads que asientan sobre la cara del monoblock
chaflan_frontal = 2;            // chaflán 45° de ambas ventanas (sin soportes)
rotulo_txt  = "EXPEGA";         // rótulo en bajorrelieve, banda inferior
rotulo_alt  = 6;                // altura de letra
rotulo_prof = 0.6;              // profundidad del grabado (3 capas de 0.2)
pest_z = fondo_marco - h2_asiento_alt - h2_pest_e;   // 7: cara frontal de la pestaña

/* ==================== Unión marco-cuerpo ==================== */
// Lengüetas traseras del marco (a ras de pared) que entran en bolsillos del
// cuerpo al colgarlo: mantienen las dos piezas coplanarias y retienen el
// borde superior del marco y el inferior del cuerpo contra la pared.
union_tabs = [[40, 20], [104, 20]];  // [x0, ancho]
union_ly  = 7;                  // solape vertical dentro del cuerpo
union_lz  = 6;                  // canto de la lengüeta (z local 6..12)
union_tol = 0.35;
// paso del cable 230 V del marco al canal (esquina superior izquierda)
cable_x0 = 4;  cable_x1 = 15;  cable_z = 6;   // canto de la muesca, desde pared

/* ==================== Canal 230 V (lateral izquierdo) ==================== */
canal_ancho = 13;
canal_pared = 2.4;
canal_x1 = pared + canal_ancho;              // 16: cara interna del canal

/* ==================== Zona superior ==================== */
y_sup0  = alto - alto_sup;                   // 166: inicio zona superior
apds_x  = 85;  apds_d = 5;
apds_y  = alto - 19;                         // 183
// rejilla del canto superior: celosía de rombos a 45° (v0.10.1)
celosia_paso = 6.5;             // paso del mallado
celosia_diag = 4.2;             // diagonal del rombo (barras de ~1.6 entre huecos)
rejilla_z0 = 8;  rejilla_z1 = 26;            // banda vertical de la rejilla
rejilla_bandas = [[26, 52], [78, 152]];      // [x0, x1] a ambos lados del tabique
tabique_x = 66;         // tabique 230 V: separa compartimento CA (izda.)
tabique_e = 2.4;
// Torretas de la PCB propia — PROVISIONALES hasta rutear la PCB
pcb_post_h = 5;
pcb_posts = [[36,174],[36,194],[150,174],[150,194]];
pcb_muesca_w = 26;      // paso de la PCB a través del tabique 230 V

/* ==================== Amarre a pared (zona pantalla) ==================== */
amarre_pared_y = 150;
amarre_pared_d = 4.5;   // tornillo + taco Ø4

/* ==================== Tapa 230 V ==================== */
tapa_tol = 0.4;
tapa_e   = 2.5;

// ---------------------------------------------------------------------------
assert(alto_marco + alto_pant + alto_sup == alto, "las zonas no suman el alto");
assert(h2_pest_ap < h2_ventana, "la pestaña debe cerrar por dentro de la ventana");
echo(str("Huella cuerpo: ", ancho, " x ", alto - alto_marco,
         " mm · marco: ", ancho, " x ", alto_marco, " mm"));

/* ==================== utilidades ==================== */
module rrect(w, h, r) { offset(r) offset(-r) square([w, h]); }

/* ==================== siluetas 2D ==================== */
module perfil_completo() { rrect(ancho, alto, r_esq); }
module perfil_cuerpo() {
    intersection() {
        rrect(ancho, alto, r_esq);
        translate([0, alto_marco]) square([ancho, alto - alto_marco]);
    }
}
module perfil_marco() {
    intersection() { rrect(ancho, alto, r_esq); square([ancho, alto_marco]); }
}

/* ========================================================================
   PIEZA CUERPO (y = 90..202, z = 0..32; frontal en z=0, pared en z=32)
   ======================================================================== */
module vaciado_cuerpo() {   // interior (trasera abierta hacia la pared)
    translate([0, 0, pared]) linear_extrude(fondo_cuerpo)
        intersection() {
            offset(-pared) perfil_completo();
            translate([0, alto_marco + pared]) square([ancho, alto]);
        }
}

module recortes_frontal() {
    // ventana de pantalla: el área activa (descentrada en el módulo) + margen
    translate([ws_cx + ws_act_off_x, ws_cy + ws_act_off_y, -eps])
        linear_extrude(pared + 2*eps)
            square([ws_act_w + 2*ws_vent_margen, ws_act_h + 2*ws_vent_margen], center = true);
    // bisel 45° de todo el labio (0.8): muere en el plano del cristal — la
    // transición caja->pantalla queda sin escalón (imprime sin soportes)
    translate([ws_cx + ws_act_off_x, ws_cy + ws_act_off_y, 0])
        chaflan_ventana(ws_act_w + 2*ws_vent_margen,
                        ws_act_h + 2*ws_vent_margen, ws_bisel);
    // asiento trasero del módulo (envolvente de cristal y PCB)
    translate([ws_cx, ws_cy, pared - ws_asiento_prof])
        linear_extrude(fondo_cuerpo)
            square([max(ws_w, ws_pcb_w) + ws_tol, max(ws_h, ws_pcb_h) + ws_tol], center = true);
    // ventana APDS
    translate([apds_x, apds_y, -eps]) cylinder(d = apds_d, h = pared + 2*eps);
}

// Rombos (cuadrados a 45°) en retícula al tresbolillo, solo los que caben
// enteros en la banda w x h. Impreso el frontal a la cama la banda queda
// vertical: aristas a 45° y vértice arriba — sin soportes ni puentes.
module celosia_2d(w, h) {
    a = celosia_diag/2;
    p = celosia_paso;
    for (j = [0 : floor((h - celosia_diag)/(p/2))],
         i = [0 : floor(w/p)]) {
        cx = a + i*p + (j % 2 == 0 ? 0 : p/2);
        cy = a + j*p/2;
        if (cx <= w - a)
            translate([cx, cy]) rotate(45)
                square(celosia_diag/sqrt(2), center = true);
    }
}

module rejillas() {
    // salida superior (canto): celosía a ambos lados del tabique
    for (b = rejilla_bandas)
        translate([b[0], alto + eps, rejilla_z0]) rotate([90, 0, 0])
            linear_extrude(pared + 2*eps)
                celosia_2d(b[1] - b[0], rejilla_z1 - rejilla_z0);
    // lateral derecho (respiración del sensor de temperatura)
    for (y = [174, 182, 190])
        translate([ancho - pared - eps, y, 8]) cube([pared + 2, 2, 18]);
}

/* ==================== sujeción de pantalla ==================== */
// El módulo entra por detrás y queda entre el labio frontal y la brida, que
// se rosca a sus separadores hembra. Las torres viven FUERA del cajeado, en
// las esquinas (las zonas medias de ambos laterales quedan libres para el
// USB-C acodado y los JST). Cima de torre = plano de las hembras (cristal +
// módulo + separador) menos la precarga que asienta el cristal en el labio.
ws_post_top = (pared - ws_asiento_prof) + ws_espesor + ws_hembra_h - brida_precarga;
module postes_pantalla() {
    for (t = torres_xy)
        translate([t[0], t[1], pared - eps])
            difference() {
                cylinder(d = ws_post_d, h = ws_post_top - pared + eps);
                translate([0, 0, 2]) cylinder(d = ws_post_taladro, h = ws_post_top);
            }
}

/* ==================== paredes interiores del cuerpo ==================== */
module paredes_interiores() {
    // tabique del canal 230 V (recorre todo el cuerpo)
    difference() {
        translate([canal_x1, alto_marco + pared, pared])
            cube([canal_pared, alto - alto_marco - 2*pared, fondo_cuerpo - pared]);
        // abertura del canal hacia el compartimento CA
        translate([canal_x1 - 1, 172, pared + 2]) cube([canal_pared + 2, 20, fondo_cuerpo]);
    }
    // suelo del compartimento CA (lo separa de la zona de pantalla)
    translate([canal_x1 + canal_pared, y_sup0, pared])
        cube([tabique_x - canal_x1 - canal_pared, pared, fondo_cuerpo - pared]);
    // tabique vertical 230 V con muesca de paso para la PCB
    difference() {
        translate([tabique_x, y_sup0, pared])
            cube([tabique_e, alto - y_sup0 - pared, fondo_cuerpo - pared]);
        translate([tabique_x - 1, y_sup0 + (alto_sup - pcb_muesca_w)/2, pared + pcb_post_h])
            cube([tabique_e + 2, pcb_muesca_w, 3]);
    }
}

/* ==================== torretas PCB propia y tapa 230 V ==================== */
module torretas_pcb() {
    for (p = pcb_posts)
        translate([p[0], p[1], pared - eps])
            difference() {
                cylinder(d = 7, h = pcb_post_h + eps);
                translate([0, 0, 1]) cylinder(d = 2.7, h = pcb_post_h + 1);
            }
}

module torretas_tapa230() {
    for (p = [[24, 171.5], [61, 196.5]])
        translate([p[0], p[1], pared - eps])
            difference() {
                cylinder(d = 8, h = fondo_cuerpo - pared - tapa_e + eps);
                translate([0, 0, 4]) cylinder(d = 2.7, h = fondo_cuerpo);
            }
}

/* ==================== amarre a pared (zona pantalla) ==================== */
module orejas_pared() {
    // [x0, ancho, offset del taladro]: solapan 2 mm dentro de tabique/pared
    for (p = [[canal_x1 + canal_pared - 2, 16, 9], [ancho - pared - 14, 16, 7]])
        translate([p[0], amarre_pared_y - 7, fondo_cuerpo - pared])
            difference() {
                cube([p[1], 14, pared]);
                translate([p[2], 7, -1]) cylinder(d = amarre_pared_d, h = pared + 2);
            }
}

/* ==================== unión con el marco ==================== */
module bolsillos_union() {   // reciben las lengüetas traseras del marco
    for (t = union_tabs)
        translate([t[0] - union_tol, alto_marco - eps,
                   fondo_cuerpo - union_lz - union_tol])
            cube([t[1] + 2*union_tol, pared + union_ly + union_tol + eps,
                  union_lz + union_tol + eps]);
}

module muesca_cable_cuerpo() {   // entrada del 230 V al canal, a ras de pared
    translate([cable_x0, alto_marco - eps, cable_z + fondo_cuerpo - fondo_marco])
        cube([cable_x1 - cable_x0, pared + 2, fondo_cuerpo]);
}

module cuerpo() {
    difference() {
        union() {
            difference() {
                linear_extrude(fondo_cuerpo) perfil_cuerpo();
                vaciado_cuerpo();
            }
            paredes_interiores();
            postes_pantalla();
            torretas_pcb();
            torretas_tapa230();
            orejas_pared();
        }
        recortes_frontal();
        rejillas();
        muesca_cable_cuerpo();
        bolsillos_union();
    }
}

/* ========================================================================
   PIEZA MARCO (y = 0..90, z LOCAL 0..12; montada, su frontal queda en z=20)
   Se imprime frontal a la cama, como el cuerpo.
   ======================================================================== */
module casco_marco() {
    difference() {
        linear_extrude(fondo_marco) perfil_marco();
        translate([0, 0, pared]) linear_extrude(fondo_marco)
            intersection() {
                offset(-pared) perfil_completo();
                square([ancho, alto_marco - pared]);
            }
    }
}

// Chaflán frontal a 45°: tronco que ensancha la ventana hacia el frente.
// Impreso frontal a la cama no necesita soportes (un rebaje plano sí).
module chaflan_ventana(w, h, c) {
    hull() {
        translate([0, 0, -eps]) linear_extrude(eps)
            square([w + 2*c, h + 2*c], center = true);
        translate([0, 0, c]) linear_extrude(eps)
            square([w, h], center = true);
    }
}

// Amarre del marco, clonando el marco de fábrica del Aqara: una falda baja
// del frontal alrededor de la ventana del H2 y termina en una pestaña de
// 1 mm con abertura 54.5 que asienta en el reborde de la placa (a 4 de
// pared) y queda emparedada al atornillar el módulo a sus insertos.
module falda_pestana_h2() {
    difference() {
        translate([h2_cx, mec_y, 0]) union() {
            // falda perimetral, del frontal al plano de la pestaña
            linear_extrude(pest_z + h2_pest_e)
                difference() {
                    square([h2_ventana + 2*h2_falda_e, h2_ventana + 2*h2_falda_e],
                           center = true);
                    square([h2_ventana, h2_ventana], center = true);
                }
            // pestaña emparedada (solo asoma 0.75 por dentro de la ventana)
            translate([0, 0, pest_z]) linear_extrude(h2_pest_e)
                difference() {
                    square([h2_ventana + 2*h2_falda_e, h2_ventana + 2*h2_falda_e],
                           center = true);
                    square([h2_pest_ap, h2_pest_ap], center = true);
                }
        }
        // muescas de paso de los clips del módulo — VERIFICAR contra el
        // marco de fábrica (2 por lado, a +-18 del centro de cada lado)
        for (r = [0, 90, 180, 270], s = [-1, 1])
            translate([h2_cx, mec_y, pared]) rotate([0, 0, r])
                translate([s*h2_pest_muesca_off,
                           h2_pest_ap/2 + h2_pest_muesca_p/2, 0])
                    linear_extrude(fondo_marco)
                        square([h2_pest_muesca_w, h2_pest_muesca_p + 2*eps + 1],
                               center = true);
    }
}

module pads_lika() {   // asientan sobre la cara 82x82 del monoblock (a 5 de pared)
    for (p = [[84, 8], [84, 76], [152, 8], [152, 76]])
        translate([p[0], p[1], pared - eps])
            cube([pad_lika, pad_lika, fondo_marco - lika_cara_alt - pared + eps]);
}

module lenguetas_union() {   // entran en los bolsillos del cuerpo, a ras de pared
    for (t = union_tabs)
        translate([t[0], alto_marco - pared, fondo_marco - union_lz])
            cube([t[1], pared + union_ly, union_lz]);
}

module recortes_marco() {
    // ventana módulo H2 (el módulo entra y se atornilla a través de ella)
    translate([h2_cx, mec_y, -eps])
        linear_extrude(pared + 2*eps) square([h2_ventana, h2_ventana], center = true);
    // ventana tecla Lika
    translate([lika_cx, mec_y, -eps])
        linear_extrude(pared + 2*eps) square([lika_vw, lika_vh], center = true);
    // chaflanes frontales: teclas del H2 basculando libres (su cara queda a
    // solo 0.8 del frontal) y tecla del Lika sin efecto pozo
    translate([h2_cx, mec_y, 0])
        chaflan_ventana(h2_ventana, h2_ventana, chaflan_frontal);
    translate([lika_cx, mec_y, 0])
        chaflan_ventana(lika_vw, lika_vh, chaflan_frontal);
    // muesca de salida del cable 230 V hacia el canal del cuerpo
    translate([cable_x0, alto_marco - pared - eps, cable_z])
        cube([cable_x1 - cable_x0, pared + 2*eps, fondo_marco]);
    // rótulo en bajorrelieve (impreso contra la cama sale nítido)
    translate([ancho/2, 10, -eps])
        linear_extrude(rotulo_prof + eps)
            text(rotulo_txt, size = rotulo_alt, halign = "center",
                 valign = "center", font = "Liberation Sans:style=Bold");
}

module marco() {
    difference() {
        union() {
            casco_marco();
            pads_lika();
            falda_pestana_h2();
            lenguetas_union();
        }
        recortes_marco();
    }
}

/* ==================== tapa 230 V ==================== */
// Se atornilla a sus dos torretas y aísla la fuente y el canal por la cara
// trasera. Imprimir plana aparte.
module tapa230() {
    w = tabique_x - canal_x1 - canal_pared - 2*tapa_tol;
    h = alto - y_sup0 - 2*pared - 2*tapa_tol;
    difference() {
        cube([w, h, tapa_e]);
        // taladros coincidentes con torretas_tapa230
        for (p = [[24, 171.5], [61, 196.5]])
            translate([p[0] - (canal_x1 + canal_pared + tapa_tol),
                       p[1] - (y_sup0 + pared + tapa_tol), -1])
                cylinder(d = 3.2, h = tapa_e + 2);
    }
}

/* ==================== brida de pantalla ==================== */
// v0.10: placa plana (3 mm) dibujada CENTRADA en coordenadas de alzado.
// Marco de dos bandas horizontales por los cantos sup./inf. de la placa
// (debajo solo hay botones y SD, <=3 mm de alto) unidas por dos puentes
// verticales retranqueados: el del lado JST pasa entre la ventana del FPC y
// los cuerpos de los conectores; el del lado USB salva los jumpers
// CAN/RS-485 (más altos que el plano de la brida) y cruza sobre los USB-C
// (bajos). Centro abierto: FPC libre y botones BOOT/RESET accesibles.
// M3 de máquina a las hembras (98x60) y M3 rosca-chapa a las torres (116x56).
module brida_silueta() {
    offset(2) offset(-2) union() {
        for (sy = [-1, 1])   // bandas horizontales; la superior acaba tras la
                             // columna de la hembra dcha. (pasillo del cable)
            translate([-brida_w/2, sy*brida_h/2 - (sy > 0 ? brida_franja : 0)])
                square([sy > 0 ? brida_w/2 + brida_top_fin : brida_w,
                        brida_franja]);
        for (p = [brida_puente_jst, brida_puente_usb])   // puentes verticales
            translate([p[0], -brida_h/2]) square([p[1] - p[0], brida_h]);
        for (t = torres_xy)   // lóbulos de los taladros de torre
            translate([t[0] - ws_cx, t[1] - ws_cy]) circle(d = brida_lobulo);
        // brazo corto de la banda superior al taladro de la torre subida
        translate([ws_tal_dx/2 - 5, brida_h/2 - brida_franja])
            square([10, torre_usb_y - ws_cy - brida_h/2 + brida_franja]);
    }
}

module brida_pantalla() {
    difference() {
        linear_extrude(brida_e) brida_silueta();
        // paso M3 hacia las hembras de la placa (98 x 60)
        for (sx = [-1, 1], sy = [-1, 1])
            translate([sx*ws_tal_dx/2, sy*ws_tal_dy/2, -1])
                cylinder(d = ws_hembra_taladro, h = brida_e + 2);
        // paso hacia las torres del cuerpo
        for (t = torres_xy)
            translate([t[0] - ws_cx, t[1] - ws_cy, -1])
                cylinder(d = 3.2, h = brida_e + 2);
    }
}

/* ==================== salida ==================== */
// Pasa del alzado (visto desde la habitación) a la geometría física real.
module espejo() { translate([ancho, 0, 0]) mirror([1, 0, 0]) children(); }

if (part == "cuerpo")  espejo() cuerpo();
if (part == "marco")   espejo() marco();
if (part == "tapa230") espejo() tapa230();
if (part == "brida")   espejo() translate([ws_cx, ws_cy, 0]) brida_pantalla();
if (part == "preview") espejo() {
    cuerpo();
    // marco en su posición de montaje (trasera común en z = fondo_cuerpo)
    color("khaki")
        translate([0, 0, fondo_cuerpo - fondo_marco]) marco();
    // tapa 230 V en su posición de montaje
    color("tomato", 0.6)
        translate([canal_x1 + canal_pared + tapa_tol, y_sup0 + pared + tapa_tol,
                   fondo_cuerpo - tapa_e])
            tapa230();
    // brida de pantalla en su posición de montaje (placa plana sobre las torres)
    color("steelblue", 0.6)
        translate([ws_cx, ws_cy, ws_post_top]) brida_pantalla();
}

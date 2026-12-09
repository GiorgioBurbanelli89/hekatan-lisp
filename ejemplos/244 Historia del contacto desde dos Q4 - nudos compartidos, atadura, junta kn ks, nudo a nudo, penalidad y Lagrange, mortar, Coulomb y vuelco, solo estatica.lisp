# Historia del contacto en elementos finitos desde dos Q4 - cada forma de unir 4 + 4 nudos, primero SOLO con el peso, después empujando de lado (estática)
#numerico

## 0 · De dónde se parte
#: **¿Qué sé?** Un Q4 (4 nudos, K = ∫BᵀDB t dA) y que dos elementos se juntan sumando sus rigideces en los nudos que comparten (Turner, Clough, Martin, Topp 1956).
#: **¿Qué quiero?** Ver cómo se UNEN dos Q4 apilados (suelo abajo, caja arriba): nudos compartidos, atadura, junta-material kn/ks (Goodman 1968), contacto nudo a nudo (1970-75), penalidad o Lagrange, mallas que no coinciden (nudo-segmento, mortar) y Coulomb.
#: **¿Qué exijo?** Estática y elástico lineal. PARTE 1: SOLO la gravedad. PARTE 2 (aparte): una fuerza F en el centro G que quiere deslizar o volcar la caja. La dinámica (caja que cae, pelota) va en otro video.
#: **¿Qué sale?** Con peso propio todas las uniones dan lo mismo: **98.1 N por nudo, 4.9 kPa, la caja baja 16.9631 nm**. La diferencia entre pegado y contacto aparece solo al empujar: desliza a **μW = 98.1 N**, vuelca a **W·b/h = 784.8 N**; pegada, nunca.

## 1 · El objeto: dos Q4 apilados
#: Suelo 0.4 × 0.1 m (E = 30 GPa, ν = 0, base empotrada) y caja de acero 0.4 × 0.1 m (E = 200 GPa, ρ = 5000 kg/m³), espesor t = 0.1 m, W = 196.2 N. Es el modelo de la parte 1 del video de la membrana. Los nudos de la unión: 4-5 (atrás) y 3-6 (adelante). Pasa el cursor:
#dibujo("Dos Q4: suelo (1 2 3 4) y caja (5 6 7 8), solo gravedad", ud = m, escala = auto, cotas = m, alto = 110)
#  empotramiento(0, 0, 0.4, 0, 3)
#  rect(0, 0, 0.4, 0.1, "gruesa")
#  rect(0, 0.1, 0.4, 0.1, "gruesa")
#  flecha(0.2, 0.32, 0.2, 0.16, "verde")
#  texto(0.22, 0.3, "W = 196.2 N", 2.4, "i")
#  texto(0.17, 0.04, "suelo", 2.4, "i")
#  texto(0.17, 0.14, "caja", 2.4, "i")
#  cota(0, -0.06, 0.4, -0.06, 0, "b = 0.4")
#  hover([0, 0.4, 0.4, 0, 0, 0.4, 0.4, 0], [0, 0, 0.1, 0.1, 0.1, 0.1, 0.2, 0.2], "nudo {#3:0} en ({#1:2}, {#2:2}) m", [1, 2, 3, 4, 5, 6, 7, 8], [0, 0, 0, 0, 0, 0, 0, 0])
#fin

## PARTE 1 · SOLO EL PESO
## 2 · El peso de cada nudo y lo que dice la estática
f_1 = Simplify{Integral{Integral{rho*gr*t*((1 - xi)*(1 - eta)/4)*a*hc/4 @ xi = -1 : 1} @ eta = -1 : 1}} @@(f₁ = ∫∫ρ g t N₁ det J dξ dη = ρ g t a h/4)
f_1n = 5000*9.81*0.1*0.4*0.1/4 @@(= 49.05 N = W/4)
N_W = Simplify{W/2} @@(2N − W = 0 → cada esquina carga W/2)
p_W = Simplify{2*(W/2)/(b*t)} @@(presión media = W/(b·t))
N_num = 196.2/2 @@(= 98.1 N)
p_num = 196.2/(0.4*0.1) @@(= 4905 Pa = 4.9 kPa)

## 3 · Avance 1 (1956): nudos compartidos
#: El nudo 5 ES el 4 y el 6 ES el 3. Con el peso: N = 98.1 N por nudo y la caja baja **16.9631 nm**. Con ν = 0 la fuerza de lado en la unión es **0**: con solo el peso, pegado o apoyado no se distinguen.
#: Corte 2D: desplazamiento vertical v del suelo [µm] (bilineal del Q4 con los nudos resueltos), x y [m]:
#map(-0.0163*(x/0.4)*(y/0.1) + -0.0163*(1 - x/0.4)*(y/0.1), [0 0.4], [0 0.1])
#: El objeto en 3D: suelo y caja extruidos (espesor 0.1 m), deformada ×2000, color = |v| [µm]. Arrastra y pasa el cursor:
#hide
X_q = [0, 0, 0; 0, 0, 0.0167; 0, 0, 0.0333; 0, 0, 0.05; 0, 0, 0.0666; 0, 0, 0.0833; 0, 0, 0.1; 0.0667, 0, 0; 0.0667, 0, 0.0167; 0.0667, 0, 0.0333; 0.0667, 0, 0.05; 0.0667, 0, 0.0666; 0.0667, 0, 0.0833; 0.0667, 0, 0.1; 0.1333, 0, 0; 0.1333, 0, 0.0167; 0.1333, 0, 0.0333; 0.1333, 0, 0.05; 0.1333, 0, 0.0666; 0.1333, 0, 0.0833; 0.1333, 0, 0.1; 0.2, 0, 0; 0.2, 0, 0.0167; 0.2, 0, 0.0333; 0.2, 0, 0.05; 0.2, 0, 0.0666; 0.2, 0, 0.0833; 0.2, 0, 0.1; 0.2667, 0, 0; 0.2667, 0, 0.0167; 0.2667, 0, 0.0333; 0.2667, 0, 0.05; 0.2667, 0, 0.0666; 0.2667, 0, 0.0833; 0.2667, 0, 0.1; 0.3333, 0, 0; 0.3333, 0, 0.0167; 0.3333, 0, 0.0333; 0.3333, 0, 0.05; 0.3333, 0, 0.0666; 0.3333, 0, 0.0833; 0.3333, 0, 0.1; 0.4, 0, 0; 0.4, 0, 0.0167; 0.4, 0, 0.0333; 0.4, 0, 0.05; 0.4, 0, 0.0666; 0.4, 0, 0.0833; 0.4, 0, 0.1; 0, 0.1, 0; 0, 0.1, 0.0167; 0, 0.1, 0.0333; 0, 0.1, 0.05; 0, 0.1, 0.0666; 0, 0.1, 0.0833; 0, 0.1, 0.1; 0.0667, 0.1, 0; 0.0667, 0.1, 0.0167; 0.0667, 0.1, 0.0333; 0.0667, 0.1, 0.05; 0.0667, 0.1, 0.0666; 0.0667, 0.1, 0.0833; 0.0667, 0.1, 0.1; 0.1333, 0.1, 0; 0.1333, 0.1, 0.0167; 0.1333, 0.1, 0.0333; 0.1333, 0.1, 0.05; 0.1333, 0.1, 0.0666; 0.1333, 0.1, 0.0833; 0.1333, 0.1, 0.1; 0.2, 0.1, 0; 0.2, 0.1, 0.0167; 0.2, 0.1, 0.0333; 0.2, 0.1, 0.05; 0.2, 0.1, 0.0666; 0.2, 0.1, 0.0833; 0.2, 0.1, 0.1; 0.2667, 0.1, 0; 0.2667, 0.1, 0.0167; 0.2667, 0.1, 0.0333; 0.2667, 0.1, 0.05; 0.2667, 0.1, 0.0666; 0.2667, 0.1, 0.0833; 0.2667, 0.1, 0.1; 0.3333, 0.1, 0; 0.3333, 0.1, 0.0167; 0.3333, 0.1, 0.0333; 0.3333, 0.1, 0.05; 0.3333, 0.1, 0.0666; 0.3333, 0.1, 0.0833; 0.3333, 0.1, 0.1; 0.4, 0.1, 0; 0.4, 0.1, 0.0167; 0.4, 0.1, 0.0333; 0.4, 0.1, 0.05; 0.4, 0.1, 0.0666; 0.4, 0.1, 0.0833; 0.4, 0.1, 0.1; 0, 0, 0.1; 0, 0, 0.1166; 0, 0, 0.1333; 0, 0, 0.15; 0, 0, 0.1666; 0, 0, 0.1833; 0, 0, 0.2; 0.0667, 0, 0.1; 0.0667, 0, 0.1166; 0.0667, 0, 0.1333; 0.0667, 0, 0.15; 0.0667, 0, 0.1666; 0.0667, 0, 0.1833; 0.0667, 0, 0.2; 0.1333, 0, 0.1; 0.1333, 0, 0.1166; 0.1333, 0, 0.1333; 0.1333, 0, 0.15; 0.1333, 0, 0.1666; 0.1333, 0, 0.1833; 0.1333, 0, 0.2; 0.2, 0, 0.1; 0.2, 0, 0.1166; 0.2, 0, 0.1333; 0.2, 0, 0.15; 0.2, 0, 0.1666; 0.2, 0, 0.1833; 0.2, 0, 0.2; 0.2667, 0, 0.1; 0.2667, 0, 0.1166; 0.2667, 0, 0.1333; 0.2667, 0, 0.15; 0.2667, 0, 0.1666; 0.2667, 0, 0.1833; 0.2667, 0, 0.2; 0.3333, 0, 0.1; 0.3333, 0, 0.1166; 0.3333, 0, 0.1333; 0.3333, 0, 0.15; 0.3333, 0, 0.1666; 0.3333, 0, 0.1833; 0.3333, 0, 0.2; 0.4, 0, 0.1; 0.4, 0, 0.1166; 0.4, 0, 0.1333; 0.4, 0, 0.15; 0.4, 0, 0.1666; 0.4, 0, 0.1833; 0.4, 0, 0.2; 0, 0.1, 0.1; 0, 0.1, 0.1166; 0, 0.1, 0.1333; 0, 0.1, 0.15; 0, 0.1, 0.1666; 0, 0.1, 0.1833; 0, 0.1, 0.2; 0.0667, 0.1, 0.1; 0.0667, 0.1, 0.1166; 0.0667, 0.1, 0.1333; 0.0667, 0.1, 0.15; 0.0667, 0.1, 0.1666; 0.0667, 0.1, 0.1833; 0.0667, 0.1, 0.2; 0.1333, 0.1, 0.1; 0.1333, 0.1, 0.1166; 0.1333, 0.1, 0.1333; 0.1333, 0.1, 0.15; 0.1333, 0.1, 0.1666; 0.1333, 0.1, 0.1833; 0.1333, 0.1, 0.2; 0.2, 0.1, 0.1; 0.2, 0.1, 0.1166; 0.2, 0.1, 0.1333; 0.2, 0.1, 0.15; 0.2, 0.1, 0.1666; 0.2, 0.1, 0.1833; 0.2, 0.1, 0.2; 0.2667, 0.1, 0.1; 0.2667, 0.1, 0.1166; 0.2667, 0.1, 0.1333; 0.2667, 0.1, 0.15; 0.2667, 0.1, 0.1666; 0.2667, 0.1, 0.1833; 0.2667, 0.1, 0.2; 0.3333, 0.1, 0.1; 0.3333, 0.1, 0.1166; 0.3333, 0.1, 0.1333; 0.3333, 0.1, 0.15; 0.3333, 0.1, 0.1666; 0.3333, 0.1, 0.1833; 0.3333, 0.1, 0.2; 0.4, 0.1, 0.1; 0.4, 0.1, 0.1166; 0.4, 0.1, 0.1333; 0.4, 0.1, 0.15; 0.4, 0.1, 0.1666; 0.4, 0.1, 0.1833; 0.4, 0.1, 0.2]
S_q = [1, 8, 9, 2; 2, 9, 10, 3; 3, 10, 11, 4; 4, 11, 12, 5; 5, 12, 13, 6; 6, 13, 14, 7; 8, 15, 16, 9; 9, 16, 17, 10; 10, 17, 18, 11; 11, 18, 19, 12; 12, 19, 20, 13; 13, 20, 21, 14; 15, 22, 23, 16; 16, 23, 24, 17; 17, 24, 25, 18; 18, 25, 26, 19; 19, 26, 27, 20; 20, 27, 28, 21; 22, 29, 30, 23; 23, 30, 31, 24; 24, 31, 32, 25; 25, 32, 33, 26; 26, 33, 34, 27; 27, 34, 35, 28; 29, 36, 37, 30; 30, 37, 38, 31; 31, 38, 39, 32; 32, 39, 40, 33; 33, 40, 41, 34; 34, 41, 42, 35; 36, 43, 44, 37; 37, 44, 45, 38; 38, 45, 46, 39; 39, 46, 47, 40; 40, 47, 48, 41; 41, 48, 49, 42; 50, 57, 58, 51; 51, 58, 59, 52; 52, 59, 60, 53; 53, 60, 61, 54; 54, 61, 62, 55; 55, 62, 63, 56; 57, 64, 65, 58; 58, 65, 66, 59; 59, 66, 67, 60; 60, 67, 68, 61; 61, 68, 69, 62; 62, 69, 70, 63; 64, 71, 72, 65; 65, 72, 73, 66; 66, 73, 74, 67; 67, 74, 75, 68; 68, 75, 76, 69; 69, 76, 77, 70; 71, 78, 79, 72; 72, 79, 80, 73; 73, 80, 81, 74; 74, 81, 82, 75; 75, 82, 83, 76; 76, 83, 84, 77; 78, 85, 86, 79; 79, 86, 87, 80; 80, 87, 88, 81; 81, 88, 89, 82; 82, 89, 90, 83; 83, 90, 91, 84; 85, 92, 93, 86; 86, 93, 94, 87; 87, 94, 95, 88; 88, 95, 96, 89; 89, 96, 97, 90; 90, 97, 98, 91; 7, 14, 63, 56; 1, 8, 57, 50; 14, 21, 70, 63; 8, 15, 64, 57; 21, 28, 77, 70; 15, 22, 71, 64; 28, 35, 84, 77; 22, 29, 78, 71; 35, 42, 91, 84; 29, 36, 85, 78; 42, 49, 98, 91; 36, 43, 92, 85; 1, 2, 51, 50; 43, 44, 93, 92; 2, 3, 52, 51; 44, 45, 94, 93; 3, 4, 53, 52; 45, 46, 95, 94; 4, 5, 54, 53; 46, 47, 96, 95; 5, 6, 55, 54; 47, 48, 97, 96; 6, 7, 56, 55; 48, 49, 98, 97; 99, 106, 107, 100; 100, 107, 108, 101; 101, 108, 109, 102; 102, 109, 110, 103; 103, 110, 111, 104; 104, 111, 112, 105; 106, 113, 114, 107; 107, 114, 115, 108; 108, 115, 116, 109; 109, 116, 117, 110; 110, 117, 118, 111; 111, 118, 119, 112; 113, 120, 121, 114; 114, 121, 122, 115; 115, 122, 123, 116; 116, 123, 124, 117; 117, 124, 125, 118; 118, 125, 126, 119; 120, 127, 128, 121; 121, 128, 129, 122; 122, 129, 130, 123; 123, 130, 131, 124; 124, 131, 132, 125; 125, 132, 133, 126; 127, 134, 135, 128; 128, 135, 136, 129; 129, 136, 137, 130; 130, 137, 138, 131; 131, 138, 139, 132; 132, 139, 140, 133; 134, 141, 142, 135; 135, 142, 143, 136; 136, 143, 144, 137; 137, 144, 145, 138; 138, 145, 146, 139; 139, 146, 147, 140; 148, 155, 156, 149; 149, 156, 157, 150; 150, 157, 158, 151; 151, 158, 159, 152; 152, 159, 160, 153; 153, 160, 161, 154; 155, 162, 163, 156; 156, 163, 164, 157; 157, 164, 165, 158; 158, 165, 166, 159; 159, 166, 167, 160; 160, 167, 168, 161; 162, 169, 170, 163; 163, 170, 171, 164; 164, 171, 172, 165; 165, 172, 173, 166; 166, 173, 174, 167; 167, 174, 175, 168; 169, 176, 177, 170; 170, 177, 178, 171; 171, 178, 179, 172; 172, 179, 180, 173; 173, 180, 181, 174; 174, 181, 182, 175; 176, 183, 184, 177; 177, 184, 185, 178; 178, 185, 186, 179; 179, 186, 187, 180; 180, 187, 188, 181; 181, 188, 189, 182; 183, 190, 191, 184; 184, 191, 192, 185; 185, 192, 193, 186; 186, 193, 194, 187; 187, 194, 195, 188; 188, 195, 196, 189; 105, 112, 161, 154; 99, 106, 155, 148; 112, 119, 168, 161; 106, 113, 162, 155; 119, 126, 175, 168; 113, 120, 169, 162; 126, 133, 182, 175; 120, 127, 176, 169; 133, 140, 189, 182; 127, 134, 183, 176; 140, 147, 196, 189; 134, 141, 190, 183; 99, 100, 149, 148; 141, 142, 191, 190; 100, 101, 150, 149; 142, 143, 192, 191; 101, 102, 151, 150; 143, 144, 193, 192; 102, 103, 152, 151; 144, 145, 194, 193; 103, 104, 153, 152; 145, 146, 195, 194; 104, 105, 154, 153; 146, 147, 196, 195]
B_q = [1, 2] 'una arista (el visor pide barras)
w_q = [0; 0.0027; 0.0054; 0.0082; 0.0109; 0.0136; 0.0163; 0; 0.0027; 0.0054; 0.0082; 0.0109; 0.0136; 0.0163; 0; 0.0027; 0.0054; 0.0082; 0.0109; 0.0136; 0.0163; 0; 0.0027; 0.0054; 0.0082; 0.0109; 0.0136; 0.0163; 0; 0.0027; 0.0054; 0.0082; 0.0109; 0.0136; 0.0163; 0; 0.0027; 0.0054; 0.0082; 0.0109; 0.0136; 0.0163; 0; 0.0027; 0.0054; 0.0082; 0.0109; 0.0136; 0.0163; 0; 0.0027; 0.0054; 0.0082; 0.0109; 0.0136; 0.0163; 0; 0.0027; 0.0054; 0.0082; 0.0109; 0.0136; 0.0163; 0; 0.0027; 0.0054; 0.0082; 0.0109; 0.0136; 0.0163; 0; 0.0027; 0.0054; 0.0082; 0.0109; 0.0136; 0.0163; 0; 0.0027; 0.0054; 0.0082; 0.0109; 0.0136; 0.0163; 0; 0.0027; 0.0054; 0.0082; 0.0109; 0.0136; 0.0163; 0; 0.0027; 0.0054; 0.0082; 0.0109; 0.0136; 0.0163; 0.0163; 0.0166; 0.0168; 0.017; 0.0172; 0.0174; 0.0176; 0.0163; 0.0166; 0.0168; 0.017; 0.0172; 0.0174; 0.0176; 0.0163; 0.0166; 0.0168; 0.017; 0.0172; 0.0174; 0.0176; 0.0163; 0.0166; 0.0168; 0.017; 0.0172; 0.0174; 0.0176; 0.0163; 0.0166; 0.0168; 0.017; 0.0172; 0.0174; 0.0176; 0.0163; 0.0166; 0.0168; 0.017; 0.0172; 0.0174; 0.0176; 0.0163; 0.0166; 0.0168; 0.017; 0.0172; 0.0174; 0.0176; 0.0163; 0.0166; 0.0168; 0.017; 0.0172; 0.0174; 0.0176; 0.0163; 0.0166; 0.0168; 0.017; 0.0172; 0.0174; 0.0176; 0.0163; 0.0166; 0.0168; 0.017; 0.0172; 0.0174; 0.0176; 0.0163; 0.0166; 0.0168; 0.017; 0.0172; 0.0174; 0.0176; 0.0163; 0.0166; 0.0168; 0.017; 0.0172; 0.0174; 0.0176; 0.0163; 0.0166; 0.0168; 0.017; 0.0172; 0.0174; 0.0176; 0.0163; 0.0166; 0.0168; 0.017; 0.0172; 0.0174; 0.0176] '|v| [µm]
q_q = [0, 0]
#show
#modelo3d(X_q, S_q, B_q, w_q, q_q)

## 4 · Avance 2: dos nudos y una atadura (tie), con un multiplicador λ
#: **Qué es «variacional»:** una canica en el fondo de un tazón; si la muevo un poquito (δ), la energía no cambia. El equilibrio es igual: si muevo un poquito la deformada, la energía total Π no cambia → su derivada es cero (trabajo interno = trabajo externo para todo δu pequeño).
#: Modelo de 1 resorte k (el suelo) bajo el nudo a, carga P en el nudo b de la caja y la regla u_b − u_a = 0 multiplicada por λ:
Pi_t = Simplify{k*ua^2/2 - P*ub + la*(ub - ua)} @@(Π con la atadura)
dPa = Simplify{Diff{k*ua^2/2 - P*ub + la*(ub - ua) @ ua}} @@(∂Π/∂u_a = 0)
dPb = Simplify{Diff{k*ua^2/2 - P*ub + la*(ub - ua) @ ub}} @@(∂Π/∂u_b = 0 → λ = P)
dPl = Simplify{Diff{k*ua^2/2 - P*ub + la*(ub - ua) @ la}} @@(∂Π/∂λ = 0 → la regla)
#: λ es la fuerza que cruza la unión. En los dos Q4: **λ = 98.1 N** por nudo, igual que el avance 1.

## 5 · Avance 3 (1968): la junta de espesor cero, la unión como MATERIAL (Goodman, Taylor, Brekke)
#: σ_n = k_n·δ_n, τ = k_s·δ_s con δ = u_arriba − u_abajo interpolado con N₁ = 1 − x/L, N₂ = x/L:
kj11 = Simplify{t*kn*Integral{(1 - x/L)^2 @ x = 0 : L}} @@(k₁₁ = k_n L t/3)
kj12 = Simplify{t*kn*Integral{(1 - x/L)*(x/L) @ x = 0 : L}} @@(k₁₂ = k_n L t/6)
d_j = Simplify{W/(kn*L*t)} @@(δ_n = W/(k_n L t))
#: k_n = 10¹²: δ = 4.9e-06 mm (como pegado) · k_n = 10⁷: δ = **0.4905 mm** · k_n = 0: la caja flota (matriz singular). Con peso todo comprime: una junta solo a compresión da lo mismo.
#: La ley de la junta (2D): pegada (tira y empuja) y de contacto (solo compresión). δ_n (x) y σ_n relativos:
#fplot(pegada = -x, contacto = -(x - abs(x))/2, [-1 1])

## 6 · Avance 4 (1970-75): contacto nudo a nudo (Wilson y Parsons, Chan y Tuba, Francavilla y Zienkiewicz)
#: Suponer qué nudos tocan → resolver → revisar (N ≥ 0) → repetir. Con el peso: N = [98.1, 98.1] ≥ 0 en la **vuelta 1**: listo (todo comprime).

## 7 · Avance 5: penalidad (resorte k) contra Lagrange (incógnita)
g_pen = Simplify{N/k} @@(N = k·g → penetración g = N/k)
g6 = 98.1/10^6*1000 @@(k = 10⁶ N/m → g = 0.0981 mm)
g10 = 98.1/10^10*1000 @@(k = 10¹⁰ → 9.81·10⁻⁶ mm)
#: Lagrange: g = 0 exacto y λ = 98.1 N. Simo y Laursen (1992): Lagrange aumentado λ ← λ + k·g. (La penalidad en impacto, Hallquist 1985: video de dinámica.)

## 8 · Avance 6: mallas que no coinciden (nudo contra segmento, mortar) — caja corrida 0.1 m
xi_5 = Simplify{x5/L} @@(el nudo 5 sobre el segmento 4-3: ξ = x₅/L)
R_3 = Simplify{W*(xG - x5)/(x3 - x5)} @@(dos pasadas: reacción en la esquina del suelo)
R3n = 196.2*(0.3 - 0.1)/(0.4 - 0.1) @@(= 130.8 N; R₅ = 65.4 N)
m_5 = Integral{(0.5 - x)/0.4 @ x = 0.1 : 0.4} @@(mortar: ∫N₅ en el tramo que se toca = 3/16)
m_6 = Integral{(x - 0.1)/0.4 @ x = 0.1 : 0.4} @@(∫N₆ = 9/80)

## 9 · Primera lección
#: Con gravedad sola, todas las uniones dan **98.1 N por nudo, 4.9 kPa y ~17 nm** (la junta blanda 10⁷: 490.517 µm). La unión siempre está comprimida: **pegado = contacto**. La diferencia aparece solo cuando algo intenta SEPARAR o DESLIZAR → parte 2.

## PARTE 2 · EMPUJAR LA CAJA DE LADO (estática)
## 10 · Coulomb en la junta (1785): pega si |T| ≤ μN; si no, desliza con T = μN
F_desl = Simplify{mu*W} @@(toda la caja desliza a F = μW)
F_desl_n = 0.5*196.2 @@(μ = 0.5 → 98.1 N)
#: El nudo de atrás (menos apretado) desliza primero, a **F = 79.3618 N**. Pegada con nudos compartidos: nunca desliza. Límites μN de cada nudo (2D), F [N]:
#fplot(limite_atras = 0.5*(98.1 - x/8), limite_adelante = 0.5*(98.1 + x/8), [0 100])

## 11 · Empujar más sin deslizar: el nudo de atrás se abre (conjunto activo) y vuelca
N_r = Simplify{(b*W - F*h)/(2*b)} @@(N del nudo de atrás, momentos respecto del de adelante)
F_v = Simplify{W*b/h} @@(N_r = 0 → F = W b/h)
F_vn = 196.2*0.4/0.1 @@(= 784.8 N)
#: F = 600: N = [23.1, 173.1] (ambos empujan) · F = 1000: N_atrás = -26.9 (tira): pegada aguanta y no vuelca; con contacto se abre → un solo nudo → sin equilibrio: **vuelca**. N [N] contra F [N]:
#fplot(N_atras = 98.1 - x/8, N_adelante = 98.1 + x/8, [0 1000])

## Referencias
#: Turner, Clough, Martin, Topp 1956, J. Aeronaut. Sci. 23, 805–823, doi 10.2514/8.3664 · Goodman, Taylor, Brekke 1968, J. Soil Mech. Found. Div. ASCE 94(SM3), 637–659, doi 10.1061/JSFEAQ.0001133 · Wilson y Parsons 1970, IJNME 2, 387–395, doi 10.1002/nme.1620020307 · Chan y Tuba 1971, Int. J. Mech. Sci. 13 · Francavilla y Zienkiewicz 1975, IJNME 9, 913–924, doi 10.1002/nme.1620090410 · Hallquist, Goudreau, Benson 1985, CMAME 51, 107–137, doi 10.1016/0045-7825(85)90030-1 · Simo y Laursen 1992, Comput. Struct. 42, doi 10.1016/0045-7949(92)90540-G · Puso y Laursen 2004, CMAME 193, 601–629, doi 10.1016/j.cma.2003.10.010 · Coulomb 1785, Mém. math. phys. t. X · Wriggers, Computational Contact Mechanics, 2.ª ed., Springer 2006, doi 10.1007/978-3-540-32609-0.

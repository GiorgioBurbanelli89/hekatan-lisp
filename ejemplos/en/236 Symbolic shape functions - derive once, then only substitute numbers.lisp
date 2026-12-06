# Symbolic shape functions: derive once, then only substitute numbers
#: **Idea.** Symbolic computation is not only “for pretty formulas”. If the shape functions, the B matrix and the stiffness k are derived **with letters** and simplified, you get a **ready-made formula for the result**. For any new case (another E, A, L, P) nothing is integrated or solved again: the numbers are just **substituted** into the formula.
#: **Why it matters to an engineer.** A usual numerical program recomputes the integral with Gauss points and solves the system again for every element and every case. The symbolic path does that work **once**; after that the calculation is one line of substitution that can be checked by hand.

## 1 · The object: a bar made of one quadratic element
#dibujo("Bar of length L = 2 m, fixed at the left, axial force P at the right end; one element with three nodes: 1 (x = 0), 2 (x = L/2), 3 (x = L)", ud = m, escala = auto, cotas = m, alto = 130)
#  achurado(-0.3, -0.5, 0.3, 1.0, "suelo")
#  linea(0, -0.5, 0, 0.5, "gruesa")
#  rect(0, -0.12, 2, 0.24, "gruesa")
#  circulo(0, 0, 0.06)
#  circulo(1, 0, 0.06)
#  circulo(2, 0, 0.06)
#  texto(0.1, 0.3, "1", 3, "c")
#  texto(1, 0.3, "2", 3, "c")
#  texto(2, 0.3, "3", 3, "c")
#  flecha(2.05, 0, 2.7, 0, "gruesa rojo")
#  texto(2.45, 0.25, "P", 3, "c")
#  cota(0, -0.8, 2, -0.8, -0.2, "L = 2.00 m")
#fin
#: Node 1 is fixed (u₁ = 0) and the force P acts at node 3. Inside the element, the displacement u(x) comes from the three nodal values through the **shape functions**.

## 2 · Shape functions (Lagrange): the engine derives them
#: We use the natural coordinate ξ from −1 to +1 (nodes at ξ = −1, 0, +1). The shape function of node i is 1 at its node and 0 at the others:
N_1 = Expand{(xi - 0)*(xi - 1)/((-1 - 0)*(-1 - 1))} @@(node 1, ξ = −1)
N_2 = Expand{(xi + 1)*(xi - 1)/((0 + 1)*(0 - 1))} @@(node 2, ξ = 0)
N_3 = Expand{(xi + 1)*(xi - 0)/((1 + 1)*(1 - 0))} @@(node 3, ξ = +1)
sumN = Simplify{xi*(xi - 1)/2 + (1 - xi^2) + xi*(xi + 1)/2} @@(they add up to 1: rigid motion is reproduced exactly)

## 3 · The B matrix and the stiffness: also with letters
#: The strain is ε = du/dx. Since x = (1 + ξ)·L/2, d/dx = (2/L)·d/dξ. The derivatives of the shape functions with respect to ξ are ξ − ½, −2ξ, ξ + ½:
B = Simplify{[xi - 1/2, -2*xi, xi + 1/2]*(2/L)} @@(B = dN/dx, written as a 3×1 column)
#: B is written as a column, so the stiffness is k = ∫ B·E·A·Bᵀ dx. Changing to ξ, dx = (L/2)·dξ. The engine takes the integral **exactly**, without Gauss points:
k = Simplify{Integral{E*A*(L/2)*B*transpose(B) @ xi = -1 : 1}} @@(k = EA/(3L)·[7 −8 1; −8 16 −8; 1 −8 7])
#: It is a **formula**, not a pile of numbers: you can see that the stiffness grows with EA and drops with L.

## 4 · The solution also with letters
#: Node 1 is fixed, so the first row and column are struck out. A 2×2 system for u₂ and u₃ remains:
K_r = Simplify{E*A/(3*L)*[16, -8; -8, 7]} @@(stiffness without the fixed node)
u_r = Simplify{inv(E*A/(3*L)*[16, -8; -8, 7])*[0; P]} @@([u₂; u₃] = [PL/(2EA); PL/(EA)])
#: The result is **u₃ = P·L/(E·A)**, the exact answer of strength of materials. The quadratic element gives it exactly, and we see it **with letters**, not because some numbers happen to match.

## 5 · Numbers: substitution only
#: Now a specific bar: steel E = 200 GPa, area A = 10 cm², length L = 2 m, force P = 50 kN. Nothing is integrated or solved: we **substitute** into the formulas of section 4:
E = 200000000'kN/m^2' @@(modulus of elasticity: 200 GPa)
A = 0.001'm^2' @@(area: 10 cm²)
L = 2'm' @@(length)
P = 50'kN' @@(axial force)
u_3 = P*L/(E*A) @@(end displacement: PL/(EA))
u_3 ='mm @@(the same in millimetres)
u_2 = P*L/(2*E*A) @@(mid-point displacement: PL/(2EA))
u_2 ='mm @@(the same in millimetres)
sigma = P/A @@(stress in the bar)
sigma ='MPa @@(the same in megapascals)
#: **Hand check.** u₃ = 50·2/(2·10⁸·0.001) = 100/200 000 = 0.0005 m = **0.5 mm**; σ = 50/0.001 = 50 000 kN/m² = **50 MPa**.
#: Another case (for example L = 4 m or P = 80 kN) is again a single substitution into the same formula. A numerical program would assemble k again, integrate with Gauss and solve the system.

## 6 · Charts: shape functions (2D) and the result as a surface (3D)
#: The three shape functions of the element: each one is 1 at its node and 0 at the other two:
#fplot(N1 = xi*(xi - 1)/2, N2 = 1 - xi^2, N3 = xi*(xi + 1)/2, [-1 1])
#: The formula u₃ = P·L/(E·A) gives the whole **surface** of results at once: length L (1…6 m) on one axis, force P (0…100 kN) on the other, and the height is the end displacement in mm (EA = 200 000 kN). Every point is a substitution, with no new calculation:
#surf(y*x/200000*1000, [1 6], [0 100])

## 7 · Summary
#: Symbolic derivation is not “a toy for formulas”. It gives the **closed-form result**: k = EA/(3L)·[…], u₃ = PL/(EA). After that, any numerical calculation is a substitution you can see and check by hand, not a black box with Gauss points. The same path works for beams, plates and shells: derive once, then the numbers.

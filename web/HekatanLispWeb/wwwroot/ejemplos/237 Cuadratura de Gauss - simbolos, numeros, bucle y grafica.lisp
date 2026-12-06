# Cuadratura de Gauss: símbolos, números, bucle y gráfica
#numerico
#: **Idea.** Una integral se puede sacar **exacta con símbolos** o **aproximarla con números**: la cuadratura de Gauss evalúa la función en unos pocos puntos ξᵢ y suma f(ξᵢ) multiplicada por su peso wᵢ. Con 3 puntos es **exacta** para polinomios de hasta grado 5. Aquí se ve todo: la integral simbólica, de dónde salen los puntos, el **bucle** que suma y la **gráfica**.

## 1 · La integral exacta, con símbolos
#: La función que integramos entre −1 y 1:
f(x) = x^4 + 2*x^2 + 1
I_e = Integral{x^4 + 2*x^2 + 1 @ x = -1 : 1} @@(la integral exacta: 2/5 + 4/3 + 2 = 56/15)

## 2 · Los puntos de Gauss salen del polinomio de Legendre
#: Los 3 puntos son las raíces del polinomio de Legendre de grado 3. El motor lo factoriza y despeja:
P_3 = Simplify{(5*x^3 - 3*x)/2} @@(P₃(x) = (5x³ − 3x)/2 = x·(5x² − 3)/2: una raíz es x = 0)
r_2 = Despejar{5*x^2 - 3 = 0 @ x} @@(las otras dos: x = ±√(3/5))

## 3 · Puntos y pesos (números)
xi = [-sqrt(3/5), 0, sqrt(3/5)] @@(puntos de Gauss ξᵢ)
w = [5/9, 8/9, 5/9] @@(pesos wᵢ: suman 2, el largo del intervalo)
s_w = w(1) + w(2) + w(3) @@(comprobación: Σ wᵢ = 2)

## 4 · El bucle: G = Σ wᵢ·f(ξᵢ)
G = 0
for i = 1:3
  G = G + w(i)*f(xi(i))
end
G @@(Gauss con 3 puntos)
e_3 = abs(G - 56/15) @@(error frente a la exacta: 0, porque el grado 4 ≤ 5)

## 5 · Con 2 puntos ya no alcanza
#: Con 2 puntos (ξ = ±1/√3, pesos 1) la regla es exacta solo hasta grado 3; x⁴ deja un error:
x_2 = [-1/sqrt(3), 1/sqrt(3)] @@(puntos de Gauss con n = 2)
G_2 = 0
for i = 1:2
  G_2 = G_2 + f(x_2(i))
end
G_2 @@(Gauss con 2 puntos)
e_2 = abs(G_2 - 56/15) @@(error con 2 puntos: 8/45 ≈ 0.178)

## 6 · Gráfica: la función y los 3 puntos de Gauss
#: La curva f(x) y los puntos (ξᵢ, f(ξᵢ)) donde Gauss la evalúa. Pasa el cursor para leer los valores:
#fplot(f = x^4 + 2*x^2 + 1, xi_1 = [-0.774597 2.56], xi_2 = [0 1], xi_3 = [0.774597 2.56], [-1 1])
#: Solo con esos 3 valores, cada uno por su peso, sale el área exacta 56/15 = 3.7333.

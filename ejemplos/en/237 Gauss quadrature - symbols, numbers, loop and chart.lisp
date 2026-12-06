# Gauss quadrature: symbols, numbers, loop and chart
#numerico
#: **Idea.** An integral can be found **exactly with symbols** or **approximated with numbers**: Gauss quadrature evaluates the function at a few points ξᵢ and adds f(ξᵢ) times its weight wᵢ. With 3 points it is **exact** for polynomials up to degree 5. Everything is here: the symbolic integral, where the points come from, the **loop** that adds them and the **chart**.

## 1 · The exact integral, with symbols
#: The function we integrate from −1 to 1:
f(x) = x^4 + 2*x^2 + 1
I_e = Integral{x^4 + 2*x^2 + 1 @ x = -1 : 1} @@(the exact integral: 2/5 + 4/3 + 2 = 56/15)

## 2 · The Gauss points come from the Legendre polynomial
#: The 3 points are the roots of the degree-3 Legendre polynomial. The engine simplifies and solves it:
P_3 = Simplify{(5*x^3 - 3*x)/2} @@(P₃(x) = (5x³ − 3x)/2 = x·(5x² − 3)/2: one root is x = 0)
r_2 = Despejar{5*x^2 - 3 = 0 @ x} @@(the other two: x = ±√(3/5))

## 3 · Points and weights (numbers)
xi = [-sqrt(3/5), 0, sqrt(3/5)] @@(Gauss points ξᵢ)
w = [5/9, 8/9, 5/9] @@(weights wᵢ: they add up to 2, the interval length)
s_w = w(1) + w(2) + w(3) @@(check: Σ wᵢ = 2)

## 4 · The loop: G = Σ wᵢ·f(ξᵢ)
G = 0
for i = 1:3
  G = G + w(i)*f(xi(i))
end
G @@(Gauss with 3 points)
e_3 = abs(G - 56/15) @@(error versus the exact value: 0, because degree 4 ≤ 5)

## 5 · Two points are not enough
#: With 2 points (ξ = ±1/√3, weights 1) the rule is exact only up to degree 3; x⁴ leaves an error:
x_2 = [-1/sqrt(3), 1/sqrt(3)] @@(Gauss points for n = 2)
G_2 = 0
for i = 1:2
  G_2 = G_2 + f(x_2(i))
end
G_2 @@(Gauss with 2 points)
e_2 = abs(G_2 - 56/15) @@(error with 2 points: 8/45 ≈ 0.178)

## 6 · Chart: the function and the 3 Gauss points
#: The curve f(x) and the points (ξᵢ, f(ξᵢ)) where Gauss evaluates it. Hover to read the values:
#fplot(f = x^4 + 2*x^2 + 1, xi_1 = [-0.774597 2.56], xi_2 = [0 1], xi_3 = [0.774597 2.56], [-1 1])
#: With only those 3 values, each times its weight, you get the exact area 56/15 = 3.7333.

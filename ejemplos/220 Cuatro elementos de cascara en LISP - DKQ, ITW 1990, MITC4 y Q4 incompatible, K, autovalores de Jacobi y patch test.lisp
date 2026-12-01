# Cuatro elementos de cáscara escritos en LISP: DKQ, ITW 1990, MITC4 y Q4 con modos incompatibles
#: **¿Qué sé?** Un cuadrilátero no rectangular (0, 0), (4, 0), (3.5, 3), (0.5, 2.5) con E = 30000, ν = 0.25, t = 1. **¿Qué quiero?** La rigidez K de cuatro formulaciones publicadas de cáscara plana, programadas en **Common Lisp** con bucles (`dotimes`) y arreglos (el bloque de abajo es LISP de verdad, no la notación matemática de la hoja). **¿Qué exijo?** K simétrica, el número justo de **autovalores nulos** (método de Jacobi, no supuestos), el **patch test** de 4 elementos distorsionados y la misma K que Python y que las hojas 220-223 de Math Studio. **¿Qué sale?** La tabla del programa y las frases de abajo, con los números que el programa exporta.
#: Referencias: Batoz y Ben Tahar (1982) IJNME 18:1655 · Ibrahimbegović, Taylor y Wilson (1990) IJNME 30:445 · Bathe y Dvorkin (1985) IJNME 21:367 · Wilson, Taylor, Doherty y Ghaboussi (1973) · Taylor, Beresford y Wilson (1976) IJNME 10:1211.

## 1 · El objeto: el elemento de prueba y el parche
#dibujo("Izquierda: el elemento de prueba. Derecha: el parche de 4 elementos distorsionados; el nudo interior 5 (rojo) debe quedar en equilibrio (pasa el cursor)", ud = m, escala = auto, cotas = m, alto = 150)
#  poligono([0, 4, 3.5, 0.5], [0, 0, 3, 2.5], "azul tenue")
#  poligono([6, 8, 8.3, 6], [0, 0, 1.7, 1.4], "verde tenue")
#  poligono([8, 10, 10, 8.3], [0, 0, 1.6, 1.7], "azul tenue")
#  poligono([6, 8.3, 8, 6], [1.4, 1.7, 3, 3], "azul tenue")
#  poligono([8.3, 10, 10, 8], [1.7, 1.6, 3, 3], "verde tenue")
#  circulo(8.3, 1.7, 0.1, "rojo")
#  texto(2, 1.3, "elemento", 3.5, "c")
#  texto(8.2, 3.4, "parche (x + 6)", 3.5, "c")
#  hover([0, 4, 3.5, 0.5, 8.3], [0, 0, 3, 2.5, 1.7], "x = {#1:2}, y = {#2:2}", [0, 4, 3.5, 0.5, 2.3], [0, 0, 3, 2.5, 1.7])
#fin

## 2 · El programa (Common Lisp): las 4 K, Jacobi y el patch test
#: Cada función es un elemento: `k-dkq` (Kirchhoff discreto en los medios de lado, Gauss 2 × 2), `k-itw` (giro de Allman en el campo, Gauss 3 × 3, penalización γ = μ en el centro y burbuja condensada), `k-mitc4` (cortante covariante atado en A, B, C, D) y `k-q4w` (modos 1 − ξ², 1 − η² con J₀ **y** detJ₀/detJ, condensados). `autovalores` es Jacobi cíclico; `parche` impone el campo exacto en los 9 nudos y suma la fuerza del nudo 5. El dibujo 3D es el parche (z = 0) con la superficie de curvatura constante del patch test encima (botones Planta / 3D).
#autolisp("El parche y la superficie w = (x² + x·y + y²)/2 del patch test (×0.25), en 3D", ancho = 150, alto = 110, exporta = kd11 ki11 km11 kq11 nd ni nm nq rd ri rm rq rj0)
;;; ---------- datos y utilidades ----------
(defparameter *E* 30000d0)
(defparameter *nu* 0.25d0)
(defparameter *t* 1d0)
(defparameter *xe* (vector 0d0 4d0 3.5d0 0.5d0))
(defparameter *ye* (vector 0d0 0d0 3d0 2.5d0))

;;; ---------- utilidades ----------
(defun ceros (n m) (make-array (list n m) :element-type 'double-float :initial-element 0d0))

(defun dmat (f nu)
  (let ((d (ceros 3 3)))
    (setf (aref d 0 0) f (aref d 1 1) f (aref d 0 1) (* f nu) (aref d 1 0) (* f nu)
          (aref d 2 2) (* f (- 1d0 nu) 0.5d0))
    d))

(defun btdb! (k b d w)
  "K += w * B^T D B"
  (let* ((n (array-dimension b 1)) (db (ceros 3 n)))
    (dotimes (i 3) (dotimes (j n) (dotimes (q 3) (incf (aref db i j) (* (aref d i q) (aref b q j))))))
    (dotimes (i n) (dotimes (j n)
      (let ((s 0d0)) (dotimes (q 3) (incf s (* (aref b q i) (aref db q j))))
        (incf (aref k i j) (* w s)))))
    k))

(defun condensa (k ne)
  "K_ee - K_ei K_ii^-1 K_ie por Gauss-Jordan sobre [K_ii | K_ie]"
  (let* ((n (array-dimension k 0)) (ni (- n ne)) (a (ceros ni (+ ni ne))) (kc (ceros ne ne)))
    (dotimes (i ni)
      (dotimes (j ni) (setf (aref a i j) (aref k (+ ne i) (+ ne j))))
      (dotimes (c ne) (setf (aref a i (+ ni c)) (aref k (+ ne i) c))))
    (dotimes (p ni)
      (let ((piv (aref a p p)))
        (dotimes (c (+ ni ne)) (setf (aref a p c) (/ (aref a p c) piv))))
      (dotimes (r ni)
        (unless (= r p)
          (let ((f (aref a r p)))
            (dotimes (c (+ ni ne)) (decf (aref a r c) (* f (aref a p c))))))))
    (dotimes (i ne) (dotimes (j ne)
      (let ((s (aref k i j)))
        (dotimes (q ni) (decf s (* (aref k i (+ ne q)) (aref a q (+ ni j)))))
        (setf (aref kc i j) s))))
    kc))

(defun jac (r s x y)
  "dN/dr, dN/ds de Q4, matriz J, detJ e inversa"
  (let* ((dr (vector (* -0.25d0 (- 1 s)) (* 0.25d0 (- 1 s)) (* 0.25d0 (+ 1 s)) (* -0.25d0 (+ 1 s))))
         (ds (vector (* -0.25d0 (- 1 r)) (* -0.25d0 (+ 1 r)) (* 0.25d0 (+ 1 r)) (* 0.25d0 (- 1 r))))
         (j11 0d0) (j12 0d0) (j21 0d0) (j22 0d0))
    (dotimes (i 4)
      (incf j11 (* (aref dr i) (aref x i))) (incf j12 (* (aref dr i) (aref y i)))
      (incf j21 (* (aref ds i) (aref x i))) (incf j22 (* (aref ds i) (aref y i))))
    (let ((dj (- (* j11 j22) (* j12 j21))))
      (values dr ds (list j11 j12 j21 j22) dj
              (list (/ j22 dj) (/ (- j12) dj) (/ (- j21) dj) (/ j11 dj))))))

(defparameter *g2* (let ((g (/ 1d0 (sqrt 3d0)))) (list (list (- g) (- g) 1d0) (list g (- g) 1d0) (list g g 1d0) (list (- g) g 1d0))))
(defparameter *g3* (let ((h (sqrt 0.6d0)) (res nil))
                     (dolist (a (list (cons (- h) (/ 5d0 9)) (cons 0d0 (/ 8d0 9)) (cons h (/ 5d0 9))) (nreverse res))
                       (dolist (b (list (cons (- h) (/ 5d0 9)) (cons 0d0 (/ 8d0 9)) (cons h (/ 5d0 9))))
                         (push (list (car a) (car b) (* (cdr a) (cdr b))) res)))))

;;; ---------- DKQ ----------
(defun k-dkq (x y e nu tt)
  (let ((db (dmat (/ (* e tt tt tt) (* 12d0 (- 1d0 (* nu nu)))) nu))
        (ca (make-array 8 :initial-element 0d0)) (cb (make-array 8 :initial-element 0d0))
        (cc (make-array 8 :initial-element 0d0)) (cd (make-array 8 :initial-element 0d0))
        (ce (make-array 8 :initial-element 0d0)) (k (ceros 12 12))
        (xn #(-1d0 1d0 1d0 -1d0)) (en #(-1d0 -1d0 1d0 1d0)))
    (dotimes (q 4)
      (let* ((j (mod (1+ q) 4)) (xij (- (aref x q) (aref x j))) (yij (- (aref y q) (aref y j)))
             (l2 (+ (* xij xij) (* yij yij))) (m (+ 4 q)))
        (setf (aref ca m) (/ (- xij) l2) (aref cb m) (/ (* 0.75d0 xij yij) l2)
              (aref cc m) (/ (- (* 0.25d0 xij xij) (* 0.5d0 yij yij)) l2)
              (aref cd m) (/ (- yij) l2) (aref ce m) (/ (- (* 0.25d0 yij yij) (* 0.5d0 xij xij)) l2))))
    (flet ((hxhy (nv)
             (let ((hx (make-array 12 :initial-element 0d0)) (hy (make-array 12 :initial-element 0d0)))
               (dotimes (i 4)
                 (let ((kk (+ 4 i)) (p (+ 4 (mod (+ i 3) 4))))
                   (setf (aref hx (* 3 i)) (* 1.5d0 (- (* (aref ca kk) (aref nv kk)) (* (aref ca p) (aref nv p))))
                         (aref hx (+ (* 3 i) 1)) (+ (* (aref cb kk) (aref nv kk)) (* (aref cb p) (aref nv p)))
                         (aref hx (+ (* 3 i) 2)) (- (aref nv i) (* (aref cc kk) (aref nv kk)) (* (aref cc p) (aref nv p)))
                         (aref hy (* 3 i)) (* 1.5d0 (- (* (aref cd kk) (aref nv kk)) (* (aref cd p) (aref nv p))))
                         (aref hy (+ (* 3 i) 1)) (+ (- (aref nv i)) (* (aref ce kk) (aref nv kk)) (* (aref ce p) (aref nv p)))
                         (aref hy (+ (* 3 i) 2)) (- (+ (* (aref cb kk) (aref nv kk)) (* (aref cb p) (aref nv p)))))))
               (values hx hy))))
      (dolist (gp *g2* k)
        (destructuring-bind (r s w) gp
          (let ((dnx (make-array 8 :initial-element 0d0)) (dne (make-array 8 :initial-element 0d0)))
            (dotimes (i 4)
              (setf (aref dnx i) (* 0.25d0 (aref xn i) (+ 1 (* (aref en i) s)) (+ (* 2 (aref xn i) r) (* (aref en i) s)))
                    (aref dne i) (* 0.25d0 (aref en i) (+ 1 (* (aref xn i) r)) (+ (* (aref xn i) r) (* 2 (aref en i) s)))))
            (setf (aref dnx 4) (* (- r) (- 1 s)) (aref dne 4) (* -0.5d0 (- 1 (* r r)))
                  (aref dnx 5) (* 0.5d0 (- 1 (* s s))) (aref dne 5) (* (- s) (+ 1 r))
                  (aref dnx 6) (* (- r) (+ 1 s)) (aref dne 6) (* 0.5d0 (- 1 (* r r)))
                  (aref dnx 7) (* -0.5d0 (- 1 (* s s))) (aref dne 7) (* (- s) (- 1 r)))
            (multiple-value-bind (dr ds jm dj ji) (jac r s x y)
              (declare (ignore dr ds jm))
              (destructuring-bind (i11 i12 i21 i22) ji
                (multiple-value-bind (hxr hyr) (hxhy dnx)
                  (multiple-value-bind (hxs hys) (hxhy dne)
                    (let ((b (ceros 3 12)))
                      (dotimes (j 12)
                        (setf (aref b 0 j) (+ (* i11 (aref hxr j)) (* i12 (aref hxs j)))
                              (aref b 1 j) (+ (* i21 (aref hyr j)) (* i22 (aref hys j)))
                              (aref b 2 j) (+ (* i21 (aref hxr j)) (* i22 (aref hxs j)) (* i11 (aref hyr j)) (* i12 (aref hys j)))))
                      (btdb! k b db (* w (abs dj))))))))))))))

;;; ---------- ITW 1990 (gamma = mu) ----------
(defun k-itw (x y e nu tt)
  (let* ((d (dmat (/ (* e tt) (- 1d0 (* nu nu))) nu))
         (sig #(1 2 3 0)) (ant #(3 0 1 2))
         (cx (make-array 4)) (cy (make-array 4)) (k (ceros 14 14)))
    (dotimes (i 4)
      (setf (aref cx i) (/ (- (aref y (aref sig i)) (aref y i)) 8d0)
            (aref cy i) (/ (- (- (aref x (aref sig i)) (aref x i))) 8d0)))
    (flet ((campo (r s)
             (multiple-value-bind (dr ds jm dj ji) (jac r s x y)
               (declare (ignore jm))
               (destructuring-bind (i11 i12 i21 i22) ji
                 (let* ((nsr (vector (* (- r) (- 1 s)) (* 0.5d0 (- 1 (* s s))) (* (- r) (+ 1 s)) (* -0.5d0 (- 1 (* s s)))))
                        (nss (vector (* -0.5d0 (- 1 (* r r))) (* (- s) (+ 1 r)) (* 0.5d0 (- 1 (* r r))) (* (- s) (- 1 r))))
                        (dnx (make-array 4)) (dny (make-array 4)) (sx (make-array 4)) (sy (make-array 4))
                        (g1 (make-array 4)) (g2 (make-array 4)) (g3 (make-array 4)) (g4 (make-array 4))
                        (nbr (* -2 r (- 1 (* s s)))) (nbs (* -2 s (- 1 (* r r))))
                        (bx (+ (* i11 nbr) (* i12 nbs))) (by (+ (* i21 nbr) (* i22 nbs)))
                        (nn (vector (* 0.25d0 (- 1 r) (- 1 s)) (* 0.25d0 (+ 1 r) (- 1 s)) (* 0.25d0 (+ 1 r) (+ 1 s)) (* 0.25d0 (- 1 r) (+ 1 s)))))
                   (dotimes (i 4)
                     (setf (aref dnx i) (+ (* i11 (aref dr i)) (* i12 (aref ds i)))
                           (aref dny i) (+ (* i21 (aref dr i)) (* i22 (aref ds i)))
                           (aref sx i) (+ (* i11 (aref nsr i)) (* i12 (aref nss i)))
                           (aref sy i) (+ (* i21 (aref nsr i)) (* i22 (aref nss i)))))
                   (dotimes (i 4)
                     (let ((a (aref ant i)))
                       (setf (aref g1 i) (- (* (aref sx a) (aref cx a)) (* (aref sx i) (aref cx i)))
                             (aref g2 i) (- (* (aref sy a) (aref cx a)) (* (aref sy i) (aref cx i)))
                             (aref g3 i) (- (* (aref sx a) (aref cy a)) (* (aref sx i) (aref cy i)))
                             (aref g4 i) (- (* (aref sy a) (aref cy a)) (* (aref sy i) (aref cy i))))))
                   (list dnx dny g1 g2 g3 g4 bx by nn dj))))))
      (dolist (gp *g3*)
        (destructuring-bind (r s w) gp
          (destructuring-bind (dnx dny g1 g2 g3 g4 bx by nn dj) (campo r s)
            (declare (ignore nn))
            (let ((b (ceros 3 14)))
              (dotimes (i 4)
                (setf (aref b 0 (* 3 i)) (aref dnx i) (aref b 1 (+ (* 3 i) 1)) (aref dny i)
                      (aref b 2 (* 3 i)) (aref dny i) (aref b 2 (+ (* 3 i) 1)) (aref dnx i)
                      (aref b 0 (+ (* 3 i) 2)) (aref g1 i) (aref b 1 (+ (* 3 i) 2)) (aref g4 i)
                      (aref b 2 (+ (* 3 i) 2)) (+ (aref g2 i) (aref g3 i))))
              (setf (aref b 0 12) bx (aref b 2 12) by (aref b 1 13) by (aref b 2 13) bx)
              (btdb! k b d (* w (abs dj)))))))
      (destructuring-bind (dnx dny g1 g2 g3 g4 bx by nn dj) (campo 0d0 0d0)
        (declare (ignore g1 g4))
        (let ((res (make-array 14 :initial-element 0d0))
              (f (* (/ e (* 2 (+ 1 nu))) tt 4 (abs dj))))
          (dotimes (i 4)
            (setf (aref res (* 3 i)) (* -0.5d0 (aref dny i)) (aref res (+ (* 3 i) 1)) (* 0.5d0 (aref dnx i))
                  (aref res (+ (* 3 i) 2)) (- (* 0.5d0 (- (aref g3 i) (aref g2 i))) (aref nn i))))
          (setf (aref res 12) (* -0.5d0 by) (aref res 13) (* 0.5d0 bx))
          (dotimes (i 14) (dotimes (j 14) (incf (aref k i j) (* f (aref res i) (aref res j))))))))
    (condensa k 12)))

;;; ---------- MITC4 ----------
(defun k-mitc4 (x y e nu tt)
  (let ((db (dmat (/ (* e tt tt tt) (* 12d0 (- 1d0 (* nu nu)))) nu))
        (gs (* (/ 5d0 6) (/ e (* 2 (+ 1 nu))) tt))
        (k (ceros 12 12)) (bt nil))
    (dolist (pt '((0d0 -1d0) (0d0 1d0) (-1d0 0d0) (1d0 0d0)))     ; A C B D
      (destructuring-bind (xt et) pt
        (multiple-value-bind (dr ds jm dj ji) (jac xt et x y)
          (declare (ignore dj))
          (destructuring-bind (i11 i12 i21 i22) ji
            (destructuring-bind (j11 j12 j21 j22) jm
              (let ((bs (ceros 2 12)) (bc (ceros 2 12))
                    (nv (vector (* 0.25d0 (- 1 xt) (- 1 et)) (* 0.25d0 (+ 1 xt) (- 1 et)) (* 0.25d0 (+ 1 xt) (+ 1 et)) (* 0.25d0 (- 1 xt) (+ 1 et)))))
                (dotimes (i 4)
                  (setf (aref bs 0 (* 3 i)) (+ (* i11 (aref dr i)) (* i12 (aref ds i))) (aref bs 0 (+ (* 3 i) 1)) (- (aref nv i))
                        (aref bs 1 (* 3 i)) (+ (* i21 (aref dr i)) (* i22 (aref ds i))) (aref bs 1 (+ (* 3 i) 2)) (- (aref nv i))))
                (dotimes (j 12)                         ; covariante = J * cartesiano
                  (setf (aref bc 0 j) (+ (* j11 (aref bs 0 j)) (* j12 (aref bs 1 j)))
                        (aref bc 1 j) (+ (* j21 (aref bs 0 j)) (* j22 (aref bs 1 j)))))
                (push bc bt)))))))
    (setf bt (nreverse bt))
    (dolist (gp *g2* k)
      (destructuring-bind (r s w) gp
        (multiple-value-bind (dr ds jm dj ji) (jac r s x y)
          (declare (ignore jm))
          (destructuring-bind (i11 i12 i21 i22) ji
            (let ((bb (ceros 3 12)) (gx (make-array 12)) (gy (make-array 12)))
              (dotimes (i 4)
                (let ((nx (+ (* i11 (aref dr i)) (* i12 (aref ds i)))) (ny (+ (* i21 (aref dr i)) (* i22 (aref ds i)))))
                  (setf (aref bb 0 (+ (* 3 i) 1)) nx (aref bb 1 (+ (* 3 i) 2)) ny
                        (aref bb 2 (+ (* 3 i) 1)) ny (aref bb 2 (+ (* 3 i) 2)) nx)))
              (btdb! k bb db (* w (abs dj)))
              (dotimes (j 12)
                (let ((gxi (+ (* 0.5d0 (- 1 s) (aref (first bt) 0 j)) (* 0.5d0 (+ 1 s) (aref (second bt) 0 j))))
                      (geta (+ (* 0.5d0 (- 1 r) (aref (third bt) 1 j)) (* 0.5d0 (+ 1 r) (aref (fourth bt) 1 j)))))
                  (setf (aref gx j) (+ (* i11 gxi) (* i12 geta)) (aref gy j) (+ (* i21 gxi) (* i22 geta)))))
              (dotimes (i 12) (dotimes (j 12)
                (incf (aref k i j) (* gs (+ (* (aref gx i) (aref gx j)) (* (aref gy i) (aref gy j))) w (abs dj))))))))))))

;;; ---------- Q4 + modos incompatibles (TBW 1976: J0 y dJ0/dJ) ----------
(defun k-q4w (x y e nu tt &optional (factor t))
  (let ((d (dmat (/ (* e tt) (- 1d0 (* nu nu))) nu)) (k (ceros 12 12)))
    (multiple-value-bind (dr0 ds0 j0 dj0) (jac 0d0 0d0 x y)
      (declare (ignore dr0 ds0))
      (destructuring-bind (a b c dd) j0
        (dolist (gp *g2*)
          (destructuring-bind (r s w) gp
            (multiple-value-bind (dr ds jm dj ji) (jac r s x y)
              (declare (ignore jm))
              (destructuring-bind (i11 i12 i21 i22) ji
                (let* ((f0 (if factor (/ dj0 dj) 1d0))
                       (m1x (* f0 (/ dd dj0) -2 r)) (m1y (* f0 (/ (- c) dj0) -2 r))
                       (m2x (* f0 (/ (- b) dj0) -2 s)) (m2y (* f0 (/ a dj0) -2 s))
                       (bm (ceros 3 12)))
                  (dotimes (i 4)
                    (let ((nx (+ (* i11 (aref dr i)) (* i12 (aref ds i)))) (ny (+ (* i21 (aref dr i)) (* i22 (aref ds i)))))
                      (setf (aref bm 0 (* 2 i)) nx (aref bm 1 (+ (* 2 i) 1)) ny
                            (aref bm 2 (* 2 i)) ny (aref bm 2 (+ (* 2 i) 1)) nx)))
                  (setf (aref bm 0 8) m1x (aref bm 0 10) m2x (aref bm 1 9) m1y (aref bm 1 11) m2y
                        (aref bm 2 8) m1y (aref bm 2 9) m1x (aref bm 2 10) m2y (aref bm 2 11) m2x)
                  (btdb! k bm d (* w (abs dj)))))))))
      (condensa k 8))))

;;; ---------- autovalores por Jacobi (matriz simetrica) ----------
(defun autovalores (k0)
  (let* ((n (array-dimension k0 0)) (a (ceros n n)) (out nil))
    (dotimes (i n) (dotimes (j n) (setf (aref a i j) (* 0.5d0 (+ (aref k0 i j) (aref k0 j i))))))
    (dotimes (barrido 100)
      (let ((off 0d0))
        (dotimes (p n) (dotimes (q n) (unless (= p q) (incf off (expt (aref a p q) 2)))))
        (when (< off 1d-22) (return))
        (dotimes (p n)
          (loop for q from (1+ p) below n do
            (when (> (abs (aref a p q)) (* 1d-18 (+ (abs (aref a p p)) (abs (aref a q q)))))
              (let* ((th (/ (- (aref a q q) (aref a p p)) (* 2 (aref a p q))))
                     (tn (if (> (abs th) 1d100) (/ 0.5d0 th) (/ (if (minusp th) -1d0 1d0) (+ (abs th) (sqrt (+ 1 (* th th)))))))
                     (cs (/ 1 (sqrt (+ 1 (* tn tn))))) (sn (* tn cs)))
                (dotimes (r n)                      ; columnas p, q
                  (let ((arp (aref a r p)) (arq (aref a r q)))
                    (setf (aref a r p) (- (* cs arp) (* sn arq)) (aref a r q) (+ (* sn arp) (* cs arq)))))
                (dotimes (r n)                      ; filas p, q
                  (let ((apr (aref a p r)) (aqr (aref a q r)))
                    (setf (aref a p r) (- (* cs apr) (* sn aqr)) (aref a q r) (+ (* sn apr) (* cs aqr)))))))))))
    (dotimes (i n) (push (aref a i i) out))
    (sort out #'<)))

(defun modos-nulos (k)
  (let* ((ev (autovalores k)) (mx (reduce #'max (mapcar #'abs ev))))
    (values (count-if (lambda (v) (< (abs v) (* 1d-9 mx))) ev) ev)))

(defun asimetria (k)
  (let ((m 0d0) (n (array-dimension k 0)))
    (dotimes (i n m) (dotimes (j n) (setf m (max m (abs (- (aref k i j) (aref k j i)))))))))

;;; ---------- patch test: 4 elementos, nudo interior 5 ----------
(defparameter *px* #(0d0 2d0 4d0 0d0 2.3d0 4d0 0d0 2d0 4d0))
(defparameter *py* #(0d0 0d0 0d0 1.4d0 1.7d0 1.6d0 3d0 3d0 3d0))
(defparameter *el* '((0 1 4 3) (1 2 5 4) (3 4 7 6) (4 5 8 7)))

(defun campo (form x y)
  (ecase form
    (:dkq (list (/ (+ (* x x) (* x y) (* y y)) 2000) (/ (+ x (* 2 y)) 2000) (- (/ (+ (* 2 x) y) 2000))))
    (:mitc4 (list (/ (+ (* x x) (* x y) (* y y)) 2000) (/ (+ (* 2 x) y) 2000) (/ (+ x (* 2 y)) 2000)))
    (:itw (list (/ (+ (* 2 x) (* 0.5d0 y)) 1000) (/ (+ (* 1.5d0 x) (* 3 y)) 1000) 0.0005d0))
    ((:q4w :q4w-solo-j0) (list (/ (+ (* 2 x) y) 1000) (/ (+ x (* 3 y)) 1000)))))

(defun k-de (form x y)
  (ecase form
    (:dkq (k-dkq x y *E* *nu* *t*)) (:itw (k-itw x y *E* *nu* *t*)) (:mitc4 (k-mitc4 x y *E* *nu* *t*))
    (:q4w (k-q4w x y *E* *nu* *t*)) (:q4w-solo-j0 (k-q4w x y *E* *nu* *t* nil))))

(defun parche (form)
  (let* ((nd (if (member form '(:q4w :q4w-solo-j0)) 2 3)) (r (make-array nd :initial-element 0d0)))
    (dolist (el *el*)
      (let* ((x (map 'vector (lambda (i) (aref *px* i)) el)) (y (map 'vector (lambda (i) (aref *py* i)) el))
             (k (k-de form x y)) (u (make-array (* 4 nd))) (j (position 4 el)))
        (dotimes (a 4) (let ((c (campo form (aref x a) (aref y a)))) (dotimes (b nd) (setf (aref u (+ (* nd a) b)) (nth b c)))))
        (dotimes (b nd)
          (dotimes (q (* 4 nd)) (incf (aref r b) (* (aref k (+ (* nd j) b) q) (aref u q)))))))
    (sqrt (reduce #'+ (map 'list (lambda (v) (* v v)) r)))))

;;; ---------- resultados que pasan a la hoja (exporta) ----------
(setq kd (k-dkq *xe* *ye* *E* *nu* *t*) ki (k-itw *xe* *ye* *E* *nu* *t*)
      km (k-mitc4 *xe* *ye* *E* *nu* *t*) kq (k-q4w *xe* *ye* *E* *nu* *t*))
(setq kd11 (aref kd 0 0) ki11 (aref ki 0 0) km11 (aref km 0 0) kq11 (aref kq 0 0)
      nd (modos-nulos kd) ni (modos-nulos ki) nm (modos-nulos km) nq (modos-nulos kq)
      ad (asimetria kd) ai (asimetria ki) am (asimetria km) aq (asimetria kq)
      rd (parche :dkq) ri (parche :itw) rm (parche :mitc4) rq (parche :q4w) rj0 (parche :q4w-solo-j0))
(format t "elemento   grados        K11               asimetria  nulos  patch |R5|~%")
(format t "DKQ        [w, tx, ty]   ~18,10f  ~9,1e  ~5d  ~9,1e~%" kd11 ad nd rd)
(format t "ITW 1990   [u, v, psi]   ~18,10f  ~9,1e  ~5d  ~9,1e~%" ki11 ai ni ri)
(format t "MITC4      [w, bx, by]   ~18,10f  ~9,1e  ~5d  ~9,1e~%" km11 am nm rm)
(format t "Q4 incomp. [u, v]        ~18,10f  ~9,1e  ~5d  ~9,1e~%" kq11 aq nq rq)
(format t "Q4 incomp. solo con J0: patch |R5| = ~,4f  (NO pasa)~%" rj0)
(format t "autovalores DKQ (Jacobi): ~{~,3e~^ ~}~%" (autovalores kd))
;;; ---------- dibujo 3D: el parche en z = 0 y la superficie del patch test encima ----------
(defun cara (a b c d) (entmake (list '(0 . "3DFACE") (cons 10 a) (cons 11 b) (cons 12 c) (cons 13 d))))
(defun lin (a b) (entmake (list '(0 . "LINE") (cons 10 a) (cons 11 b))))
(defun wz (x y) (* 0.25d0 (/ (+ (* x x) (* x y) (* y y)) 2)))      ; w en mm, x 0.25 para verlo
(dolist (el *el*)
  (let ((p (mapcar (lambda (n) (list (aref *px* n) (aref *py* n) 0d0)) el)))
    (lin (first p) (second p)) (lin (second p) (third p)) (lin (third p) (fourth p)) (lin (fourth p) (first p))))
(dotimes (i 8)
  (dotimes (j 6)
    (let ((x0 (* i 0.5d0)) (x1 (* (1+ i) 0.5d0)) (y0 (* j 0.5d0)) (y1 (* (1+ j) 0.5d0)))
      (cara (list x0 y0 (wz x0 y0)) (list x1 y0 (wz x1 y0)) (list x1 y1 (wz x1 y1)) (list x0 y1 (wz x0 y1))))))
(dotimes (n 9) (lin (list (aref *px* n) (aref *py* n) 0d0) (list (aref *px* n) (aref *py* n) (wz (aref *px* n) (aref *py* n)))))
#fin

## 3 · Lo que sale
#: Arriba, la tabla que escribe el programa y los valores que **exporta** a la hoja (kd11, ki11, km11, kq11 = K₁₁ de cada elemento; nd, ni, nm, nq = autovalores nulos; rd, ri, rm, rq = |R₅| del patch test; rj0 = el patch test del Q4 solo con J₀).
#: **K.** Son los mismos números que Python (hekatan_struct) y que las hojas 220-223 de Math Studio: las 144 entradas de cada K coinciden a ≤ 3.6·10⁻¹² (comprobado entrada a entrada, también en el motor WASM de esta web).
#: **Autovalores nulos = 3 en los cuatro:** los movimientos de cuerpo rígido (placa: w y los dos giros; membrana: u, v y el giro en el plano). Uno más sería un **mecanismo**; uno menos, un elemento que no se deja mover como sólido.
#: **Patch test:** |R₅| es cero numérico (~10⁻¹³) en los cuatro: el nudo interior del parche distorsionado queda en equilibrio con el campo exacto.
#: **La mitad que falta de la corrección de Taylor.** El mismo Q4 con los modos derivados **solo** con J₀, sin el factor detJ₀/detJ, deja |R₅| = rj0 ≈ 5.6: el parche distorsionado **no** queda en equilibrio. La condición es ∫ B_{α} dA = 0, y con detJ variable solo la da el factor.

## 4 · Gráficas: la superficie del patch test (3D) y su corte con los nudos (2D)
#surf((x^2 + x*y + y^2)/2, [0 4], [0 3])
#: Corte por el borde inferior (y = 0): la parábola exacta y los 3 nudos del parche (x = 0, 2, 4).
#fplot(w_exacta = x^2/2, puntos = [0 0; 2 2; 4 8], [0 4])

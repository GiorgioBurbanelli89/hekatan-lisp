;;;; ================================================================
;;;; CUATRO ELEMENTOS DE CASCARA, ESCRITOS EN LISP
;;;; ================================================================
;;;; La misma rigidez de elemento que las hojas 220-223 de Math Studio,
;;;; pero programada en Common Lisp con bucles (dotimes) y arreglos.
;;;;
;;;;   DKQ   Batoz y Ben Tahar (1982) IJNME 18:1655      flexion  [w, tx, ty]
;;;;   ITW   Ibrahimbegovic, Taylor y Wilson (1990) IJNME 30:445
;;;;                                            membrana [u, v, psi] (drilling)
;;;;   MITC4 Bathe y Dvorkin (1985) IJNME 21:367          flexion  [w, bx, by]
;;;;   Q4W   Wilson et al. (1973) + Taylor, Beresford y Wilson (1976)
;;;;                                            membrana [u, v] (modos incompatibles)
;;;;
;;;; Para cada uno: K del elemento de prueba, simetria, AUTOVALORES por
;;;; Jacobi (cuantos son cero = modos de cuerpo rigido) y el patch test de
;;;; 4 elementos distorsionados. Elemento de prueba: (0,0) (4,0) (3.5,3)
;;;; (0.5,2.5), E = 30000, nu = 0.25, t = 1.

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

;;; ---------- la hoja ----------
(defun hoja ()
  (format t "# Cuatro elementos de cáscara escritos en LISP: DKQ, ITW 1990, MITC4 y Q4 con modos incompatibles~%")
  (format t "#: **¿Qué sé?** Un cuadrilátero no rectangular (0, 0), (4, 0), (3.5, 3), (0.5, 2.5) con E = ~a, ν = ~,2f, t = ~a. **¿Qué quiero?** La rigidez K de cuatro formulaciones publicadas de cáscara plana, programadas aquí en **Common Lisp** con bucles (`dotimes`) y arreglos. **¿Qué exijo?** K simétrica, el número justo de **autovalores nulos** (calculados con el método de Jacobi, no supuestos), el **patch test** de 4 elementos distorsionados y la misma K que Python y que las hojas 220-223 de Math Studio. **¿Qué sale?** Las tablas de abajo.~%" (round *E*) *nu* (round *t*))
  (format t "#: Referencias: Batoz y Ben Tahar (1982) IJNME 18:1655 · Ibrahimbegović, Taylor y Wilson (1990) IJNME 30:445 · Bathe y Dvorkin (1985) IJNME 21:367 · Wilson et al. (1973) y Taylor, Beresford y Wilson (1976) IJNME 10:1211.~%")
  (format t "## El elemento y el parche~%")
  (format t "#dibujo(\"Izquierda: el elemento de prueba. Derecha: el parche de 4 elementos con el nudo interior 5 (rojo) en (2.3, 1.7)\", ud = m, escala = auto, cotas = m, alto = 160)~%")
  (format t "#  poligono([0, 4, 3.5, 0.5], [0, 0, 3, 2.5], \"azul tenue\")~%")
  (format t "#  poligono([6, 8, 8.3, 6], [0, 0, 1.7, 1.4], \"verde tenue\")~%#  poligono([8, 10, 10, 8.3], [0, 0, 1.6, 1.7], \"azul tenue\")~%")
  (format t "#  poligono([6, 8.3, 8, 6], [1.4, 1.7, 3, 3], \"azul tenue\")~%#  poligono([8.3, 10, 10, 8], [1.7, 1.6, 3, 3], \"verde tenue\")~%")
  (format t "#  circulo(8.3, 1.7, 0.1, \"rojo\")~%#  texto(2, 1.3, \"elemento\", 3.5, \"c\")~%#  texto(8, 3.4, \"parche\", 3.5, \"c\")~%#fin~%")
  (format t "## Resultados~%")
  (format t "| elemento | grados | K₁₁ | K₂₂ | K₁₂ | asimetría | autovalores nulos | patch test \\|R₅\\| |~%|---|---|---|---|---|---|---|---|~%")
  (dolist (f '((:dkq "DKQ (flexión)" "[w, θx, θy]" 3) (:itw "ITW 1990 (membrana con giro)" "[u, v, ψ]" 3)
               (:mitc4 "MITC4 (flexión con cortante)" "[w, βx, βy]" 3) (:q4w "Q4 + modos incompatibles" "[u, v]" 3)))
    (destructuring-bind (form nombre gdl esperado) f
      (let ((k (k-de form *xe* *ye*)))
        (format t "| ~a | ~a | ~,10f | ~,10f | ~,10f | ~,1,,,,,'ee | ~a (esperado ~a) | ~,1,,,,,'ee |~%"
                nombre gdl (aref k 0 0) (aref k 1 1) (aref k 0 1) (asimetria k) (modos-nulos k) esperado (parche form)))))
  (format t "#: Los autovalores nulos son los **movimientos de cuerpo rígido** (energía cero): 3 en placa (w, giro en x, giro en y) y 3 en membrana (u, v, giro en el plano). Uno más sería un **mecanismo**; uno menos, un elemento que se resiste a moverse como sólido rígido.~%")
  (format t "## La mitad que falta de la corrección de Taylor~%")
  (format t "#: Con los modos incompatibles derivados **solo** con el Jacobiano del centro J₀ (sin el factor detJ₀/detJ) el parche distorsionado **no** queda en equilibrio: |R₅| = **~,4f** contra ~,1,,,,,'ee con la corrección completa. La condición es ∫ B_{α} dA = 0, y con detJ variable solo la da el factor.~%"
          (parche :q4w-solo-j0) (parche :q4w))
  (format t "## Autovalores de la DKQ (Jacobi)~%")
  (multiple-value-bind (nul ev) (modos-nulos (k-dkq *xe* *ye* *E* *nu* *t*))
    (declare (ignore nul))
    (format t "#: ~{~,4,,,,,'ee~^ · ~}~%" ev)
    (format t "#fplot(puntos = [~{~a~^; ~}], [0 13])~%"
            (loop for v in ev for i from 1 collect (format nil "~a ~,4f" i (log (max (abs v) 1d-16) 10)))))
  (format t "#: Arriba, log₁₀|λ| de los 12 autovalores: los 3 primeros caen a ~~10⁻¹³ (cero numérico), los 9 restantes son la rigidez de verdad.~%")
  (format t "## Una forma en 3D~%")
  (format t "#: La superficie de **curvatura constante** w = (x² + x·y + y²)/2 (en mm) que el patch test de placa impone en los 9 nudos: la DKQ y el MITC4 la reproducen exacta.~%")
  (format t "#surf((x^2 + x*y + y^2)/2, [0 4], [0 3])~%"))

(hoja)

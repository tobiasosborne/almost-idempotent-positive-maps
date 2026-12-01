# Explicit thresholds for N2 and N3

**[Research result, pending review]** A sufficient whole-column constant is
\(M=44499666465214834958528692850966528000<10^{38}\).
The search produced 2,545 polarized-Jordan certificates. The Albert exclusion separately holds with
\(\eta_1=10^{-70}\) and \(\delta_1=10^{-35}/8\), including non-unital inclusions.
Using the other quantitative estimates of effective-A gives the sufficient thresholds
\(\varepsilon_*=10^{-1200200}\) for N2 and \(\eta_*=10^{-1200203}\) for N3.
The two new estimates and the dependence on earlier work are detailed below.

## 1. A finite search for the anchored product certificate

**[Inputs]** Write \(s=10^{50}t\) as in effective-A §1. In §7(8) the letters have norm at most 2, each relator has norm at most \(d=10^7s\), the ambient bilinear product has norm at most 2, and its Jordan defect is \(h\le s\). Only these four estimates enter the local search. In particular its target can have any dimension.

**[Certificate setup]** Use zero-based indices for this section, with old anchors 0 and 1 and new vertex \(n\). Let \(b_{ij}(v)\) denote the Hermitian upper-entry unit of coefficient \(v\), where \(v\) is a standard real basis element of \(K\). Use \(m(a,b)=2ab\) throughout the table computation, in both algebras. The exact table has integer coefficients because its product is the anticommutator. For each basis element \(b\) define a target representative \(V_b\). For old elements use the given old map, for the last diagonal use \(q\), and for \(b_{0n}(1)\) use \(T\). For \(0<i<n\) use
\[
 V_{b_{in}(v)}=m(V_{b_{0i}(\bar v)},T),
\]
extending \(V\) linearly for signs. For \(i=0,\ v\ne1\) use \(m(V_{b_{01}(1)},V_{b_{1n}(v)})\). These are the prescribed column formula of t2-blocks Step 4 on basis elements, except that it uses this last expression also for \(b_{0n}(1)\). We restore that expression after checking the table. The norms of the representatives at successive depths are bounded by \(2,16,128\), since \(\|m\|\le4\).

For each unordered pair define \(D_{ij}=m(V_i,V_j)-V_{m(i,j)}\), where indices here denote entire basis elements. The following initial entries have \(\|D_{ij}\|\le10^{14}s\).

1. All pairs in the old algebra plus the span of \(q\) have bound \(2d\) by (8).
2. The square of \(T\), its products with the two incident diagonals, and its products with old edges meeting 0 have bound \(2d\) or zero by (8) and the definitions. The product of \(V_{b_{01}(1)}\) with \(V_{b_{1n}(v)}\) for \(v\ne1\) has zero residual by definition.
3. For an old basis element \(b\) supported away from 0, put \(z=V_b,\ r=e_0+q\). In ordinary product, \(\|r\|\le4,\ \|r^2-r\|\le4d,\ \|rz\|\le2d,\ \|rT-T\|\le2d\). For \(v=z,T\) respectively take \(a=0,1\). With \(J(x)=[L_x,L_{x^2}]\), the half-difference of \(J(r+v)\) and \(J(r-v)\) minus \(J(v)\) gives \([L_v,L_{r^2}]+2[L_r,L_{rv}]\) of norm at most \(224h\). Replacing \(r^2\) by \(r\) costs at most \(64d\) and replacing \(rv\) by \(av\) costs at most \(128d\). As \(|2a-1|=1\), this bounds \(\|[L_r,L_v]\|\le224h+192d\). Compare \(r(zT)\) with \(z(rT)\) and \(T(rz)\). Thus \(\|zT\|\le16d+4(224h+192d)\), sufficient even after doubling. This seed uses only the individual old entries, including for a smaller subframe inside a larger presentation.

**[Search and independent verification]** With \(m\) denoted by \(*\), every row uses exactly the six terms
\[
 \sum_{\mathrm{cyc}(a,b,c)}
 \big\{ a*((b*c)*v)-(b*c)*(a*v)\big\}.
 \tag{1}
\]
Their sum in the target has norm at most \(108\cdot128^4 s\). Indeed, for ordinary product sum \(J(\pm a\pm b\pm c)v\) against the three signs' product and divide by 16. The sum of the eight norm bounds after division is at most \((8/16)3^3 128^4h\). Switching to doubled product introduces a factor of eight.

For each choice of four basis elements the search expands all *proper subexpressions* of (1) with already certified table entries. At the root it collects the remaining pair residuals with integer coefficients. If exactly one unknown residual survives with nonzero coefficient \(c\), division by \(c\) certifies that pair. The search repeats this process until the table closes. This is a finite subset of the rational ideal search of effective-A §7, organized by basis products. Substitution of the defining words for the extra column labels eliminates those labels throughout. The reported \(M\) is the cost bound for this certificate choice. A different enumeration can return a different sufficient constant.

Each line of a saved certificate is six integers \(i,j,a,b,c,v\). To check it, expand the six trees in (1), verify the exact basis output sums to zero, and retain the integer coefficients of the formal root residuals. Every required inner pair and every noncanceling root pair other than \(i,j\) must have been certified earlier. The coefficient of \(D_{ij}\) must be nonzero. After the final line, check every pair belongs to the certified table. For clarity, the following cost accounting can be used without access to the search program.

* For a raw subtree \(X\) keep its norm bound \(N_X\), its exact coefficient vector \(v_X\), and a bound \(E_X s\) for its difference from \(V_{v_X}\). Leaves have \(N=128,E=0\). For a product of subtrees \(X,Y\), the raw bound is \(4N_XN_Y\).
* Replacing its two inputs by their exact expansions costs at most \((4N_Y E_X+4\cdot128\|v_X\|_1 E_Y)s\) by bilinearity. Now collect the residual \(D_{ij}\) with coefficient \((v_X)_i(v_Y)_j\), summing repeated unordered pairs. At an inner node, charge already certified costs with absolute coefficients. At the root, retain the signed coefficients until the six contributions are summed.
* Add the bound for (1) and the six substitution costs, charge all known residuals, divide by the absolute coefficient of the surviving residual, and round up to an integer. The verifier uses arbitrary-precision integers and exact rational division. This proves each row as a norm estimate regardless of the scale \(s\), also when \(s=0\).

**[Coverage and result]** The nine files cover old ranks 3, 4 and 5 over each of the three classical fields. For ranks 6 through 10, an old-old pair already has its primitive relation. Any other pair involves at most three old vertices besides the two prescribed anchors. Include these vertices and both anchors in an old subframe of size 5, ordered by their original indices. All seeds, representatives and products in the smaller certificate restrict to the same words in the larger algebra. The verifier iterates over all unordered pairs in each of the 15 larger presentations and compares every required restricted product coefficient with the rank-five table. For old rank 10 over the quaternions this covers all 26,796 pairs. Together these checks cover all 24 presentations, including arbitrary choices of the original anchors by the moving-basis estimate of effective-A §7. No change of coordinates in the target is required.

The largest certified doubled-table cost is \(C=44499666465214834958528692850966528\). The actual basis formula \(G\) differs from \(V\) only on the real first column unit. The difference there is precisely the already verified real pair residual \(m(V_{b_{01}(1)},V_{b_{1n}(1)})-T\), of norm at most \(Cs\). Both the original and the restored basis images have norm at most 128 by their defining words. For an ordinary basis product, changing its two inputs costs at most \(512Cs\), changing the output costs at most \(2Cs\) (ordinary table coefficient sum at most two), and the previous defect costs at most \(Cs/2\). Thus \(M=1000C\) works for the actual unprojected tests \(W_{bb'}\) of effective-A §7. On unit balls, that section's \(231^2\) expansion and §6 projection and discarded-part bounds give \(\beta_{\rm whole}\le10^{23}(M+1)s\).

**[Reproducibility]** From the repository root, run the following. The first pair of commands verifies the saved witnesses without compiling or executing the search.

~~~sh
python3 scratch/effective-A2/verify.py | diff - scratch/effective-A2/output.txt
python3 scratch/effective-A2/albert.py | diff - scratch/effective-A2/albert-output.txt
~~~

To reproduce the search itself, run the following in a shell with pipeline failure detection. The search uses integer table expansion and singleton pivots. It never uses approximate rank decisions.

~~~bash
set -eo pipefail
cd scratch/effective-A2
build=$(mktemp -d)
g++ -O3 -std=c++17 search.cpp -o "$build/search"
for n in 3 4 5; do
  for k in 1 2 4; do
    python3 tables.py "$n" "$k" | "$build/search" > "$build/$n-$k.txt"
    cmp "$build/$n-$k.txt" "cert/$n-$k.txt"
  done
done
~~~

The verifier reconstructs quaternion signs independently using \(i^a j^b\) in canonical order. The search uses a cyclic quaternion sign table. The saved output lists the number of rows, final coverage and maximum cost for each presentation. For example, rank 5 over \(\mathbb H\) has 1,080 derived rows and all 2,211 unordered pairs verified.

## 2. A numerical Albert exclusion

**[Research lemma]** Suppose \(0\le\eta\le10^{-70}\) and \(\Phi\) is as in t3-no-albert. There is no real linear \(u:F=H_3(\mathbb O)\to R\) satisfying simultaneously
\[
 \tfrac12\|x\|\le\|u(x)\|\le2\|x\|,\qquad
 \|u(x\circ y)-P(u(x)\circ u(y))\|\le \gamma\|x\|\|y\|,
 \qquad \gamma=10^{-35}.
 \tag{2}
\]
The product on the right inside \(P\) is the ambient operator Jordan product. The proof does not require the image of the unit to be the ambient identity.

**[Weighted estimate]** On all operators put
\[
 |z|_\Phi=\|\Phi(z^*z)\|^{1/2}
          =\sup_\rho (\rho\Phi(z^*z))^{1/2}.
\]
It is a seminorm by scalar state Cauchy–Schwarz. Left multiplication by a contraction is contractive in it by order. For a hermitian range contraction \(b\) and any hermitian \(h'\) one also has
\[
 |b\circ h'|_\Phi\le 2|h'|_\Phi+10\sqrt\eta\,\|h'\|.
 \tag{3}
\]
Here is a proof of the right multiplication bound needed for (3), following the normalization in the remark of n1-holes. First suppose \(\|h'\|\le1/2\), let \(Y=(I-h'^2)^{-1}\), and use positivity to get
\(I\le\Phi Y\le(1+\tfrac43\|\Phi(h'^2)\|)I\).
Apply ordinary Kadison to the positive unital map
\[
 X\longmapsto(\Phi Y)^{-1/2}\Phi(Y^{1/2}XY^{1/2})(\Phi Y)^{-1/2}
\]
at \(Y^{-1/2}bY^{-1/2}\). Congruence by \((\Phi Y)^{1/2}\) gives
\(\Phi(bY^{-1}b)\ge \Phi(b)(\Phi Y)^{-1}\Phi(b)\). Rearranging yields
\[
 0\le\Phi(bh'^2 b)\le Z_b+\tfrac43\|\Phi(h'^2)\|I,\quad
 Z_b=\Phi(b^2)-(\Phi b)^2 .
\]
Indeed \(1-(1+t)^{-1}\le t\) and \(\|\Phi b\|\le1\).
By n1-holes Step 1, \(\|\Phi Z_b\|\le9\eta\). Apply \(\Phi\) to the last order bound and replace \(\Phi^2\) by \(\Phi\) at cost at most \(\eta\). Rescale an arbitrary nonzero \(h'\) by \(2\|h'\|\) to obtain
\[
 |h'b|_\Phi^2\le40\eta\|h'\|^2+\tfrac43|h'|_\Phi^2 .
\]
Combine with \(|bh'|_\Phi\le|h'|_\Phi\) to get (3). We also use
\[
 |b\circ c-P(b\circ c)|_\Phi\le12\sqrt\eta
 \tag{4}
\]
for range contractions. This is the polarized square estimate of n1-holes, Step 1 and QED, applied to all \(\rho\Phi\). These estimates are independent of the smallest eigenvalue of any invariant density matrix.

**[Transfer for words]** On fixed unit-ball inputs of \(F\), for each bracketed Jordan monomial \(w\) of degree \(k\), let \(A_w\) be its unprojected ambient evaluation at the inputs \(u(x)/2\), and \(B_w=2^{-k}u(w(x,\ldots))\). Both have operator norm at most one by contractivity of the exact products and (2). Write \(e_w=|A_w-B_w|_\Phi\), zero for leaves. For \(w=vw'\), put \(E=A_v-B_v,\ E'=A_{w'}-B_{w'}\), both hermitian of norm at most 2. Expand the difference into \(B_v\circ E'\), \(B_{w'}\circ E\), \(E\circ E'\) and \(B_v\circ B_{w'}-B_w\). For the first two use (3). For the third, left multiplication in each of the two associative words costs at most 2, yielding \(|E\circ E'|_\Phi\le e_v+e_{w'}\). For the last term use (4) and (2), after scaling its two inputs by the appropriate powers of two. This proves
\[
 e_w\le 3(e_v+e_{w'})+52\sqrt\eta+\gamma
       \le 100^k(\sqrt\eta+\gamma).
 \tag{5}
\]
The second inequality follows by induction since both child degrees are at most \(k-1\), and \(k\ge2\) for the induction step. Thus a homogeneous polynomial of degree \(k\) and absolute coefficient sum \(L\) that vanishes in the ambient special algebra satisfies
\[
 |u(G(x,\ldots))|_\Phi\le L\,2^k100^k(\sqrt\eta+\gamma).
 \tag{6}
\]
This handles terms with a hole in both factors and uses the range condition only for the \(B\)'s.

**[Identity and exact witness]** In ordinary Jordan product notation set
\[
 U_x y=2x(xy)-x^2y,\quad [x,y]_+=2xy,\quad
 \{a,b,c\}=2(a(bc)+c(ab)-b(ac)).
\]
Use \(G=H(x,y,z)-H(y,x,z)\), where
\[
 H(x,y,z)=\{U_xU_y z,z,[x,y]_+\}-U_xU_yU_z([x,y]_+).
\]
This is Glennie's \(G_8\) in McCrimmon, *A Taste of Jordan Algebras*, Definition B.5.2 and Theorem B.5.3, pp. 469–473. The coefficient sum in bracketed ordinary monomials is at most \(2(6\cdot3^2\cdot2+3^3\cdot2)=324\). In an associative envelope \(U_xy=xyx\) and the triple is \(abc+cba\); expanding leaves the word \(xyzyxzxy\) plus its reverse in \(H\), invariant under exchanging \(x,y\). This verifies the required special identity directly. The book was fetched to \(\texttt{refs/mccrimmon-taste/book.pdf}\), SHA-256 \(\texttt{0dbc7803ae8eecf1dc37892d3f21face9f37de14e777958a823912fe3930b29a}\). [McCrimmon, Appendix B.5](https://galileoandeinstein.phys.virginia.edu/Elec_Mag/17_7410_Lectures/mccrimmon_jordan.pdf#page=496)

Use **one-based** Albert indices here. Write \(d[ij]\) for the Hermitian pair with coefficient \(d\) at \(ij\). Take
\[
 x=e_1-e_3,\quad y=(i[12]+j[13]+\ell[23])/3,\quad
 z=(1[12]+1[23])/2 .
\]
These are contractions since each unit edge has norm one by squaring. For the Cayley–Dickson convention \((a,b)(c,d)=(ac-\bar d b,da+b\bar c)\), McCrimmon §B.5.2, substitution (1′) and the final displayed formula, give an unscaled 13-entry \(2((ij)\ell-i(j\ell))=4k\ell\). The rescaling divides by \(3^3 2^2=108\). The separate rational calculation in albert.py computes the entire value \(G=(k\ell)[13]/27\); its exact norm is \(1/27\) by squaring.

For a range element \(r\), Kadison implies \(|r|_\Phi\ge\|\Phi r\|\), and n1-spectral gives \(\|\Phi r\|\ge(1-4\eta)\|r\|\). Thus (2) implies \(|u(G)|_\Phi\ge(1-4\eta)/54>1/100\). On the other hand (6) gives at most \(324\cdot 2^8 100^8\cdot 2\cdot10^{-35}<10^{-12}\). This contradiction proves the research lemma. Set \(\delta_1=\gamma/8\). A forward inclusion of this accuracy satisfies (2); the inverse of an isomorphism in the reverse direction has defect at most \(\delta_1/(1-\delta_1)^3\le\gamma\) with the required norm bounds. Restriction to an Albert summand preserves these bounds. This gives both conclusions of t3-no-albert.

## 3. Assembly

**[Conditional on the earlier quantitative estimates of effective-A §§1–7]** That note gives the sufficient N2 radius
\[
 \varepsilon_0=\frac{10^{-110}\tau}{20RD(M+1)},\qquad
 R=4096\cdot10^{300003},\quad D=2\cdot10^{11}(1+192R),
 \quad \tau=\tfrac12\,10^{-600010}.
\]
Here the B-reset radius is \(10^{-4}/(10^{300003})^2\) and is smaller than the C-reset radius \(10^{-320}\). We have \(R<10^{300007}, D<10^{300021}, M+1<10^{38}\), and \(\tau>10^{-600011}\). Hence \(\varepsilon_0>10^{-1200200}\). This gives an explicit sufficient N2 radius with the accepted output coefficient \(R_B=R\).

In t3-theorem Step 1 take the minimum of \(1/16,\varepsilon_*/485,\eta_1,\delta_1/(485R_B)\), and \(10^{-12}/(5+485R_B)\). Each is at least \(10^{-1200203}\) for the choices above, so this is a sufficient N3 radius with the same small-defect error coefficient \(200000\sqrt{5+485R_B}\). The Albert-exclusion radius in §2 is independent of every N2 input. The assembled powers of ten are rounded down for convenience and carry the review status of the earlier effective-A estimates.

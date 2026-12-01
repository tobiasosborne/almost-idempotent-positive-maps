"""Replay saved certificates using only Python integers. No search or linear solver."""
from collections import Counter
from itertools import combinations_with_replacement
from pathlib import Path
from math import ceil
from fractions import Fraction


def build_table(n, k):
    B = [(i,i,0) for i in range(n+1)]
    B += [(i,j,f) for i in range(n+1) for j in range(i+1,n+1) for f in range(k)]
    ix = {b:i for i,b in enumerate(B)}
    def expanded(i):
        a,b,f = B[i]
        u = {(a,b):(f,1)}
        if a!=b:
            u[b,a] = (f,1 if f==0 else -1)
        return u
    def times(f,g):
        # q_f = i^(f bit 0) j^(f bit 1), with ji=-ij and i^2=j^2=-1.
        a,b,c,d = f%2,f//2,g%2,g//2
        return f^g, (-1)**(b*c+a*c+b*d)
    tab = {}
    delta = {}   # bounds on doubled-product residual divided by s
    T = ix[0,n,0]
    for i,j in combinations_with_replacement(range(len(B)),2):
        terms = Counter()
        for v,w in [(i,j),(j,i)]:
            for (a,b),(f,h) in expanded(v).items():
                for (b1,c),(g,l) in expanded(w).items():
                    if b==b1 and a<=c:
                        p,sgn = times(f,g)
                        if a==c and p:  # discarded imaginary diagonal cancels by hermiticity
                            continue
                        terms[ix[a,c,p]] += h*l*sgn
        tab[i,j] = {u:h for u,h in terms.items() if h}
        new = [v for v in (i,j) if B[v][0]<n and B[v][1]==n]
        # Seeds in t2-effective, step <1>7: (1) the old table and q;
        # (2) T squared, incident diagonals, and edges at 0 by definition;
        # (3) T with a disjoint old entry by the commutator estimate.
        if not new or (T in new and (len(new)==1 or i==j)):
            delta[i,j] = 10**14
        elif ix[0,1,0] in (i,j) and len(new)==1 and B[new[0]][:2]==(1,n) and B[new[0]][2]:
            # Seed (2): this product defines the nonreal first-column unit.
            delta[i,j] = 0

    return B,tab,delta


def verify(n, k):
    B,tab,delta = build_table(n,k)
    def key(i,j):
        return min(i,j),max(i,j)
    def reduce(expr, root=False):
        # Return ideal expansion, raw norm bound, inner cost, formal root residuals.
        if isinstance(expr,int):
            return {expr:1},128,0,{}
        X,nx,ex,_ = reduce(expr[0])
        Y,ny,ey,_ = reduce(expr[1])
        e = 4*(ny*ex+128*sum(map(abs,X.values()))*ey)
        out, resid = Counter(), Counter()
        for i,ci in X.items():
            for j,cj in Y.items():
                p = key(i,j)
                for b,d in tab[p].items():
                    out[b] += ci*cj*d
                resid[p] += ci*cj
        if not root:
            e += sum(abs(h)*delta[p] for p,h in resid.items() if h)
        return {b:h for b,h in out.items() if h},4*nx*ny,e,resid

    lines = (Path(__file__).parent/'cert'/f'{n}-{k}.txt').read_text().splitlines()
    for line in lines:
        i,j,a,b,c,v = map(int,line.split())
        p = key(i,j)
        assert p not in delta
        error = 108*128**4
        exact, residuals = Counter(),Counter()
        for x,y,z in [(a,b,c),(b,c,a),(c,a,b)]:
            for expr,sgn in [((x,((y,z),v)),1),(((y,z),(x,v)),-1)]:
                out,_,e,rv = reduce(expr,True)
                error += e
                for l,h in out.items():
                    exact[l] += sgn*h
                for l,h in rv.items():
                    residuals[l] += sgn*h
        assert not any(exact.values()) and residuals[p]!=0
        error += sum(abs(h)*delta[q] for q,h in residuals.items() if h and q!=p)
        delta[p] = ceil(Fraction(error,abs(residuals[p])))
    assert set(delta)==set(tab)
    return len(lines),tab,delta


def check_subframes(n,k,loc_tab,loc_delta):
    B,table,initial = build_table(n,k)
    local_basis = [(i,i,0) for i in range(6)]
    local_basis += [(i,j,f) for i in range(6) for j in range(i+1,6) for f in range(k)]
    ix = {b:i for i,b in enumerate(local_basis)}
    max_cost = 0
    for (i,j),prod in table.items():
        labels = (B[i],B[j])
        if all(y<n or x==n for x,y,_ in labels):
            max_cost = max(max_cost,initial[i,j])
            continue
        old = {0,1} | {t for x,y,_ in labels for t in (x,y) if t!=n}
        assert len(old)<=5
        for t in range(n):
            if len(old)==5:
                break
            old.add(t)
        lookup = {t:h for h,t in enumerate(sorted(old))}
        lookup[n] = 5
        def restrict(b):
            x,y,f = B[b]
            return ix[lookup[x],lookup[y],f]
        pair = tuple(sorted((restrict(i),restrict(j))))
        assert {restrict(b):c for b,c in prod.items()} == loc_tab[pair]
        max_cost = max(max_cost,loc_delta[pair])
    return len(table),max_cost

if __name__=='__main__':
    cost = 0
    local = {}
    for n in (3,4,5):
        for k in (1,2,4):
            rows,tab,delta = verify(n,k)
            pairs,bound = len(tab),max(delta.values())
            if n==5:
                local[k] = tab,delta
            print(f'n={n} dimK={k} rows={rows} pairs={pairs} max_cost={bound}')
            cost = max(cost,bound)
    for n in range(6,11):
        for k in (1,2,4):
            pairs,bound = check_subframes(n,k,*local[k])
            assert bound<=cost
            print(f'n={n} dimK={k} checked_pairs={pairs} by_subframes')
    print(f'M = {1000*cost}')
    print(f'M < 10^{len(str(1000*cost))}')

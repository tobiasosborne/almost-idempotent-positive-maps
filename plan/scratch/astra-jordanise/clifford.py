"""Small instances of the one-dimensional compression in section 5."""
import numpy as np
from functools import reduce
X=np.array([[0,1],[1,0]],complex)
Y=np.array([[0,-1j],[1j,0]],complex)
Z=np.diag([1.,-1.])
I=np.eye(2)
for k in range(2,7):
    n=2**k-1
    generators=[reduce(np.kron,[Z]*j+[A]+[I]*(k-1-j))[1:,1:]
                for j in range(k) for A in [X,Y]]
    gram=np.array([[np.vdot(a,b).real/n for b in generators] for a in generators])
    c=(n-1)/n
    print(k,n,np.linalg.norm(gram-c*np.eye(2*k),2),1-c)

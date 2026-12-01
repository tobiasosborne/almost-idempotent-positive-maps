"""Reproduce the deterministic probes with python3 probe.py."""
import numpy as np
from scipy.linalg import signm, expm, polar

rng = np.random.default_rng(20261201)


def herm(n):
    x = rng.normal(size=(n,n)) + 1j*rng.normal(size=(n,n))
    return (x + x.conj().T)/2


def norm(x):
    return np.linalg.norm(x, 2)


def unit(x):
    return x/norm(x)


def jordan(x,y):
    return (x@y+y@x)/2


def graph(x):
    m = len(x)
    out = np.zeros((m+1,m+1),complex)
    out[:m,:m] = x
    out[m,m] = np.trace(x)/m
    return out


def base(x):
    a = x[:-1,:-1]
    return graph((a+a.T)/2)


def matrix(f,n):
    return np.stack([f(x.reshape(n,n)).ravel() for x in np.eye(n*n)],axis=1)


def apply(f,x):
    return (f@x.ravel()).reshape(x.shape)


def run(m,kind):
    n = m+1
    E = matrix(base,n)
    U,_ = np.linalg.qr(herm(n)+1j*herm(n))
    if kind == 'cp+transp':
        noise = lambda x: U.conj().T@(.3*x+.7*x.T)@U
    elif kind == 'reduction':
        noise = lambda x: U.conj().T@((np.trace(x)*np.eye(n)-x)/(n-1))@U
    else:
        K = np.zeros((n,n),complex)
        K[:m,m] = rng.normal(size=m)+1j*rng.normal(size=m)
        K[m,:m] = -K[:m,m].conj()
        K = unit(K)
    samples = [(herm(n),herm(n)) for _ in range(128)]
    for t in (1e-2,1e-3,1e-4):
        if kind == 'rotation':
            V = expm(t*K)
            T = matrix(lambda x: base(V.conj().T@x@V),n)
        else:
            T = (1-t)*E+t*matrix(noise,n)
        P = (np.eye(n*n)+signm(2*T-np.eye(n*n)))/2
        proj = lambda x: apply(P,x)
        prod = lambda x,y: proj(jordan(x,y))
        # Hilbert--Schmidt-to-operator comparison, full complex input norm
        upper = np.sqrt(n)*norm(T@T-T)
        data = np.zeros(3)
        for x,y in samples:
            a,b = unit(proj(x)),unit(proj(y))
            p = prod(a,a)
            h = p-a@a
            z = jordan(h,b)
            loss = prod(prod(p,b),a)-prod(p,prod(a,b))
            data = np.maximum(data,[norm(loss),norm(proj(jordan(z,a))),norm(apply(T,b@(h+3*norm(P-T)*np.sqrt(n)*np.eye(n))@b))])
        choi = T.reshape(n,n,n,n).transpose(2,0,3,1).reshape(n*n,n*n)
        print(kind,t, '(eta upper, J, nested, shifted sandwich, minChoi)', ' '.join('%.4g'%v for v in [upper,*data,np.linalg.eigvalsh(choi)[0]]))


def spin():
    m = 2
    n = m+1
    unit3 = np.eye(n)
    basis = [graph(np.diag([1.,-1.])),graph(np.array([[0,1.],[1.,0.]]))]
    E = matrix(base,n)
    U,_ = np.linalg.qr(herm(n)+1j*herm(n))
    noise = matrix(lambda x: U.conj().T@x.T@U,n)
    S = np.array([[1.03,.02],[-.015,.98]])
    lin = np.array([.008,-.006])
    O,_ = polar(S)
    angles = np.arange(32)*2*np.pi/32
    vs = np.stack([np.cos(angles),np.sin(angles)],axis=1)
    for t in (1e-2,1e-3,1e-4):
        T = (1-t)*E+t*noise
        P = (np.eye(n*n)+signm(2*T-np.eye(n*n)))/2
        bs = [apply(P,b) for b in basis]
        def encode(v,M,l):
            w = M@v
            return l@v*unit3+w[0]*bs[0]+w[1]*bs[1]
        values = []
        for M,l in ((S,lin),(O,np.zeros(2))):
            X = [encode(v,M,l) for v in vs]
            values.append(max(norm(apply(P,jordan(x,y))-(v@w)*unit3)
                              for x,v in zip(X,vs) for y,w in zip(X,vs)))
        print('spin transported',t,*values)


if __name__ == '__main__':
    for name in ('cp+transp','reduction','rotation'):
        run(3,name)
    spin()

"""Independent check of t3-linear-general <1>4 (three-letter reversible words are Jordan).

Follows the node's procedure literally: for a word w of length k>=4 pick two equal letter
positions, interchange them by adjacent swaps, each adjacent swap = rotations + endpoint
exchange + inverse rotations; every move contributes an explicit Jordan term.  Then
2[w] = signed sum of the Jordan terms.

The Jordan value J([w]) is computed using ONLY Jordan products of letter matrices (recursively),
exactly (mod a prime, random symmetric integer matrices), and compared with w + w^rev evaluated
associatively.  Alongside, the no-cancellation coefficient-sum bound of the procedure is tracked.
"""
import sys, itertools, random
import numpy as np

P = 998244353          # < 2^30 so that 8x8 products fit in int64
INV2 = pow(2, P - 2, P)
N = 8
rng = np.random.default_rng(7)


def randsym():
    a = rng.integers(0, P, size=(N, N), dtype=np.int64)
    return (a + a.T) % P


LET = [randsym() for _ in range(3)]


def mm(a, b):
    return (a @ b) % P


def jord(a, b):
    return ((mm(a, b) + mm(b, a)) % P) * INV2 % P


def assoc(word):
    m = np.eye(N, dtype=np.int64)
    for c in word:
        m = mm(m, LET[c])
    return m


def bracket_direct(word):
    return (assoc(word) + assoc(word[::-1])) % P


memo = {}      # word -> (matrix value via Jordan ops only, coefficient abs-sum bound, #moves)
maxmoves = {}


def triple2(a, t, b):
    """a t b + b t a = 2((a.t).b + (b.t).a - (a.b).t), Jordan ops only."""
    v = (jord(jord(a, t), b) + jord(jord(b, t), a) - jord(jord(a, b), t)) % P
    return (2 * v) % P


def J(word):
    """Return (value of [w]=w+w^rev computed by Jordan operations only, coefficient-sum bound)."""
    word = tuple(word)
    if word in memo:
        return memo[word]
    k = len(word)
    if k == 1:
        res = ((2 * LET[word[0]]) % P, 2)
    elif k == 2:
        res = ((2 * jord(LET[word[0]], LET[word[1]])) % P, 2)
    elif k == 3:
        res = (triple2(LET[word[0]], LET[word[1]], LET[word[2]]), 6)
    else:
        # two equal positions
        pos = None
        for i in range(k):
            for j in range(i + 1, k):
                if word[i] == word[j]:
                    pos = (i, j)
                    break
            if pos:
                break
        assert pos is not None, "needs a repeated letter (three letters, k>=4)"
        i, j = pos
        # adjacent swaps: move letter at i rightwards to j, then the displaced one back to i
        swaps = list(range(i, j)) + list(range(j - 2, i - 1, -1))
        assert len(swaps) % 2 == 1
        cur = list(word)
        sign = 1
        acc = np.zeros((N, N), dtype=np.int64)
        csum = 0
        nmoves = 0

        def rot_left(cur, sign, acc, csum):
            # [a u] = -[u a] + 2 a o [u]
            a, u = cur[0], cur[1:]
            val, cs = J(u)
            term = (2 * jord(LET[a], val)) % P
            acc = (acc + sign * term) % P
            return u + [a], -sign, acc, csum + 2 * cs

        def rot_right(cur, sign, acc, csum):
            # [u a] = -[a u] + 2 a o [u]
            a, u = cur[-1], cur[:-1]
            val, cs = J(u)
            term = (2 * jord(LET[a], val)) % P
            acc = (acc + sign * term) % P
            return [a] + u, -sign, acc, csum + 2 * cs

        def exch(cur, sign, acc, csum):
            # [a u b] = -[b u a] + (a[u]b + b[u]a)
            a, u, b = cur[0], cur[1:-1], cur[-1]
            val, cs = J(u)
            term = triple2(LET[a], val, LET[b])
            acc = (acc + sign * term) % P
            return [b] + u + [a], -sign, acc, csum + 6 * cs

        for p in swaps:
            # swap positions p, p+1 (0-based): rotate left p+1 times, exchange, rotate back
            for _ in range(p + 1):
                cur, sign, acc, csum = rot_left(cur, sign, acc, csum)
                nmoves += 1
            cur, sign, acc, csum = exch(cur, sign, acc, csum)
            nmoves += 1
            for _ in range(p + 1):
                cur, sign, acc, csum = rot_right(cur, sign, acc, csum)
                nmoves += 1
        assert tuple(cur) == word and sign == -1
        # [w] = acc - [w]  =>  [w] = acc/2
        res = ((acc * INV2) % P, csum / 2)
        maxmoves[k] = max(maxmoves.get(k, 0), nmoves)
    memo[word] = res
    return res


def check(word):
    val, cs = J(word)
    ok = np.array_equal(val % P, bracket_direct(word))
    return ok, cs


if __name__ == "__main__":
    sys.setrecursionlimit(10000)
    KFULL = int(sys.argv[1]) if len(sys.argv) > 1 else 8
    worst = {}
    for k in range(1, KFULL + 1):
        bad = 0
        mx = 0
        for w in itertools.product(range(3), repeat=k):
            ok, cs = check(w)
            bad += (not ok)
            mx = max(mx, cs)
        worst[k] = mx
        print(f"k={k}: all {3**k} words, failures={bad}, max coeff-sum bound={mx:.3e}, "
              f"4000^k={4000.0**k:.3e}, max moves={maxmoves.get(k, 0)}")
    # the words that actually occur in Z* y Z and Z y Z* (letters: 0=b, 1=A, 2=y)
    pj = {1: [(), (0,), (0, 0)], 2: [(), (0, 0)], 3: [(), (0,), (0, 0)]}  # supports of p_j (superset)
    words = set()
    for j in (1, 2, 3):
        for jj in (1, 2, 3):
            j1 = j % 3 + 1
            jj1 = jj % 3 + 1
            for a in pj[j1]:
                for b_ in pj[j]:
                    for c in pj[jj]:
                        for d in pj[jj1]:
                            words.add(a + (1,) + b_ + (2,) + c + (1,) + d)
                            words.add(b_ + (1,) + a + (2,) + d + (1,) + c)
    bad = 0
    mx = {}
    for w in sorted(words, key=len):
        ok, cs = check(w)
        bad += (not ok)
        mx[len(w)] = max(mx.get(len(w), 0), cs)
    print(f"sandwich words: {len(words)} words, failures={bad}")
    for k in sorted(mx):
        print(f"  length {k}: max coeff-sum bound {mx[k]:.3e}  vs 4000^k={4000.0**k:.3e}")
    print("max moves per length:", maxmoves)

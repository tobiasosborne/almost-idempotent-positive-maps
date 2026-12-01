"""Exact N2 and N3 radius checks. Decimals are used only for display."""
from decimal import Decimal, localcontext
from fractions import Fraction


def power(exponent):
    return Fraction(10) ** exponent


def report(label, value):
    with localcontext() as ctx:
        ctx.prec = 25
        x = Decimal(value.numerator) / Decimal(value.denominator)
        print(f"{label}: {x:.12E}, log10 = {x.log10():.9f}")


R_C, t_C = power(311), power(-320)
K_max = 10**7
R_B, t_B = 4096 * K_max, power(-4) / K_max**2
R = max(1, R_C, R_B)
D = 2 * 10**11 * (1 + 192 * R)
tau = min(Fraction(1, 4), t_C / 2, t_B / 2)
M = 1000 * 44499666465214834958528692850966528


def n2_radius(column_cost):
    return power(-110) * tau / (20 * R * D * (column_cost + 1))


epsilon = power(-1105)
report("N2 with M replaced by 10^38", n2_radius(10**38))
report("N2 with the verified M", n2_radius(M))
assert epsilon <= n2_radius(M) < 10 * epsilon

eta = power(-1108)
slope = 5 + 485 * R_B
eta1, delta1 = power(-70), power(-35) / 8
limits = {
    "spectral": Fraction(1, 16),
    "N2 / 485": epsilon / 485,
    "Albert map": eta1,
    "Albert inclusion": delta1 / (485 * R_B),
    "repair": power(-12) / slope,
}
for name, limit in limits.items():
    report(name, limit)
assert eta <= min(limits.values()) == epsilon / 485 < 10 * eta
assert 485 * R_B * eta <= delta1
assert slope * eta <= Fraction(1, 2000 * 10**65)
assert 200000**2 * slope * eta <= 4
print("Rounded N2 = 10^-1105; rounded N3 = 10^-1108")

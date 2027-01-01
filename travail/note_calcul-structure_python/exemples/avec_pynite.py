"""La même poutre continue, avec Pynite."""
from Pynite import FEModel3D

m = FEModel3D()
m.add_material("acier", E=210e6, G=81e6, nu=0.3, rho=78.5)
m.add_section("profil", A=0.003, Iy=1e-5,
              Iz=8_000 / 210e6, J=1e-7)
for nom, x in zip("ABCD", (0, 4, 9, 13)):
    m.add_node(nom, x, 0, 0)
    m.def_support(nom, True, True, True, True, False, False)
for i, j in ("AB", "BC", "CD"):
    m.add_member(i + j, i, j, "acier", "profil")
    m.add_member_dist_load(i + j, "Fy", -10, -10)
m.analyze()

for nom in "ABCD":
    R = m.nodes[nom].RxnFY["Combo 1"]
    print(f"Appui {nom}   {R:6.2f} kN")
for barre in ("AB", "BC"):
    b = m.members[barre]
    M = -b.min_moment("Mz"), -b.max_moment("Mz")
    print(f"Travée {barre} {M[0]:6.2f} et {M[1]:6.2f} kN·m")

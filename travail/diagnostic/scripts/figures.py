# figures.py — les figures du rapport ; lu par dessins.py. Dimensions en mm, tirées de donnees/.


def barres(axe, vals, a0, a1, z, r):
    """Barres droites parallèles à x (axe 0) ou y (axe 1)."""
    return [(tube((a0, v, z), (a1, v, z), r) if axe == 0 else tube((v, a0, z), (v, a1, z), r), ACIER) for v in vals]


def rayons(c, r0, r1, retrait=10.0):
    """Goujons en 12 files : deux par face du poteau, une par angle. Rend les points à la distance r du nu du poteau."""
    f, d, pts = c / 2, c / 2 - retrait, []
    for r in (r0, *r1):
        s = r / math.sqrt(2)
        for a, b in ((1, 1), (1, -1), (-1, 1), (-1, -1)):
            pts += [(a * (f + r), b * d), (b * d, a * (f + r)), (a * (f + s), b * (f + s))]
    return pts


def contour(c, r, n=16):
    """Contour à la distance r d'un poteau carré : droites et quarts de cercle."""
    f, pts = c / 2, []
    for q, (a, b) in enumerate(((1, 1), (-1, 1), (-1, -1), (1, -1))):
        for i in range(n + 1):
            t = math.pi / 2 * (q + i / n)
            pts.append((a * f + r * math.cos(t), b * f + r * math.sin(t)))
    return pts


def figures(veut):
    D, V = [], []

    def dessin(nom, *a):
        d = Dessin(nom, *a)
        D.append(d)
        return d

    def vue(nom, *a, **k):
        V.append(nom)
        perspective(nom, *a, **k)

    fin = 2 * T
    bas = -HT - HS
    niveaux = [bas, 0.0] + [(n + 1) * H0 for n in range(N0)]

    # ==== le bâtiment ==================================================================================================
    def ecorche(renfort):
        haut = N0 * H0
        s = [q for q in batiment(renfort, dallage=False) if not (q.boite and q.bornes(2) == (haut - HD, haut) and q.bornes(0)[1] - q.bornes(0)[0] > T)]
        s += [bo(-CP / 2, T / 2, haut - HD, fin + CP / 2, fin + CP / 2, haut, BETON)]
        s += [bo(i * T, j * T + (900 if j == 0 else 0), -HDA, (i + 1) * T, (j + 1) * T, 0, DALLAGE) for i in range(2) for j in range(2)]
        return s + [bo(-900, 900, -HDA - 300, fin + 900, fin + 900, -HDA, FORME), bo(-900, 900, bas - 350, fin + 900, fin + 900, -HDA - 300, SOL)]

    # la même vue à chaque temps de l'étude : ouvrage existant, projet, travaux
    vue_bat = ((-9500, -17500, 9800), (4550, 3300, 2500), 30, (2079, 1250))
    if veut("bat_existant"):
        vue("bat_existant", ecorche(False), *vue_bat, [
            ("dalle 18 cm", (9300, 3600, N0 * H0), (.80, .10), "d"),
            ("poutre 30 × 50", (T, 1000, N0 * H0 - 400), (.58, .06), "d"),
            ("poteau 30 × 30", (0, -CP / 2, 1200), (.17, .62), "g"),
            ("semelle 1,50 × 1,50 m", (fin - 200, -AS / 2, -HT - 200), (.82, .78), "d"),
            ("dallage 15 cm", (fin - 1200, 1400, 0), (.87, .58), "d")])
    if veut("bat_projet"):
        s = ecorche(False)
        for q in machine():
            q.teinte = ROUGE
            s.append(q)
        for i, (x, y) in enumerate(((6000, 1300), (7300, 1300), (8600, 1300), (6000, 2500), (7300, 2500))):
            s += [bo(x, y, H0, x + 1000, y + 1000, H0 + 140, BOIS), bo(x + 40, y + 40, H0 + 140, x + 960, y + 960, H0 + (1300 if i % 2 else 900), ROUGE)]
        s += [bo(6500, 1300, 120, 8100, 2300, 800, ROUGE), bo(7300, 1350, 800, 8050, 2250, 1250, ROUGE), bo(6400, 1400, 60, 6500, 2200, 1900, ROUGE), bo(5400, 1500, 60, 6400, 1650, 110, ROUGE), bo(5400, 1950, 60, 6400, 2100, 110, ROUGE)]
        s += [bo(x, y, 0, x + 350, y + 150, 350, NOIR) for x in (6600, 7600) for y in (1200, 2250)]
        vue("bat_projet", s, *vue_bat, [
            ("machine, %d kN sur un pied" % round(X["machine"]["F"]), (XR + 100, T / 2 + 100, H0 + 1300), (.24, .10), "g"),
            ("stockage 7,5 kN/m²", (8800, 1400, H0 + 900), (.84, .40), "d"),
            ("chariot, roue 30 kN", (8000, 1300, 500), (.84, .62), "d")])
    if veut("bat_travaux"):
        vue("bat_travaux", ecorche(True) + machine(), *vue_bat, [
            ("machine", (XR + 100, T / 2 + 100, H0 + 1300), (.17, .26), "g"),
            (RF["nom"] + " ajouté", (XR, 300, H0 - HD - 250), (.17, .47), "g"),
            ("poteau neuf " + PN["nom"], (XR, -50, 1200), (.17, .62), "g"),
            ("semelle neuve", (XR - 300, -AN / 2, -HT - 200), (.17, .84), "g")])

    for nom, neuf in (("plan", False), ("plan_travaux", True)):
        if not veut(nom):
            continue
        z = 1200.0
        s, c = rogner(batiment(neuf), 2, z, -1)
        d = dessin(nom, 135, 135, 100, "plan", z, (4050, 4050))
        d.solides(s)
        d.coupe(c)
        for x in AXES:
            for y in AXES:
                k = AS / 2
                d.ligne([(x - k, y - k), (x + k, y - k), (x + k, y + k), (x - k, y + k)], GRIS, 0.18, True, True)
            for y0, y1 in ((CP / 2, T - CP / 2), (T + CP / 2, fin - CP / 2)):
                for u in (x - BW / 2, x + BW / 2):
                    d.ligne([(u, y0), (u, y1)], NOIR, 0.25, True)
        if neuf:
            for y in (0, T):
                k = AN / 2
                d.ligne([(XR - k, y - k), (XR + k, y - k), (XR + k, y + k), (XR - k, y + k)], NEUF, 0.25, True, True)
            d.ligne([(XR, 0), (XR, T)], NEUF, 0.7)
            d.ligne([(XR - 100, T / 2 - 100), (XR + 1600, T / 2 - 100), (XR + 1600, T / 2 + 1200), (XR - 100, T / 2 + 1200)], MACHINE, 0.25, True, True)
        for a, b in ((CP / 2, T - CP / 2), (T + CP / 2, fin - CP / 2)):
            d.cote(a, -CP / 2, b, -CP / 2, ("v", -2250))
            d.cote(-CP / 2, a, -CP / 2, b, ("u", -2250))
        d.chaine([0, XR, T, fin] if neuf else [0, T, fin], ("v", -1600), -CP / 2)
        d.chaine([0, T, fin], ("u", -1600), -CP / 2)
        d.texte(5350, 7900, "poutre %d x %d" % (BW, HP))
        d.texte(5350, 7480, "au-dessus")
        d.texte(5900, 5950, "semelle %d x %d" % (AS, AS), GRIS)
        d.texte(1200, 7900, "portée de la dalle")
        d.ligne([(500, 7650), (4500, 7650)], ep=0.25)
        for u, k in ((500, 1), (4500, -1)):
            d.ligne([(u + k * 220, 7730), (u, 7650), (u + k * 220, 7570)], ep=0.25)
        if neuf:
            d.texte(2750, 1350, RF["nom"], NEUF)
            d.texte(2750, 930, "2 niveaux", NEUF)
            d.texte(2750, 3200, "machine", MACHINE)
            for u0, u1, t in ((-1200, -850, -1200), (10350, 10750, 10450)):
                d.ligne([(u0, 2400), (u1, 2400)], ep=0.7)
                d.texte(t, 2700, "A")
            for v0, v1, t in ((-1150, -550, -1150), (10250, 10800, 10450)):
                d.ligne([(2700, v0), (2700, v1)], ep=0.7)
                d.texte(2850, t, "B")

    if veut("coupe_AA"):
        y = 2400.0
        s, c = rogner([*batiment(), *machine()], 1, y, 1)
        d = dessin("coupe_AA", 176, 114, 75, "nord", -y, (5750, 1875))
        d.solides(s)
        d.coupe(c)
        d.ligne([(-1300, -HDA), (0, -HDA)], ep=0.5)
        d.ligne([(fin, -HDA), (fin + 1300, -HDA)], ep=0.5)
        d.chaine([-AS / 2, AS / 2], ("v", -1150), bas)
        d.chaine([XR - AN / 2, XR + AN / 2], ("v", -1150), bas)
        d.chaine([0, XR, T, fin], ("v", -1650), bas)
        d.chaine([CP / 2, T - CP / 2, T + CP / 2, fin - CP / 2], ("v", -2150), bas)
        d.chaine(niveaux, ("u", fin + 1500), fin + AS / 2)
        d.cote(fin + AS / 2, bas, fin + AS / 2, niveaux[-1], ("u", fin + 2050))
        d.chaine([H0, 2 * H0 - HP, 2 * H0], ("u", -520), -CP / 2)
        d.texte(5500, 5250, "poutre %d x %d" % (BW, HP))
        d.texte(7600, 5560, "dalle %d" % HD)
        d.rappel(RF["nom"], (XR + 60, 2 * H0 - HD - 300), (XR + 500, 5000), NEUF)
        d.rappel(PN["nom"], (XR + 50, 1500), (XR + 400, 1800), NEUF)
        d.texte(5350, 1500, "poteau %d x %d" % (CP, CP))
        d.texte(6600, 60, "dallage %d" % HDA)
        d.texte(XR + 150, H0 + 1580, "machine", MACHINE)

    if veut("coupe_BB"):
        x = 2700.0
        s, c = rogner(batiment(), 0, x, -1)
        d = dessin("coupe_BB", 176, 114, 75, "ouest", x, (5750, 1875))
        pieds = [bo(XR - 100, T / 2 - 100, H0, XR + 100, T / 2 + 100, H0 + 20, MACHINE), bo(XR - 50, T / 2 - 50, H0 + 20, XR + 50, T / 2 + 50, H0 + 300, MACHINE)]
        d.solides([*s, *pieds])
        d.coupe(c)
        d.ligne([(-1300, -HDA), (0, -HDA)], ep=0.5)
        d.ligne([(fin, -HDA), (fin + 1300, -HDA)], ep=0.5)
        f = H0 + 300
        d.ligne([(T / 2, f + 900), (T / 2, f)], ROUGE, 0.7)
        k = d.ligne([(T / 2, f), (T / 2 - 70, f + 220), (T / 2 + 70, f + 220)], ROUGE, 0.25, ferme=True)
        d.hachure(k, "Solid", 1, ROUGE)
        d.texte(T / 2 + 150, f + 650, "machine %d kN" % round(X["machine"]["F"]), ROUGE)
        d.chaine([-AN / 2, AN / 2], ("v", -1150), bas)
        d.chaine([T - AN / 2, T + AN / 2], ("v", -1150), bas)
        d.chaine([0, T, fin], ("v", -1650), bas)
        d.cote(-CP / 2, bas, fin + CP / 2, bas, ("v", -2150))
        d.chaine(niveaux, ("u", fin + 1500), fin + AS / 2)
        d.cote(fin + AS / 2, bas, fin + AS / 2, niveaux[-1], ("u", fin + 2050))
        zi = H0 - HD - RF["cale"]
        d.chaine([-HT, zi - RF["h"], zi], ("u", -520), -110)
        d.rappel("%s, portée %d" % (RF["nom"], T), (1300, zi - 200), (1700, 1900), NEUF)
        d.rappel("poteau neuf " + PN["nom"], (T, 900), (T + 600, 1250), NEUF)
        d.rappel("poutre existante, en arrière", (6000, H0 - 350), (6250, 2000))
        d.rappel("semelle neuve %d" % AN, (AN / 2 - 100, -HT - 200), (1100, -500), NEUF)

    if veut("elevation"):
        d = dessin("elevation", 135, 82, 100, "est", 2000, (-4500, 2350))
        d.solides(batiment(False))
        d.ligne([(-fin - 1200, -HDA), (1200, -HDA)], ep=0.5)
        d.chaine([-fin, -T, 0], ("v", -1300), bas)
        for z in (0, H0, 2 * H0):
            d.niveau(900, z, ("%+d" % z) if z else "0")
        d.texte(-9700, 5050, "poutre de rive %d x %d" % (BW, HP))
        d.rappel("dallage, tranche", (-6600, -80), (-7000, 700))

    # ==== dalle et poutre ==============================================================================================
    ed, ep_, eo = E["dalle"], E["poutre"], E["poutre"]["o"]
    enr = 30.0
    zb, zd, zr = -mm(ep_["d"]), -mm(ed["d"]), -mm(ed["dr"])
    cad = BW / 2 - enr - ep_["cadre"] / 2
    ub = [(-cad + ep_["cadre"] / 2 + eo / 2) * (1 - 2 * i / (ep_["n"] - 1)) for i in range(ep_["n"])]
    if veut("section_poutre"):
        d = dessin("section_poutre", 176, 82, 10, "nord", 0, (20, -235))
        s = [bo(-600, 0, -HD, 600, 200, 0, BETON), bo(-BW / 2, 0, -HP, BW / 2, 200, -HD, POUTRE)]
        d.solides(s)
        te = [(-600, 0), (600, 0), (600, -HD), (BW / 2, -HD), (BW / 2, -HP), (-BW / 2, -HP), (-BW / 2, -HD), (-600, -HD)]
        d.ligne([te[7], te[6], te[5], te[4], te[3], te[2]], ep=0.5)
        d.ligne(te[:2], ep=0.5)
        d.beton(te)
        z0, z1 = zb - eo / 2 - ep_["cadre"] / 2, -enr - ep_["cadre"] / 2
        d.ligne([(-cad, z0), (cad, z0), (cad, z1), (-cad, z1)], ACIER, 0.8, ferme=True)
        for u in ub:
            d.cercle(u, zb, eo / 2)
        for u in (-cad + 9, cad - 9):
            d.cercle(u, z1 - 9, 5, GRIS)
        for k in (-1, 1):
            d.ligne([(k * 600, zd), (k * (BW / 2 - 100), zd)], ACIER, 0.9)
            for i in range(2):
                d.cercle(k * (BW / 2 + 100 + 250 * i), zr, 4.5)
        d.cote(-BW / 2, -HP, BW / 2, -HP, ("v", -HP - 80))
        d.chaine([-HP, -HD, 0], ("u", 690), 600)
        d.cote(600, -HP, 600, 0, ("u", 770))
        d.cote(-600, zd, -600, 0, ("u", -680))
        d.cote(-BW / 2, zb, -BW / 2, 0, ("u", -420))
        d.rappel("4 HA %d" % eo, (ub[0], zb), (230, -470))
        d.rappel("cadres HA %d / %d" % (ep_["cadre"], mm(ep_["pas"])), (cad, -330), (230, -330))
        d.rappel("%s, Ø 9 / 100" % ed["treillis"], (300, zd), (330, -240))
        d.rappel("montage", (-cad + 9, z1 - 9), (-200, 70))
        d.rappel("Ø 9 / 250", (-BW / 2 - 350, zr), (-540, -250))
    if veut("vue_poutre"):
        L = 2300.0
        s = [bo(-900, 700, -HD, 900, L, 0, BETON), bo(-BW / 2, 700, -HP, BW / 2, L, -HD, POUTRE)]
        a = barres(1, ub, 0, 800, zb, eo / 2) + barres(1, (-cad + 9, cad - 9), 0, 800, -enr - 17, 5)
        z0, z1, r = zb - eo / 2 - 4, -enr - 4, ep_["cadre"] / 2
        for i in range(4):
            y = 60 + i * mm(ep_["pas"])
            for p, q in (((-cad, z0), (cad, z0)), ((cad, z0), (cad, z1)), ((cad, z1), (-cad, z1)), ((-cad, z1), (-cad, z0))):
                a.append((tube((p[0], y, p[1]), (q[0], y, q[1]), r), ACIER))
        for k in (-1, 1):
            a += [(tube((k * 60, 60 + i * 100, zd), (k * 850, 60 + i * 100, zd), 4.5), ACIER) for i in range(7)]
            a += [(tube((k * u, 20, zr), (k * u, 760, zr), 4.5), ACIER) for u in (300, 550, 800)]
        vue("vue_poutre", s, (-1750, -2150, 700), (0, 620, -250), 27, (2079, 1050), [
            ("treillis " + ed["treillis"], (-700, 160, zd), (.15, .62), "g"),
            ("cadres HA %d tous les %d cm" % (ep_["cadre"], ep_["pas"] * 100), (-cad, 60, -330), (.25, .84), "g"),
            ("4 HA %d" % eo, (ub[0], 0, zb), (.72, .92), "d"),
            ("dalle", (700, 1300, 0), (.88, .20), "d")], a)

    # ==== renfort ======================================================================================================
    ch = RF["cale"]
    if veut("section_renfort"):
        d = dessin("section_renfort", 84, 86, 10, "nord", 0, (55, -270))
        zi = -HD - ch - RF["h"] / 2
        s = [bo(-300, 0, -HD, 300, 200, 0, BETON), bo(-RF["b"] / 2, 0, -HD - ch, RF["b"] / 2, 200, -HD, SEMELLE), Solide(1, 0, 200, dec(profil_i(RF["h"], RF["b"], RF["tw"], RF["tf"]), 0, zi), NEUF)]
        d.solides(s)
        d.coupe([s[2]])
        d.beton([(-300, -HD), (300, -HD), (300, 0), (-300, 0)])
        d.ligne([(-300, 0), (300, 0)], ep=0.5)
        d.ligne([(-300, -HD), (300, -HD)], ep=0.5)
        d.ligne([(-300, zd), (300, zd)], ACIER, 0.9)
        d.chaine([-HD - ch - RF["h"], -HD - ch, -HD, 0], ("u", 380), 300)
        d.cote(-RF["b"] / 2, -HD - ch - RF["h"], RF["b"] / 2, -HD - ch - RF["h"], ("v", -HD - ch - RF["h"] - 80))
        d.rappel("mortier", (-60, -HD - ch / 2), (-140, -270))
        d.texte(30, -420, RF["nom"], NEUF)
        d.texte(30, -460, RF.get("acier", "S235"), NEUF)
    if veut("vue_renfort"):
        s = [q for q in batiment(dallage=False) if q.bornes(2)[0] < H0 and q.bornes(2)[1] <= H0]
        s = rogner(rogner(s, 0, 6200, -1)[0], 1, 6200, -1)[0]
        s.append(bo(-3000, -5000, -HDA, 9000, 9000, 0, DALLAGE))
        vue("vue_renfort", s, (5300, -4300, 1500), (2450, 2000, 1750), 66, (1063, 1063), [
            (RF["nom"], (XR + 4, 900, H0 - HD - 200), (.34, .10), "g"),
            (PN["nom"], (XR, -60, 1300), (.34, .60), "g")])

    # ==== semelles =====================================================================================================
    ES, EP = E["semelle"], E["poteau"]
    nbs, pas, za = 10, 150.0, -HT - mm(ES["d"])
    us = [(i - (nbs - 1) / 2) * pas for i in range(nbs)]
    pa = CP / 2 - mm(EP["c"])
    if veut("semelle_coupe"):
        d = dessin("semelle_coupe", 87, 80, 25, "nord", 0, (130, -190))
        s = [bo(-AS / 2, 0, bas, AS / 2, 500, -HT, SEMELLE), bo(-CP / 2, 0, -HT, CP / 2, 150, 520, POUTRE)]
        d.solides(s)
        d.coupe([bo(-AS / 2, -1, bas, AS / 2, 1, -HT, SEMELLE), bo(-CP / 2, -1, -HT, CP / 2, 1, 520, POUTRE)])
        for k in (-1, 1):
            d.ligne([(k * AS / 2 + k * 200, 0), (k * CP / 2, 0)], ep=0.35)
            d.ligne([(k * pa, 520), (k * pa, za + 14), (k * (pa + 220), za + 14)], ACIER, 0.64)
            for v in range(3):
                d.ligne([(-pa, 60 + v * 160), (pa, 60 + v * 160)], ACIER, 0.24)
        d.ligne([(-AS / 2 + 50, za + 90), (-AS / 2 + 50, za - 6), (AS / 2 - 50, za - 6), (AS / 2 - 50, za + 90)], ACIER, 0.48)
        for u in us:
            d.cercle(u, za + 6, 6)
        d.cote(-AS / 2, bas, AS / 2, bas, ("v", bas - 200))
        d.chaine([-AS / 2, -CP / 2, CP / 2, AS / 2], ("v", bas - 390), bas)
        d.chaine([bas, -HT, 0], ("u", AS / 2 + 270), AS / 2)
        d.rappel("4 HA %d" % EP["o"], (pa, 380), (320, 440))
        d.rappel("HA 12 / 150", (us[6], za + 6), (235, -150))
        d.texte(-900, 25, "sol fini")
    if veut("semelle_plan"):
        d = dessin("semelle_plan", 87, 80, 25, "plan", 0, (110, -190))
        k = AS / 2
        d.solides([bo(-k, -k, bas, k, k, -HT, SEMELLE), bo(-CP / 2, -CP / 2, -HT, CP / 2, CP / 2, -1, POUTRE)])
        for u in us:
            for a, b in ([(-k + 50, -CP / 2), (CP / 2, k - 50)] if abs(u) < CP / 2 else [(-k + 50, k - 50)]):
                d.ligne([(u, a), (u, b)], ACIER, 0.35)
                d.ligne([(a, u), (b, u)], ACIER, 0.35)
        d.coupe([bo(-CP / 2, -CP / 2, -1, CP / 2, CP / 2, 1, POUTRE)])
        for a, b in ((1, 1), (1, -1), (-1, 1), (-1, -1)):
            d.cercle(a * pa, b * pa, 8)
        d.cote(-k, -k, k, -k, ("v", -k - 330))
        d.chaine([us[0], us[1], us[2]], ("v", -k - 170), -k)
        d.chaine([-k, -CP / 2, CP / 2, k], ("u", k + 190), k)
        d.cote(k, -k, k, k, ("u", k + 380))
    if veut("vue_semelle"):
        k = AS / 2
        s = [Solide(2, bas, -HT, [(-k, 0), (0, 0), (0, -k), (k, -k), (k, k), (-k, k)], SEMELLE), bo(-CP / 2, -CP / 2, -HT, CP / 2, CP / 2, 700, POUTRE)]
        a = [(tube((u, -k + 50, za - 6), (u, k - 50 if u < 0 else -k + 60, za - 6), 6), ACIER) for u in us if u < 0]
        a = [(tube((u, -k + 50, za - 6), (u, 20, za - 6), 6), ACIER) for u in us if u < 0] + [(tube((-k + 50, u, za + 6), (20, u, za + 6), 6), ACIER) for u in us if u < 0]
        a += [(tube((-pa, -pa, za + 14), (-pa, -pa, -HT), 8), ACIER)]
        s.append(bo(-k, -k, bas, 0, 0, bas + 30, SEMELLE))
        vue("vue_semelle", s, (-2300, -2700, 1500), (0, 0, -160), 34, (1028, 945), [
            ("HA 12 / 15 cm, deux sens", (us[1], -k + 60, za), (.62, .95), "d"),
            ("attentes", (-pa, -pa, -HT - 60), (.20, .30), "g")], a)

    EF = E["filante"]
    fb, ft, fh, fe = mm(EF["B"]), mm(EF["t"]), mm(EF["h"]), mm(EF["ex"])
    if veut("filante_coupe"):
        d = dessin("filante_coupe", 87, 66, 20, "nord", 0, (110, 60))
        s = [bo(-fb / 2, 0, -fh, fb / 2, 300, 0, SEMELLE), bo(fe - ft / 2, 0, 0, fe + ft / 2, 300, 520, POUTRE)]
        d.solides(s)
        d.coupe([bo(-fb / 2, -1, -fh, fb / 2, 1, 0, SEMELLE), bo(fe - ft / 2, -1, 0, fe + ft / 2, 1, 520, POUTRE)])
        z = -mm(EF["d"])
        d.ligne([(-fb / 2 + 50, z + 80), (-fb / 2 + 50, z), (fb / 2 - 50, z), (fb / 2 - 50, z + 80)], ACIER, 0.5)
        for i in range(4):
            d.cercle((i - 1.5) * 220, z + 9, 4, GRIS)
        d.ligne([(0, -fh - 40), (0, 600)], GRIS, 0.18, True)
        d.ligne([(fe, -fh + 60), (fe, 600)], ROUGE, 0.18, True)
        d.cote(-fb / 2, -fh, fb / 2, -fh, ("v", -fh - 170))
        d.cote(fe - ft / 2, 520, fe + ft / 2, 520, ("v", 590), "%d" % ft)
        d.cote(fb / 2, -fh, fb / 2, 0, ("u", fb / 2 + 170))
        d.rappel("décalage %d" % fe, (fe, 330), (260, 400), ROUGE)
        d.rappel("HA 10 / 200", (fb / 2 - 120, z), (300, 160))
    if veut("vue_filante"):
        s = [bo(-fb / 2, 0, -fh, fb / 2, 2600, 0, SEMELLE), bo(fe - ft / 2, 0, 0, fe + ft / 2, 2600, 900, POUTRE), bo(-1100, 700, -fh - 250, 1100, 2600, -fh, SOL)]
        a = [(tube((-fb / 2 + 50, -350 + i * 200, -mm(EF["d"])), (fb / 2 - 50, -350 + i * 200, -mm(EF["d"])), 5), ACIER) for i in range(2)] + barres(1, [(i - 1.5) * 220 for i in range(4)], -420, 10, -mm(EF["d"]) + 9, 4)
        vue("vue_filante", s, (-2300, -2500, 1500), (0, 700, 180), 34, (1028, 780), [("aciers en travers", (-250, -350, -240), (.60, .97), "g")], a)

    # ==== poinçonnement ================================================================================================
    PO, RM = E["poinconnement"], X["remede"]
    c, hd, dp = mm(PO["c"]), mm(PO["h"]), mm(PO["d"])
    r0, sr, nc = mm(RM["premier"]), mm(RM["sr"]), RM["contours"]
    rr = [r0 + sr * i for i in range(nc)]
    files = rayons(c, r0, rr[1:])
    if len(files) != RM["nb"] * nc:
        raise ValueError("le plan des goujons ne suit plus le calcul : %d par contour" % RM["nb"])
    ext, o2 = mm(RM["rout"]), PO["goujons"]["o"] / 2
    if veut("goujons_plan"):
        d = dessin("goujons_plan", 87, 87, 20, "plan", 0, (80, -50))
        d.solides([bo(-720, -720, -hd, 720, 720, -10, BETON)])
        d.coupe([bo(-c / 2, -c / 2, -20, c / 2, c / 2, 5, POUTRE)])
        for x, y in files:
            d.cercle(x, y, 9)
        d.ligne(contour(c, 2 * dp), ROUGE, 0.35, True, True)
        d.ligne(contour(c, ext), NOIR, 0.35, True, True)
        d.rappel("u1", (-c / 2 - 2 * dp * .7071, c / 2 + 2 * dp * .7071), (-560, 620), ROUGE)
        d.rappel("dernier contour utile", (c / 2 - 60, -c / 2 - ext), (120, -790))
        d.cote(720, -c / 2, 720, c / 2, ("u", 840))
        d.cote(c / 2 + rr[0], -c / 2 + 10, c / 2 + rr[0], c / 2 - 10, ("u", 640))
    if veut("goujons_coupe"):
        d = dessin("goujons_coupe", 135, 58, 10, "nord", 0, (20, -95))
        d.solides([bo(-560, 0, -hd, 560, 200, 0, BETON), bo(-c / 2, 0, -hd - 130, c / 2, 200, -hd, POUTRE)])
        d.ligne([(-560, 0), (560, 0)], ep=0.5)
        for k in (-1, 1):
            d.ligne([(k * 560, -hd), (k * c / 2, -hd), (k * c / 2, -hd - 130)], ep=0.5)
        d.ligne([(-560, -dp + 160), (560, -dp + 160)], ACIER, 1.0)
        zt = -(hd - dp)
        d.beton([(-560, 0), (560, 0), (560, -hd), (c / 2, -hd), (c / 2, -hd - 130), (-c / 2, -hd - 130), (-c / 2, -hd), (-560, -hd)])
        d.ligne([(-560, zt), (560, zt)], ACIER, 1.0)
        for k in (-1, 1):
            for r in rr:
                u = k * (c / 2 + r)
                d.ligne([(u, -hd + 25), (u, -22)], ACIER, 0.8)
                for z in (-hd + 25, -22):
                    d.ligne([(u - 12, z), (u + 12, z)], ACIER, 1.0)
        d.ligne([(-c / 2, -hd), (-c / 2 - 2 * dp, 0)], ROUGE, 0.35, True)
        d.chaine([c / 2, *[c / 2 + r for r in rr]], ("v", -hd - 80), -hd)
        d.cote(-c / 2, -hd - 130, c / 2, -hd - 130, ("v", -hd - 100), "%d" % c)
        d.cote(560, -hd, 560, 0, ("u", 640))
        d.cote(-560, -hd, -560, zt, ("u", -610), "d = %d" % dp)
        d.rappel("goujon Ø %d" % PO["goujons"]["o"], (c / 2 + rr[1], -8 - 14), (420, 80))
        d.rappel("rupture à craindre", (-c / 2 - 200, -hd + 200 * hd / (2 * dp)), (-250, 80), ROUGE)
    pl, ep, jt = mm(RM["coteP"]), mm(PO["platine"]["ep"]), mm(PO["platine"]["joint"])
    zp = -hd - jt - ep
    if veut("platine_coupe"):
        d = dessin("platine_coupe", 87, 60, 20, "nord", 0, (90, -230))
        d.solides([bo(-700, 0, -hd, 700, 300, 0, BETON), bo(-pl / 2, 0, -hd - jt, pl / 2, 300, -hd, SEMELLE), bo(-pl / 2, 0, zp, pl / 2, 300, -hd - jt, NEUF), bo(-c / 2, 0, -hd - 420, c / 2, 300, zp, POUTRE)])
        d.coupe([bo(-700, -1, -hd, 700, 1, 0, BETON), bo(-c / 2, -1, -hd - 420, c / 2, 1, zp, POUTRE)])
        d.ligne([(-pl / 2, zp), (pl / 2, zp), (pl / 2, -hd - jt), (-pl / 2, -hd - jt)], ep=0.5, ferme=True)
        d.cote(-c / 2, -hd - 420, c / 2, -hd - 420, ("v", -hd - 530))
        d.cote(-pl / 2, 0, pl / 2, 0, ("v", 150), "platine %d" % pl)
        d.cote(700, -hd, 700, 0, ("u", 820))
        d.rappel("platine ép. %d" % ep, (pl / 2 - 40, zp + ep / 2), (340, -430), NEUF)
        d.rappel("mortier %d" % jt, (-pl / 2 + 30, -hd - jt / 2), (-330, -430))
    if veut("vue_goujons"):
        k = 760.0
        s = [Solide(2, -hd, 0, [(-k, 0), (0, 0), (0, -k), (k, -k), (k, k), (-k, k)], BETON), bo(-c / 2, -c / 2, -hd - 900, c / 2, c / 2, -hd, POUTRE)]
        a = []
        for x, y in files:
            if x < 5 and y < 5:
                a.append((tube((x, y, -hd + 25), (x, y, -20), 5), ACIER))
                a += [(tube((x, y, z), (x, y, z + 7), 13), ACIER) for z in (-hd + 22, -24)]
        for i in range(8):
            v = -k + 45 + i * 100
            a += [(tube((v, -k + 10, -36), (v, 20, -36), 6), GRIS), (tube((-k + 10, v, -24), (20, v, -24), 6), GRIS)]
        vue("vue_goujons", s, (-1900, -2350, 1150), (-60, -60, -330), 38, (1028, 1028), [
            ("goujons, 3 contours", (-c / 2 - rr[2] * .7071, -c / 2 - rr[2] * .7071, -150), (.34, .84), "g"),
            ("aciers du haut", (-k + 45, -k + 60, -36), (.34, .70), "g")], a)
    if veut("vue_platine"):
        k = 900.0
        s = [bo(-k, -k, -hd, k, k, 0, BETON), bo(-pl / 2, -pl / 2, -hd - jt, pl / 2, pl / 2, -hd, SEMELLE), bo(-pl / 2, -pl / 2, zp, pl / 2, pl / 2, -hd - jt, NEUF), bo(-c / 2, -c / 2, -hd - 1100, c / 2, c / 2, zp, POUTRE)]
        vue("vue_platine", s, (-1900, -2500, -1350), (0, 0, -480), 43, (1028, 709), [("platine %d × %d cm" % (pl / 10, pl / 10), (-pl / 2 + 40, -pl / 2, -hd - 30), (.36, .88), "g")])

    # ==== dallage ======================================================================================================
    ED = E["dallage"]
    e1 = mm(ED["couches"][0]["ep"])
    es = ["Es = %d MPa" % q["Es"] for q in ED["couches"]]
    roue = lambda x, y, z: (Cylinder(Circle(Plane(Point3d(x, y - 60, z + 150), Vector3d(0, 1, 0)), 150), 120).ToBrep(True, True), MACHINE)
    if veut("dallage_coupe"):
        d = dessin("dallage_coupe", 135, 92, 10, "nord", 0, (30, -150))
        s = [bo(-560, 0, -HDA, -4, 200, 0, DALLAGE), bo(4, 0, -HDA, 560, 200, 0, DALLAGE), bo(-560, 0, -HDA - e1, 560, 200, -HDA, FORME), bo(-560, 0, -HDA - e1 - 80, 560, 200, -HDA - e1, SOL)]
        d.solides(s)
        poser(d.geo, Cylinder(Circle(Plane(Point3d(-100, 10, 150), Vector3d(0, 1, 0)), 150), 120).ToBrep(True, True), MACHINE)
        d.coupe([bo(-560, -1, -HDA, -4, 1, 0, DALLAGE), bo(4, -1, -HDA, 560, 1, 0, DALLAGE)])
        d.ligne([(-560, -HDA - e1), (560, -HDA - e1)], ep=0.35)
        d.ligne([(-250, -HDA / 2), (250, -HDA / 2)], ACIER, 2.0)
        d.chaine([-HDA - e1, -HDA, 0], ("u", 620), 560)
        d.cote(-100, 150, 0, 150, ("v", 185))
        d.rappel("goujon de liaison", (180, -HDA / 2), (240, 70))
        d.texte(-520, -HDA - 60, "couche de forme : " + es[0])
        d.texte(-520, -HDA - e1 - 60, "sol, 3 m : %s ; dessous : %s" % (es[1], es[2]))
        d.texte(-520, 60, "roue %d kN" % ED["roue"], MACHINE)
    if veut("vue_dallage"):
        p = 2300.0
        s = [bo(0, 0, -HDA, p, p, 0, DALLAGE), bo(-p, 8, -HDA, -8, p, 0, DALLAGE), bo(-p, 0, -HDA - e1, p, p, -HDA, FORME), bo(-p, 0, -HDA - e1 - 450, p, p, -HDA - e1, SOL), bo(-p, 0, -HDA - e1 - 600, p, p, -HDA - e1 - 450, SOL2)]
        a = [roue(150, 160, 0), roue(150, 1160, 0), (tube((150, 100, 150), (150, 1240, 150), 35), MACHINE)]
        a += [(tube((-250, 300 + i * 400, -HDA / 2), (250, 300 + i * 400, -HDA / 2), 10), ACIER) for i in range(5)]
        s[1] = bo(-p, 1200, -HDA, -8, p, 0, DALLAGE)
        vue("vue_dallage", s, (-1900, -4300, 2500), (0, 650, -330), 28, (1595, 945), [
            ("roue dans l'angle : cas le plus sévère", (150, 100, 150), (.58, .05), "d"),
            ("goujons entre panneaux", (-200, 700, -HDA / 2), (.32, .10), "g"),
            ("couche de forme 30 cm", (1700, 0, -HDA - 150), (.95, .95), "g"),
            ("dallage 15 cm", (1900, 0, -70), (.82, .16), "d")], a)
    return D, V

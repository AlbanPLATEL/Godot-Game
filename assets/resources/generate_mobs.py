# -*- coding: utf-8 -*-
"""
generate_mobs.py : génère en lot des modèles 3D low-poly (monstres, familiers, compagnons, joueur)
à partir de models_manifest.csv + d'un dossier d'images, puis les exporte en .glb.

UTILISATION (dans Blender) :
  1. Onglet "Scripting" > Open > ce fichier.
  2. Règle CSV_PATH et IMAGES_DIR ci-dessous (OUT_DIR est déjà réglé).
  3. Commence avec LIMIT = 5 pour tester, puis LIMIT = 0 pour tout générer. Clique sur "Run Script".

OU en ligne de commande (sans ouvrir Blender) :
  blender --background --python generate_mobs.py -- --csv "C:\\...\\models_manifest.csv" --images "C:\\...\\images" --limit 5
  Options : --out DOSSIER  --category monstre|familier|personnage|joueur  --id TEXTE  --limit N  --overwrite

CE QUE FAIT LE SCRIPT (et ce qu'il ne fait pas) :
  - Construit un modèle blocky low-poly selon le type ("rig" du CSV : humanoid, quadruped, winged, serpent,
    insect, floating, construct), la taille ("tier") et des mots-clés du nom (épée, bâton, cornes, cape, casque...).
  - Prend les COULEURS dans l'image qui porte le nom du monstre (sinon des couleurs par défaut selon le nom).
  - Il ne "devine" PAS la forme exacte depuis l'image : pour ça il faut un générateur IA image -> 3D.
  - Il n'ajoute ni squelette ni animation (voir Rigify / Mixamo, ou les animations procédurales du jeu).
"""
import bpy, bmesh, csv, os, re, sys, math, random, unicodedata
import numpy as np
from mathutils import Matrix, Vector, Euler

# ============================ CONFIGURATION ============================
CSV_PATH   = r"C:\CHEMIN\VERS\models_manifest.csv"      # <- à régler
IMAGES_DIR = r"C:\CHEMIN\VERS\LE\DOSSIER\D_IMAGES"      # <- à régler (sous-dossiers acceptés)
OUT_DIR    = r"C:\Users\alanp\Desktop\Autres\Développement\Antigravity RPG\Version 2\MyRPG\src\main\resources\Mob\3D"
FILTER_CATEGORY = ""    # "monstre", "familier", "personnage", "joueur" ou "" pour tout
FILTER_ID       = ""    # ex. "mon_p01" pour ne faire que la planète 1
LIMIT           = 5     # 0 = pas de limite
OVERWRITE       = False # False = ne refait pas les .glb déjà présents
# ======================================================================

if "--" in sys.argv:  # arguments en ligne de commande
    import argparse
    ap = argparse.ArgumentParser()
    ap.add_argument("--csv"); ap.add_argument("--images"); ap.add_argument("--out")
    ap.add_argument("--category", default=None); ap.add_argument("--id", default=None)
    ap.add_argument("--limit", type=int, default=None); ap.add_argument("--overwrite", action="store_true")
    a = ap.parse_args(sys.argv[sys.argv.index("--") + 1:])
    CSV_PATH = a.csv or CSV_PATH; IMAGES_DIR = a.images or IMAGES_DIR; OUT_DIR = a.out or OUT_DIR
    FILTER_CATEGORY = a.category if a.category is not None else FILTER_CATEGORY
    FILTER_ID = a.id if a.id is not None else FILTER_ID
    LIMIT = a.limit if a.limit is not None else LIMIT
    OVERWRITE = a.overwrite or OVERWRITE


# ------------------------------ utilitaires ------------------------------
def slug(s):
    s = unicodedata.normalize("NFD", str(s).lower())
    s = "".join(c for c in s if unicodedata.category(c) != "Mn")
    return re.sub(r"[^a-z0-9]+", "_", s).strip("_")

def hex2rgb(h):
    h = h.lstrip("#"); return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))

def lin(c):  # sRGB -> linéaire
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4

def mix(c, k):  # assombrit (k<1) ou éclaircit (k>1)
    return tuple(max(0, min(1, x * k)) for x in c)


# ------------------------------ couleurs ------------------------------
KW_COLORS = [  # (mots-clés, principal, secondaire, accent)
    (("squelette", "os", "liche", "crane", "ossements", "osseux"), "#cfc9b4", "#e8e3d0", "#7fe3ff"),
    (("zombie", "putride", "pestil", "plaie", "troll"), "#6f8f5e", "#8aa874", "#c6f04a"),
    (("gobelin", "gobelours", "orc", "gobloide", "kamikaze"), "#5f9b46", "#7bb85c", "#ffcf3a"),
    (("void", "stral", "scarab", "mante", "arachn", "crabe", "crabroide", "insect", "tisseuse"), "#3b4f86", "#5d78b8", "#ff5cd1"),
    (("demon", "imp", "succube", "abime", "enfer", "flamme", "magma", "lave", "feu"), "#a3302a", "#d1583a", "#ffb02e"),
    (("givre", "glace", "gel", "neige", "ourson"), "#8fc9e8", "#d6f1fb", "#56d4ff"),
    (("foudre", "eclair", "tempete", "orage", "tornade"), "#d9b934", "#fff2a0", "#7fd6ff"),
    (("golem", "automate", "dronien", "titano", "mecan", "rouage", "acier", "fer", "vapeur", "executeur"), "#7d8591", "#a3acb8", "#ffa53a"),
    (("myco", "champignon", "spore", "sylvestre", "sporeur", "toxi"), "#8a5fb0", "#c9a5e0", "#fff07a"),
    (("spectre", "ombre", "banshee", "fantome", "faucheur", "faucheuse", "neant", "vide", "esprit"), "#4a3f6b", "#7a6aa8", "#a8f0ff"),
    (("sauroide", "drakan", "lezard", "ecailleux", "croco", "tyranno"), "#4f8a5b", "#86b87a", "#ffd23a"),
    (("vampire", "sang", "comtesse", "noblesse", "ebene", "carmilla"), "#6e1b2f", "#2a2230", "#ff3b5c"),
    (("ange", "archange", "cherubin", "ether", "solaire", "soleil", "celeste", "etoile", "astral", "paladin"), "#efe2a8", "#ffffff", "#ffd24a"),
    (("triton", "leviathan", "kraken", "abysse", "maree", "profondeur", "loutre"), "#2f7a8f", "#4fb0c4", "#9af7ff"),
    (("temps", "anomalie", "shifter", "breche", "omega", "gravit", "cosmi", "galax", "nebul", "trou"), "#4b3a8f", "#8a6cff", "#ff8ae0"),
]

def default_palette(P):
    for kws, m, s, a in KW_COLORS:
        if P.has(*kws):
            m, s, a = hex2rgb(m), hex2rgb(s), hex2rgb(a)
            return [m, s, mix(m, 0.6), a, mix(m, 0.3)]
    import colorsys
    h = P.rng.random(); m = colorsys.hsv_to_rgb(h, 0.45, 0.7); s = colorsys.hsv_to_rgb((h + .08) % 1, 0.35, 0.85)
    a = colorsys.hsv_to_rgb((h + .5) % 1, 0.8, 1.0)
    return [m, s, mix(m, .6), a, mix(m, .3)]

def palette_from_image(path):
    """Extrait 4 couleurs dominantes (principal, secondaire, tertiaire, accent saturé) d'une image."""
    img = bpy.data.images.load(path, check_existing=False)
    try:
        img.colorspace_settings.name = "Non-Color"   # valeurs brutes 0..1 (= sRGB de l'image)
        w, h = img.size
        px = np.empty(w * h * 4, dtype=np.float32); img.pixels.foreach_get(px)
    finally:
        bpy.data.images.remove(img)
    px = px.reshape(h, w, 4); step = max(1, min(w, h) // 128)
    a = px[::step, ::step].reshape(-1, 4)
    a = a[a[:, 3] > 0.5][:, :3]
    if len(a) == 0: return None
    corners = np.array([px[0, 0, :3], px[0, -1, :3], px[-1, 0, :3], px[-1, -1, :3]])
    bg = np.median(corners, axis=0)
    a = a[(np.abs(a - bg).max(axis=1) > 0.10) & (a.max(axis=1) > 0.14)]   # retire fond et contours noirs
    if len(a) < 20: return None
    q = np.round(a * 7).astype(int); key = q[:, 0] * 64 + q[:, 1] * 8 + q[:, 2]
    uk, inv, cnt = np.unique(key, return_inverse=True, return_counts=True)
    means = np.stack([np.bincount(inv, weights=a[:, c]) / cnt for c in range(3)], axis=1)
    order = np.argsort(-cnt); picked = []
    for i in order:
        c = means[i]
        if all(np.abs(c - means[j]).max() > 0.2 for j in picked): picked.append(i)
        if len(picked) == 3: break
    cols = [tuple(float(x) for x in means[i]) for i in picked]
    while len(cols) < 3: cols.append(mix(cols[0], 0.7 if len(cols) == 1 else 0.5))
    sat = (means.max(axis=1) - means.min(axis=1)) / (means.max(axis=1) + 1e-6)
    top = order[:16]; top = [i for i in top if cnt[i] >= 0.015 * cnt.sum()] or list(order[:1])
    acc = tuple(float(x) for x in means[max(top, key=lambda i: sat[i])])
    if sat[max(top, key=lambda i: sat[i])] < 0.35: acc = mix(cols[0], 1.5)
    return [cols[0], cols[1], cols[2], acc, mix(cols[0], 0.3)]


def index_images(folder):
    idx = {}
    if folder and os.path.isdir(folder):
        for root, _, files in os.walk(folder):
            for f in files:
                if f.lower().endswith((".png", ".jpg", ".jpeg", ".webp", ".bmp", ".tga")):
                    idx.setdefault(slug(os.path.splitext(f)[0]), os.path.join(root, f))
    return idx

def find_image(idx, row):
    cid, nm = row["id"], slug(re.sub(r"\(.*?\)", "", row["name"]))
    full = slug(row["name"])
    for k in (slug(cid), nm, full):
        if k in idx: return idx[k]
    for stem, p in idx.items():                      # contient le nom ou l'id
        if (nm and (nm in stem or stem in nm)) or slug(cid) in stem: return p
    toks = {t for t in nm.split("_") if len(t) > 2 and t not in ("le", "la", "les", "des", "du", "de", "the")}
    best, bs = None, 0.0
    for stem, p in idx.items():                      # recouvrement de mots
        st = set(stem.split("_")); sc = len(toks & st) / max(1, len(toks))
        if sc > bs: best, bs = p, sc
    return best if bs >= 0.6 else None


# ------------------------------ constructeur de formes ------------------------------
class B:
    """Petit outil pour assembler des formes simples dans un seul maillage (bmesh)."""
    def __init__(s): s.bm = bmesh.new()

    def _fin(s, verts, loc, rot, sc, mat):
        if isinstance(rot, Matrix): R = rot.to_4x4()
        else: R = Euler(rot, "XYZ").to_matrix().to_4x4()
        M = Matrix.Translation(loc) @ R @ Matrix.Diagonal((sc[0], sc[1], sc[2], 1))
        bmesh.ops.transform(s.bm, matrix=M, verts=verts)
        for f in {f for v in verts for f in v.link_faces}: f.material_index = mat

    def box(s, loc, size, mat, rot=(0, 0, 0)):
        v = bmesh.ops.create_cube(s.bm, size=1.0)["verts"]; s._fin(v, loc, rot, size, mat)

    def sph(s, loc, r, mat, sc=(1, 1, 1), seg=8, rings=6, rot=(0, 0, 0)):
        v = bmesh.ops.create_uvsphere(s.bm, u_segments=seg, v_segments=rings, radius=r)["verts"]; s._fin(v, loc, rot, sc, mat)

    def cone(s, loc, r1, r2, depth, mat, seg=6, rot=(0, 0, 0), sc=(1, 1, 1)):
        v = bmesh.ops.create_cone(s.bm, cap_ends=True, cap_tris=False, segments=seg, radius1=r1, radius2=r2, depth=depth)["verts"]
        s._fin(v, loc, rot, sc, mat)

    def limb(s, a, b, r1, r2, mat, seg=6):
        a, b = Vector(a), Vector(b); d = b - a; L = d.length
        if L < 1e-5: return
        R = Vector((0, 0, 1)).rotation_difference(d.normalized()).to_matrix()
        s.cone((a + b) / 2, r1, r2, L, mat, seg, R)

    def eyes(s, y, z, dx, size=0.04, mat=3):
        for sx in (-1, 1): s.box((sx * dx, y, z), (size, size * .6, size * .8), mat)


MAIN, SEC, TER, ACC, DARK = 0, 1, 2, 3, 4


class Params:
    def __init__(s, row):
        s.row = row; s.id = row["id"]; s.cat = row["category"]; s.tier = row["tier"]; s.rig = row["rig"]
        s.name = row["name"]; s.text = slug(re.sub(r"\(.*?\)", " ", row["name"]) + (" " + row["name"] if s.cat == "personnage" else ""))
        s.tokens = set(s.text.split("_")); s.rng = random.Random(s.id)
        s.chibi = 1.5 if s.cat == "familier" else 1.0
    def has(s, *w):  # mot court = mot entier, mot long = contenu dans le nom
        return any((x in s.tokens) if len(x) <= 3 else (x in s.text) for x in w)
    def tok(s, *w): return any(x in s.tokens for x in w)


# ------------------------------ éléments communs ------------------------------
def add_horns(b, P, y, z, r=0.2, size=0.22, mat=SEC, tilt=0.5):
    for sx in (-1, 1):
        b.limb((sx * r * .6, y, z), (sx * r * 1.3, y + 0.02, z + size), 0.04, 0.005, mat)

def add_wings(b, P, root_z=1.35, span=1.0, mat=SEC, y=0.1):
    for sx in (-1, 1):
        b.limb((sx * .14, y, root_z), (sx * (.14 + span * .5), y + .08, root_z + .25 * span), .04, .03, TER)
        b.box((sx * (.14 + span * .4), y + .1, root_z + .12 * span), (span * .8, .03, .42 * span), mat, (0, sx * .3, 0))
        b.box((sx * (.14 + span * .95), y + .14, root_z + .12 * span), (span * .5, .03, .3 * span), mat, (0, sx * .45, 0))

def add_tail(b, start, length=0.9, r=0.08, mat=TER, curve=0.25, n=4):
    p = Vector(start)
    for i in range(n):
        q = p + Vector((math.sin(i) * curve * .4, length / n, curve * .1 * (1 if i < 2 else -1)))
        b.limb(p, q, r * (1 - i / n), r * (1 - (i + 1) / n) + .01, mat); p = q


# ------------------------------ humanoïdes ------------------------------
def build_humanoid(b, P, wings=False, metal=False):
    w = 1.0; chibi = P.chibi
    if P.has("squelette", "os", "liche"): w = 0.6
    if P.has("orc", "brute", "geant", "gobelours", "troll", "golem", "titano", "behemoth", "vaisseau", "valkyrie", "vetera"): w = 1.3
    if P.tok("gobelin", "imp", "kamikaze"): w = 0.8; chibi = max(chibi, 1.4)
    if metal: w = max(w, 1.3)
    leg, torso = (DARK if not metal else SEC), MAIN
    hunch = 0.1 if P.has("zombie", "putride", "pestil", "banshee") else 0
    for sx in (-1, 1):                                   # jambes
        hip, knee, ank = (sx * .13 * w, 0, .92), (sx * .13 * w, .02, .48), (sx * .13 * w, 0, .08)
        b.limb(hip, knee, .09 * w, .07 * w, leg); b.limb(knee, ank, .07 * w, .055 * w, leg)
        b.box((sx * .13 * w, -.05, .04), (.14 * w, .28, .08), DARK)
    b.box((0, 0, .97), (.36 * w, .21 * w, .16), DARK)  # bassin
    b.box((0, 0, 1.2), (.42 * w, .25 * w, .44), torso)  # torse
    b.box((0, 0, 1.4), (.54 * w, .26 * w, .13), torso)  # épaules
    if metal: b.box((0, -.13 * w, 1.22), (.14, .03, .14), ACC)   # noyau lumineux
    b.limb((0, 0, 1.42), (0, -hunch / 2, 1.52), .055, .05, SEC)
    hs = .22 * chibi; hz = 1.52 + hs * .5 + .02 - hunch * .4
    b.box((0, -hunch, hz), (hs, hs * 1.05, hs * 1.1), SEC)                       # tête
    b.eyes(-hunch - hs * .55, hz + hs * .08, hs * .25, max(.03, hs * .2))
    for sx in (-1, 1):                                   # bras en T
        sh = (sx * .27 * w, 0, 1.38); el = (sx * (.27 * w + .3), 0, 1.38); wr = (sx * (.27 * w + .58), 0, 1.38)
        b.limb(sh, el, .065 * w, .055 * w, torso); b.limb(el, wr, .055 * w, .045 * w, SEC)
        b.box((wr[0] + sx * .05, 0, 1.38), (.1, .08, .1), SEC)
    R = (.27 * w + .63, 0, 1.38); L = (-(.27 * w + .63), 0, 1.38)
    # --- accessoires selon le nom ---
    if P.has("demon", "imp", "succube", "minotaure", "seigneur des flammes", "inquisiteur", "azazel", "lilith", "behemoth"):
        add_horns(b, P, -hunch, hz + hs * .5, hs * .6, .24)
    if P.has("demon", "imp", "succube", "drakan", "ecailleux", "sauroide", "lilith", "azazel"):
        add_tail(b, (0, .1, .95), .8, .06, TER, .3)
    if P.has("mage", "sorcier", "sorciere", "apprenti", "chamane", "necromancien", "archimage", "alchimiste", "pretre", "pretresse", "druide", "adorateur", "acolyte"):
        b.cone((0, -hunch, hz + hs * .5 + .14), hs * .75, 0.0, .32, TER, 6)       # chapeau pointu
        b.cone((0, -hunch, hz + hs * .5 - .01), hs * 1.1, hs * 1.1, .03, TER, 8)
        b.limb((R[0], 0, 0.0), (R[0], 0, 1.95), .035, .03, DARK); b.sph((R[0], 0, 2.0), .09, ACC, seg=6, rings=4)   # bâton
    elif P.has("squelette piquier", "piquier", "lance", "garde recrue", "milicien", "sergent"):
        b.limb((R[0], 0, .1), (R[0], 0, 2.1), .03, .03, DARK); b.cone((R[0], 0, 2.2), .06, 0, .22, SEC, 4)
    elif P.has("faux", "moissonneur", "faucheur", "faucheuse", "thanatos"):
        b.limb((R[0], 0, 0), (R[0], 0, 2.0), .035, .03, DARK); b.box((R[0] - .25, 0, 2.0), (.55, .03, .1), ACC, (0, .3, 0))
    elif P.has("archer", "archere", "arbaletrier", "chasseuse", "chasseur"):
        b.box((L[0], -.05, 1.38), (.04, .05, .8), DARK); b.box((L[0] - .02, -.05, 1.74), (.04, .05, .22), DARK, (0, .5, 0))
        b.box((L[0] - .02, -.05, 1.02), (.04, .05, .22), DARK, (0, -.5, 0))
    elif P.has("guerrier", "chevalier", "garde", "gardien", "orc", "gobelin", "gobelours", "mercenaire", "paladin", "valkyrie", "lames", "ronin", "escrimeur", "sergent", "brute", "joueur", "heros", "hero", "vagabond", "executeur", "assassin", "voleur", "inquisiteur", "dragonnier"):
        b.box((R[0], 0, 1.75), (.07, .02, .8), ACC if not P.has("orc", "gobelin") else SEC)   # lame
        b.box((R[0], 0, 1.38), (.22, .04, .04), DARK); b.box((R[0], 0, 1.3), (.05, .05, .14), DARK)
    if P.has("chevalier", "garde", "gardien", "sergent", "paladin", "milicien", "guerrier", "valkyrie", "joueur", "heros", "executeur", "inquisiteur"):
        b.box((L[0], -.06, 1.38), (.08, .5, .6), SEC)                                # bouclier
        b.box((0, -hunch, hz + hs * .55), (hs * 1.12, hs * 1.12, hs * .5), DARK)       # casque
    if P.has("vampire", "comtesse", "seigneur", "roi", "reine", "archimage", "empereur", "paladin", "maitre", "joueur", "heros", "ronin", "carmilla", "noblesse", "azazel", "lilith"):
        b.box((0, .16 * w, 1.0), (.5 * w, .04, .85), TER, (.08, 0, 0))               # cape
    if P.has("roi", "reine", "empereur", "comtesse", "lord"):
        b.cone((0, -hunch, hz + hs * .55 + .05), hs * .6, hs * .5, .1, ACC, 5)
    if P.has("ent", "treant", "bosquet"):
        for i in range(5): b.cone((math.cos(i * 1.25) * hs * .5, math.sin(i * 1.25) * hs * .5, hz + hs * .6), .06, 0, .22, ACC, 4)
    if P.has("faucheuse", "faucheur", "spectre", "banshee", "liche"):
        b.cone((0, .02, hz + .02), hs * .8, hs * .5, hs * 1.4, DARK, 6)                 # capuche
    if wings or P.has("archange", "valkyrie", "succube", "cherubin"): add_wings(b, P, 1.35, 1.0)


# ------------------------------ quadrupèdes ------------------------------
def build_quadruped(b, P):
    L = 1.0; legh = .55; low = P.has("croco", "lezard", "cameleon", "tortue", "salamandre", "blaireau", "loutre", "herisson", "serpent")
    if P.has("croco"): L = 1.7
    if low: legh = .26
    bz = legh + .1
    b.box((0, 0, bz + .12), (.5, L, .46 if not low else .36), MAIN)
    b.box((0, -L * .22, bz + .2), (.5, L * .3, .52 if not low else .4), MAIN)           # poitrail
    for sx in (-1, 1):
        for sy in (-1, 1):
            p = (sx * .2, sy * L * .33, bz); b.limb(p, (sx * .2, sy * L * .33, 0.02), .09, .06, DARK if not P.has("loup", "renard", "panthere") else MAIN)
            b.box((sx * .2, sy * L * .33 - .04, .025), (.13, .2, .05), DARK)
    hy = -L * .5 - .1; hz = bz + (.4 if not low else .15)
    b.limb((0, -L * .4, bz + .25), (0, hy, hz), .17, .14, MAIN)
    hl = .34 * P.chibi if P.chibi > 1 else (.55 if P.has("croco", "tyranno") else .34)
    b.box((0, hy - .08, hz + .02), (.3 * (P.chibi ** .5), hl, .28 * (P.chibi ** .5)), SEC)       # tête
    b.box((0, hy - hl * .55, hz - .04), (.18, .16, .15), SEC)                                   # museau
    b.eyes(hy - .1, hz + .1, .1, .045)
    if not P.has("croco", "lezard", "tortue", "serpent"):
        for sx in (-1, 1): b.cone((sx * .1, hy - .02, hz + .22), .06, 0, .16, SEC, 4)           # oreilles
    if P.has("cerf", "bison", "minotaure", "belier", "manticore", "chimere", "chimeau", "licorne", "kitsune"):
        add_horns(b, P, hy - .02, hz + .15, .2, .3 if not P.has("licorne") else .0, SEC)
        if P.has("licorne"): b.limb((0, hy - .1, hz + .15), (0, hy - .2, hz + .65), .04, .0, ACC)
    if P.has("sanglier"):
        for sx in (-1, 1): b.limb((sx * .07, hy - hl * .5, hz - .04), (sx * .1, hy - hl * .6, hz + .1), .025, .005, SEC)
    if P.has("herisson"):
        for i in range(10): b.cone((P.rng.uniform(-.2, .2), P.rng.uniform(-.3, .3), bz + .38), .05, 0, .22, ACC, 4, (P.rng.uniform(-.5, .5), P.rng.uniform(-.5, .5), 0))
    if P.has("tortue"): b.sph((0, 0, bz + .3), .42, TER, (1, 1.15, .7), 8, 5)
    if P.has("renard", "kitsune"): b.sph((0, L * .62, bz + .2), .22, SEC, (.8, 1.8, .8))
    elif not P.has("bison", "cerf", "tortue"): add_tail(b, (0, L * .5, bz + .15), L * .6 + (.4 if P.has("croco") else 0), .08 if low else .06, TER, .2)
    if P.has("pegase", "hippogriffe", "griffon", "chimeau"): add_wings(b, P, bz + .35, .8)


# ------------------------------ volants ------------------------------
def build_winged(b, P):
    if P.tok("cherubin", "archange", "ange"): return build_humanoid(b, P, wings=True)
    if P.has("banshee", "spectre", "fantome"): return build_floating(b, P)
    big = P.has("dragon", "wyvern", "manticore", "hippogriffe", "pegase", "griffon", "gargouille", "dragonnet")
    bodyr = .36 if big else .26
    b.sph((0, 0, .85), bodyr, MAIN, (.85, 1.4, 1.0))
    b.sph((0, -bodyr * 1.3, .85 + bodyr * .55), bodyr * .55, SEC)
    hy = -bodyr * 1.3
    b.limb((0, hy - bodyr * .4, .85 + bodyr * .5), (0, hy - bodyr * (1.1 if big else .8), .85 + bodyr * .45), bodyr * .22, .01 if not big else bodyr * .14, ACC if not big else SEC, 5)
    b.eyes(hy - bodyr * .35, .85 + bodyr * .75, bodyr * .22, .035)
    add_wings(b, P, .95 + (.1 if big else 0), 1.0 if big else .7, SEC if not P.has("chauve") else DARK, 0.05)
    for sx in (-1, 1): b.limb((sx * .12, .05, .62), (sx * .1, 0, .12), .045, .03, DARK); b.box((sx * .1, -.03, .06), (.1, .16, .04), DARK)
    if big or P.has("poussin"): add_tail(b, (0, bodyr * 1.3, .8), 1.0 if big else .35, .09 if big else .05, TER, .3, 5)
    else: b.box((0, bodyr * 1.7, .8), (.2, .35, .03), TER, (-.2, 0, 0))
    if P.has("dragon", "wyvern", "gargouille", "manticore", "dragonnet"): add_horns(b, P, hy, .85 + bodyr * .9, bodyr * .5, .2)
    if P.has("chouette", "faucon", "aigle", "corbeau"): pass


# ------------------------------ serpents ------------------------------
def tentacle(b, base, dirv, length, r, mat, n=5, curl=.5):
    p = Vector(base); d = Vector(dirv).normalized()
    for i in range(n):
        d = (d + Vector((0, 0, -curl / n))).normalized()
        q = p + d * (length / n); b.limb(p, q, r * (1 - i / n), r * (1 - (i + 1) / n) + .005, mat); p = q

def build_serpent(b, P):
    if P.has("kraken"):
        b.sph((0, 0, .8), .5, MAIN, (1, 1, 1.1)); b.sph((0, 0, 1.2), .3, SEC, (1.2, 1, .8))
        b.eyes(-.42, .9, .2, .08, 3)
        for i in range(8):
            a = i * math.tau / 8; tentacle(b, (math.cos(a) * .35, math.sin(a) * .35, .4), (math.cos(a), math.sin(a), -.2), 1.1, .1, TER, 5)
        return
    heads = 3 if P.has("hydre") else 1
    n = 14; big = P.has("leviathan", "nidhogg", "monde")
    for h in range(heads):
        off = (h - (heads - 1) / 2) * .6
        for i in range(n):
            t = i / (n - 1); r = (.1 + .07 * math.sin(t * math.pi)) * (1.3 if big else 1)
            p = (math.sin(i * .75 + h) * .35 + (off if i < 5 else off * .5), -.8 + i * .16, r + max(0, 4 - i) * .17 + (0 if heads == 1 else max(0, 6 - i) * .12))
            q = (math.sin((i + 1) * .75 + h) * .35 + (off if i + 1 < 5 else off * .5), -.8 + (i + 1) * .16, .1 + max(0, 3 - i) * .17 + (0 if heads == 1 else max(0, 5 - i) * .12))
            if i < n - 1: b.limb(p, q, r, r * .93, MAIN if i % 2 == 0 else SEC, 6)
        hp = (off, -.8 - .12, .1 + 4 * .17 + (0 if heads == 1 else 6 * .12) - .06)
        hr = .16 * (1.3 if big else 1)
        b.box((hp[0], hp[1] - .06, hp[2]), (hr * 1.6, hr * 2.0, hr * 1.3), SEC); b.eyes(hp[1] - .2, hp[2] + hr * .35, hr * .7, .04)
        if big or P.has("basilic", "nidhogg", "hydre"): add_horns(b, P, hp[1], hp[2] + hr * .5, hr * .8, .2)
    if big:
        for sx in (-1, 1): b.box((sx * .45, 0, .55), (.5, .35, .04), ACC, (0, 0, sx * .6))
        b.box((0, .2, .65), (.04, .9, .35), ACC, (.3, 0, 0))


# ------------------------------ insectes ------------------------------
def build_insect(b, P):
    if P.has("nuee"):
        for i in range(16): b.sph((P.rng.uniform(-.5, .5), P.rng.uniform(-.5, .5), .6 + P.rng.uniform(-.4, .5)), P.rng.uniform(.06, .13), MAIN if i % 2 else ACC, seg=5, rings=4)
        return
    if P.has("larvaire"):
        for i in range(4): b.sph((0, i * .26 - .4, .2), .22 - i * .02, MAIN if i % 2 == 0 else SEC, (1, 1.1, 1))
        b.eyes(-.58, .27, .1, .04); return
    crab = P.has("crabe", "crabroide")
    if crab:
        b.sph((0, 0, .45), .5, MAIN, (1.35, 1, .55)); b.sph((0, -.2, .75), .15, SEC, seg=6, rings=4)
        for sx in (-1, 1):
            b.limb((sx * .2, -.4, .65), (sx * .2, -.5, .85), .03, .03, DARK); b.sph((sx * .2, -.5, .9), .06, ACC, seg=5, rings=4)
            b.limb((sx * .5, -.2, .5), (sx * .85, -.55, .55), .09, .07, MAIN); b.box((sx * .95, -.7, .55), (.3, .35, .12), SEC, (0, 0, sx * .5))
            b.cone((sx * 1.05, -.88, .55), .1, 0, .22, ACC, 4, (math.pi / 2, 0, 0))
            for i in range(3): b.limb((sx * .5, .12 * i - .1, .4), (sx * .85, .12 * i - .05 + .2, .0), .04, .025, DARK)
        return
    mantis = P.has("mante"); legs = 8 if P.has("arachn", "araign", "tisseuse") else 6
    big_abd = 1.4 if P.has("reine", "arachn") else 1.0
    b.sph((0, 0, .5 if not mantis else .7), .22, MAIN, (1, 1.1, 1.3 if mantis else 1))
    b.sph((0, .4 * big_abd, .5), .28 * big_abd, SEC, (1, 1.3, 1))
    b.sph((0, -.3, .55 if not mantis else .95), .15, TER); b.eyes(-.42, .6 if not mantis else 1.0, .08, .05)
    for sx in (-1, 1):
        b.cone((sx * .06, -.43, .5 if not mantis else .9), .035, 0, .14, DARK, 4, (math.pi / 2, 0, 0))
        for i in range(legs // 2):
            y = -.15 + i * (.5 / max(1, legs // 2 - 1)); z0 = .5
            b.limb((sx * .15, y, z0), (sx * .55, y + .05, z0 + .18), .03, .025, DARK); b.limb((sx * .55, y + .05, z0 + .18), (sx * .75, y + .12, 0), .025, .015, DARK)
        if mantis: b.limb((sx * .1, -.2, .8), (sx * .15, -.55, 1.05), .04, .03, MAIN); b.limb((sx * .15, -.55, 1.05), (sx * .15, -.5, .6), .035, .01, ACC)
        if P.has("eclaireur", "mante", "scarabee"): b.box((sx * .3, .1, .78), (.45, .7, .02), SEC, (0, sx * .15, 0))
    if P.has("scarabee"): b.sph((0, .1, .62), .3, TER, (1.1, 1.5, .6), 8, 5)


# ------------------------------ flottants ------------------------------
def build_floating(b, P):
    z0 = 0.55
    if P.has("ent", "treant", "bosquet") and not P.has("entite", "gardien d'ether"): return build_humanoid(b, P)
    if P.has("dronien"):
        b.box((0, 0, z0 + .3), (.5, .5, .25), MAIN); b.sph((0, -.26, z0 + .3), .1, ACC, seg=6, rings=4)
        for sx in (-1, 1):
            for sy in (-1, 1): b.limb((sx * .2, sy * .2, z0 + .35), (sx * .5, sy * .5, z0 + .45), .03, .03, DARK); b.cone((sx * .5, sy * .5, z0 + .5), .22, .22, .02, SEC, 8)
        return
    if P.has("banshee", "spectre", "ombre", "esprit", "fantome", "revenant", "ame") or P.tok("ame"):
        b.cone((0, 0, z0 + .45), .06, .34, .95, MAIN, 7); b.sph((0, -.02, z0 + 1.05), .2, SEC, (1, 1, 1.1))
        b.box((-.07, -.17, z0 + 1.08), (.07, .03, .09), DARK); b.box((.07, -.17, z0 + 1.08), (.07, .03, .09), DARK)
        b.eyes(-.19, z0 + 1.08, .07, .035)
        for sx in (-1, 1): b.limb((sx * .3, 0, z0 + .85), (sx * .55, -.2, z0 + .45), .06, .02, MAIN); b.cone((sx * .57, -.22, z0 + .4), .05, 0, .12, ACC, 4)
        if P.has("banshee"): b.box((0, -.19, z0 + .98), (.1, .03, .12), DARK)
        if P.has("mage", "sorcier"): b.cone((0, 0, z0 + 1.35), .2, 0, .35, TER, 6)
        return
    if P.has("cristal", "meteor", "fragment", "etoile", "quasar"):
        for i in range(6):
            a = i * 1.05; h = P.rng.uniform(.5, 1.0)
            b.sph((math.cos(a) * .22 * (i > 0), math.sin(a) * .22 * (i > 0), z0 + h / 2), .17, MAIN if i % 2 else SEC, (1, 1, h * 3), 4, 2, (P.rng.uniform(-.25, .25), P.rng.uniform(-.25, .25), a))
        b.sph((0, 0, z0 + .4), .12, ACC, seg=5, rings=4); return
    if P.has("flamme", "feu", "follet", "lave"):
        b.cone((0, 0, z0 + .4), .3, 0, .85, MAIN, 7); b.cone((0, 0, z0 + .3), .2, 0, .55, SEC, 7); b.sph((0, 0, z0 + .15), .12, ACC, seg=6, rings=4)
        b.eyes(-.2, z0 + .3, .09, .05, DARK); return
    if P.has("nuage", "orage", "tornade", "foudre", "temps"):
        if P.has("tornade"):
            for i in range(4): b.cone((0, 0, z0 + i * .3), .12 + i * .1, .12 + (i - 1) * .1 if i else .02, .3, MAIN if i % 2 else SEC, 8)
        else:
            for i in range(4): b.sph((P.rng.uniform(-.3, .3), P.rng.uniform(-.2, .2), z0 + .5 + P.rng.uniform(-.1, .15)), .28, MAIN if i % 2 else SEC, (1.2, 1, .8))
            b.box((0, 0, z0 + .1), (.08, .05, .4), ACC, (0, .3, 0)); b.box((.05, 0, z0 - .05), (.06, .05, .3), ACC, (0, -.4, 0))
        b.eyes(-.28, z0 + .5, .12, .05, DARK); return
    if P.tok("main"):
        b.box((0, 0, z0 + .3), (.35, .12, .35), MAIN); b.limb((0, 0, z0 + .1), (0, 0, z0 - .2), .09, .07, DARK)
        for i in range(4): a = (i - 1.5) * .12; b.limb((a * 2, 0, z0 + .45), (a * 3, 0, z0 + .85), .04, .03, MAIN)
        b.limb((.12, -.02, z0 + .3), (.32, -.02, z0 + .5), .045, .03, MAIN); return
    if P.has("crane"):
        b.sph((0, 0, z0 + .5), .3, MAIN); b.box((0, -.05, z0 + .22), (.3, .24, .12), SEC); b.eyes(-.25, z0 + .55, .12, .09, 3)
        b.cone((0, 0, z0 + .95), .15, 0, .4, ACC, 6); return
    if P.has("oeil", "neant", "vide"):
        b.sph((0, 0, z0 + .55), .4, MAIN); b.sph((0, -.3, z0 + .55), .22, ACC, seg=8, rings=6); b.sph((0, -.45, z0 + .55), .1, DARK, seg=6, rings=4)
        for i in range(8): a = i * math.tau / 8; b.cone((math.cos(a) * .5, 0, z0 + .55 + math.sin(a) * .5), .06, 0, .22, SEC, 4, (0, -a + math.pi / 2, 0))
        return
    if P.tok("epee") or P.has("epee flottante"):
        b.box((0, 0, z0 + .7), (.12, .04, 1.1), ACC); b.box((0, 0, z0 + .12), (.4, .08, .07), DARK); b.box((0, 0, z0 - .12), (.07, .07, .3), DARK); return
    if P.has("citrouille"):
        b.sph((0, 0, z0 + .3), .35, MAIN, (1.2, 1.2, 1)); b.box((0, 0, z0 + .68), (.08, .08, .14), TER); b.eyes(-.4, z0 + .35, .13, .09, 3)
        b.box((0, -.42, z0 + .2), (.2, .03, .06), ACC); return
    if P.has("cactus"):
        b.cone((0, 0, z0 + .1), .2, .17, .8, MAIN, 7)
        for sx in (-1, 1): b.limb((sx * .15, 0, z0 + .1), (sx * .4, 0, z0 + .25), .06, .05, MAIN); b.limb((sx * .4, 0, z0 + .25), (sx * .4, 0, z0 + .5), .05, .04, MAIN)
        b.eyes(-.17, z0 + .3, .07, .04, DARK); return
    if P.has("fleur", "lotus", "liane", "graine", "bulbe", "spore"):
        if P.has("liane"):
            tentacle(b, (0, 0, z0 - .1), (0, 0, 1), 1.0, .07, MAIN, 6, -.2); tentacle(b, (.1, 0, z0 - .1), (1, 0, 1), .8, .05, SEC, 5, .5); return
        b.sph((0, 0, z0 + .2), .3, MAIN if not P.has("spore") else ACC, (1, 1, 1.1))
        for i in range(5): a = i * math.tau / 5; b.cone((math.cos(a) * .22, math.sin(a) * .22, z0 + .45), .08, 0, .32, SEC, 4, (math.sin(a) * .5, -math.cos(a) * .5, 0))
        b.eyes(-.27, z0 + .25, .1, .05, DARK); return
    # élémentaire par défaut : noyau + pointes + orbes
    b.sph((0, 0, z0 + .45), .4, MAIN, (1, 1, 1.1), 6, 5)
    for i in range(6): a = i * math.tau / 6; b.cone((math.cos(a) * .42, math.sin(a) * .42, z0 + .45), .09, 0, .3, SEC, 4, (math.sin(a) * 1.4, -math.cos(a) * 1.4, 0))
    b.sph((0, 0, z0 + .45), .2, ACC, seg=6, rings=4); b.eyes(-.38, z0 + .5, .13, .06, DARK)
    for i in range(2): a = i * math.pi; b.sph((math.cos(a) * .75, math.sin(a) * .75, z0 + .8 - i * .4), .1, ACC, seg=5, rings=4)


def build_construct(b, P):
    if P.has("dronien"): return build_floating(b, P)
    build_humanoid(b, P, metal=True)


BUILDERS = {"humanoid": build_humanoid, "quadruped": build_quadruped, "winged": build_winged, "serpent": build_serpent,
            "insect": build_insect, "floating": build_floating, "construct": build_construct}


# ------------------------------ génération et export ------------------------------
def make_mat(name, rgb, emissive=False, rough=0.85, metal=0.0):
    m = bpy.data.materials.new(name)
    try: m.use_nodes = True
    except Exception: pass
    c = tuple(lin(x) for x in rgb) + (1.0,)
    nt = m.node_tree                       # on crée les nœuds nous-mêmes (leurs noms sont traduits en français)
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial"); bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    nt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])
    bsdf.inputs["Base Color"].default_value = c; bsdf.inputs["Roughness"].default_value = rough; bsdf.inputs["Metallic"].default_value = metal
    if emissive:
        k = "Emission Color" if "Emission Color" in bsdf.inputs else "Emission"
        bsdf.inputs[k].default_value = c
        if "Emission Strength" in bsdf.inputs: bsdf.inputs["Emission Strength"].default_value = 2.0
    m.diffuse_color = c
    return m

def model_scale(P):
    s = {"normal": 1.0, "elite": 1.25, "boss": 2.0, "small": 0.45, "low": 1.0, "mid": 1.0, "high": 1.1}.get(P.tier, 1.0)
    if P.cat != "familier":
        if P.has("geant", "titano", "leviathan", "abomination", "colosse", "tyranno", "crocodil", "behemoth", "titan"): s *= 1.3
        if P.tok("gobelin", "imp", "kamikaze", "larvaire"): s *= 0.75
    return s

def build_object(row, palette):
    P = Params(row); b = B()
    BUILDERS.get(P.rig, build_humanoid)(b, P)
    bmesh.ops.transform(b.bm, matrix=Matrix.Scale(model_scale(P), 4), verts=b.bm.verts)
    bmesh.ops.recalc_face_normals(b.bm, faces=b.bm.faces)
    me = bpy.data.meshes.new(P.id); b.bm.to_mesh(me); b.bm.free()
    metal = P.rig == "construct" or P.has("golem", "automate", "mecan", "acier")
    names = ["main", "secondaire", "tertiaire", "accent", "sombre"]
    for i, (n, c) in enumerate(zip(names, palette)):
        me.materials.append(make_mat(f"{P.id}_{n}", c, emissive=(i == 3), rough=0.45 if metal and i < 3 else 0.85, metal=0.6 if metal and i < 3 else 0.0))
    obj = bpy.data.objects.new(P.id, me)
    for k in ("id", "category", "rig", "tier"): obj[k] = row[k]
    bpy.context.scene.collection.objects.link(obj)
    me.calc_loop_triangles()
    return obj, len(me.loop_triangles), P

def cleanup(obj):
    me = obj.data; mats = list(me.materials)
    bpy.data.objects.remove(obj); bpy.data.meshes.remove(me)
    for m in mats: bpy.data.materials.remove(m)

def export_glb(obj, path):
    vl = bpy.context.view_layer; vl.update()
    for o in list(vl.objects):                      # ignore les références périmées laissées par les suppressions
        if o is not None:
            try: o.select_set(False)
            except Exception: pass
    vl.objects.active = obj; obj.select_set(True)
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_extras=True)

def main():
    for p in (CSV_PATH,):
        if not os.path.isfile(p): raise SystemExit(f"CSV introuvable : {p}  (règle CSV_PATH)")
    os.makedirs(OUT_DIR, exist_ok=True)
    for coll in (bpy.data.meshes, bpy.data.materials):   # purge les restes d'anciens essais (évite les noms en .001)
        for it in list(coll):
            if it.users == 0: coll.remove(it)
    imgs = index_images(IMAGES_DIR)
    print(f"[mobs] {len(imgs)} image(s) trouvée(s) dans {IMAGES_DIR}")
    with open(CSV_PATH, encoding="utf-8-sig", newline="") as f: rows = list(csv.DictReader(f, delimiter=";"))
    if FILTER_CATEGORY: rows = [r for r in rows if r["category"] == FILTER_CATEGORY]
    if FILTER_ID: rows = [r for r in rows if FILTER_ID in r["id"]]
    if LIMIT: rows = rows[:LIMIT]
    report, done, skipped, failed = [], 0, 0, 0
    for row in rows:
        out = os.path.join(OUT_DIR, row["id"] + ".glb")
        if os.path.exists(out) and not OVERWRITE:
            skipped += 1; continue
        obj = None
        try:
            img = find_image(imgs, row); pal = None
            if img:
                try: pal = palette_from_image(img)
                except Exception as e: print(f"  (image illisible {img}: {e})")
            P0 = Params(row); source = "image" if pal else "défaut"
            pal = pal or default_palette(P0)
            obj, tris, _ = build_object(row, pal)
            export_glb(obj, out); done += 1
            report.append((row["id"], row["name"], row["rig"], tris, source, os.path.basename(img) if img else "", "ok"))
            print(f"[mobs] OK  {row['id']}  ({row['rig']}, {tris} tris, couleurs: {source})")
        except Exception as e:
            failed += 1; report.append((row["id"], row["name"], row["rig"], 0, "", "", f"ERREUR {e}")); print(f"[mobs] ERREUR {row['id']}: {e}")
        finally:
            if obj is not None:                     # nettoie toujours, même en cas d'erreur
                try: cleanup(obj)
                except Exception: pass
    rp = os.path.join(os.path.dirname(CSV_PATH), "rapport_generation.csv")
    with open(rp, "w", encoding="utf-8-sig", newline="") as f:
        w = csv.writer(f, delimiter=";"); w.writerow(["id", "nom", "rig", "triangles", "couleurs", "image", "statut"]); w.writerows(report)
    print(f"[mobs] Terminé : {done} créé(s), {skipped} ignoré(s) (déjà présents), {failed} erreur(s). Rapport : {rp}")

main()

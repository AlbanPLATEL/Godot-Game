# -*- coding: utf-8 -*-
"""
generate_mobs.py : génère en lot des modèles 3D high-poly (monstres, familiers, compagnons, joueur)
à partir de models_manifest.csv + d'un dossier d'images, puis les exporte en .glb.

UTILISATION (dans Blender) :
  1. Onglet "Scripting" > Open > ce fichier.
  2. Règle CSV_PATH et IMAGES_DIR ci-dessous (OUT_DIR est déjà réglé).
  3. Commence avec LIMIT = 5 pour tester, puis LIMIT = 0 pour tout générer. Clique sur "Run Script".
"""
import bpy, bmesh, csv, os, re, sys, math, random, unicodedata
import numpy as np
from mathutils import Matrix, Vector, Euler

# ============================ CONFIGURATION ============================
CSV_PATH   = r"C:\Users\alanp\Desktop\Autres\Développement\Antigravity RPG\Version 2\MyRPG\src\main\resources\models_manifest.csv"      # <- à régler
IMAGES_DIR = r"C:\Users\alanp\Desktop\Autres\Développement\Antigravity RPG\Version 2\MyRPG\src\main\resources\Mob\Creature"      # <- à régler (sous-dossiers acceptés)
OUT_DIR    = r"C:\Users\alanp\Desktop\Autres\Développement\Antigravity RPG\Version 2\MyRPG\src\main\resources\Mob\3D"
FILTER_CATEGORY = ""    # "monstre", "familier", "personnage", "joueur" ou "" pour tout
FILTER_ID       = ""    # ex. "mon_p01" pour ne faire que la planète 1
LIMIT           = 0     # 0 = pas de limite
OVERWRITE       = True # False = ne refait pas les .glb déjà présents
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
    """Extrait 4 couleurs dominantes d'une image."""
    img = bpy.data.images.load(path, check_existing=False)
    try:
        img.colorspace_settings.name = "Non-Color"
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
    a = a[(np.abs(a - bg).max(axis=1) > 0.10) & (a.max(axis=1) > 0.14)]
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
    for stem, p in idx.items():
        if (nm and (nm in stem or stem in nm)) or slug(cid) in stem: return p
    toks = {t for t in nm.split("_") if len(t) > 2 and t not in ("le", "la", "les", "des", "du", "de", "the")}
    best, bs = None, 0.0
    for stem, p in idx.items():
        st = set(stem.split("_")); sc = len(toks & st) / max(1, len(toks))
        if sc > bs: best, bs = p, sc
    return best if bs >= 0.6 else None


# ------------------------------ constructeur de formes (HIGH-POLY) ------------------------------
class B:
    """Outil d'assemblage bmesh haute résolution."""
    def __init__(s): s.bm = bmesh.new()

    def _fin(s, verts, loc, rot, sc, mat):
        if isinstance(rot, Matrix): R = rot.to_4x4()
        else: R = Euler(rot, "XYZ").to_matrix().to_4x4()
        M = Matrix.Translation(loc) @ R @ Matrix.Diagonal((sc[0], sc[1], sc[2], 1))
        bmesh.ops.transform(s.bm, matrix=M, verts=verts)
        for f in {f for v in verts for f in v.link_faces}: f.material_index = mat

    def box(s, loc, size, mat, rot=(0, 0, 0)):
        v = bmesh.ops.create_cube(s.bm, size=1.0)["verts"]; s._fin(v, loc, rot, size, mat)

    def sph(s, loc, r, mat, sc=(1, 1, 1), seg=32, rings=24, rot=(0, 0, 0)):
        v = bmesh.ops.create_uvsphere(s.bm, u_segments=seg, v_segments=rings, radius=r)["verts"]; s._fin(v, loc, rot, sc, mat)

    def cone(s, loc, r1, r2, depth, mat, seg=24, rot=(0, 0, 0), sc=(1, 1, 1)):
        v = bmesh.ops.create_cone(s.bm, cap_ends=True, cap_tris=False, segments=seg, radius1=r1, radius2=r2, depth=depth)["verts"]
        s._fin(v, loc, rot, sc, mat)

    def limb(s, a, b, r1, r2, mat, seg=16):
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
    def has(s, *w):
        return any((x in s.tokens) if len(x) <= 3 else (x in s.text) for x in w)
    def tok(s, *w): return any(x in s.tokens for x in w)


# ------------------------------ éléments communs ------------------------------
def add_horns(b, P, y, z, r=0.2, size=0.22, mat=SEC, tilt=0.5):
    for sx in (-1, 1):
        b.limb((sx * r * .6, y, z), (sx * r * 1.3, y + 0.02, z + size), 0.04, 0.005, mat, seg=12)

def add_wings(b, P, root_z=1.35, span=1.0, mat=SEC, y=0.1):
    for sx in (-1, 1):
        b.limb((sx * .14, y, root_z), (sx * (.14 + span * .5), y + .08, root_z + .25 * span), .04, .03, TER)
        b.box((sx * (.14 + span * .4), y + .1, root_z + .12 * span), (span * .8, .03, .42 * span), mat, (0, sx * .3, 0))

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
    for sx in (-1, 1):
        hip, knee, ank = (sx * .13 * w, 0, .92), (sx * .13 * w, .02, .48), (sx * .13 * w, 0, .08)
        b.limb(hip, knee, .09 * w, .07 * w, leg, seg=12); b.limb(knee, ank, .07 * w, .055 * w, leg, seg=12)
        b.box((sx * .13 * w, -.05, .04), (.14 * w, .28, .08), DARK)
    b.box((0, 0, .97), (.36 * w, .21 * w, .16), DARK)
    b.box((0, 0, 1.2), (.42 * w, .25 * w, .44), torso)
    b.box((0, 0, 1.4), (.54 * w, .26 * w, .13), torso)
    if metal: b.box((0, -.13 * w, 1.22), (.14, .03, .14), ACC)
    b.limb((0, 0, 1.42), (0, -hunch / 2, 1.52), .055, .05, SEC, seg=12)
    hs = .22 * chibi; hz = 1.52 + hs * .5 + .02 - hunch * .4
    b.sph((0, -hunch, hz), hs * 0.5, SEC, (1, 1.05, 1.1), seg=32, rings=24)
    b.eyes(-hunch - hs * .55, hz + hs * .08, hs * .25, max(.03, hs * .2))
    for sx in (-1, 1):
        sh = (sx * .27 * w, 0, 1.38); el = (sx * (.27 * w + .3), 0, 1.38); wr = (sx * (.27 * w + .58), 0, 1.38)
        b.limb(sh, el, .065 * w, .055 * w, torso, seg=12); b.limb(el, wr, .055 * w, .045 * w, SEC, seg=12)
        b.box((wr[0] + sx * .05, 0, 1.38), (.1, .08, .1), SEC)
    R = (.27 * w + .63, 0, 1.38); L = (-(.27 * w + .63), 0, 1.38)
    
    if P.has("demon", "imp", "succube", "minotaure", "seigneur des flammes", "inquisiteur", "azazel", "lilith", "behemoth"):
        add_horns(b, P, -hunch, hz + hs * .5, hs * .6, .24)
    if P.has("demon", "imp", "succube", "drakan", "ecailleux", "sauroide", "lilith", "azazel"):
        add_tail(b, (0, .1, .95), .8, .06, TER, .3)
    if P.has("mage", "sorcier", "sorciere", "apprenti", "chamane", "necromancien", "archimage", "alchimiste", "pretre", "pretresse", "druide", "adorateur", "acolyte"):
        b.cone((0, -hunch, hz + hs * .5 + .14), hs * .75, 0.0, .32, TER, seg=24)
        b.limb((R[0], 0, 0.0), (R[0], 0, 1.95), .035, .03, DARK, seg=12); b.sph((R[0], 0, 2.0), .09, ACC, seg=16, rings=12)
    elif P.has("faux", "moissonneur", "faucheur", "faucheuse", "thanatos"):
        b.limb((R[0], 0, 0), (R[0], 0, 2.0), .035, .03, DARK, seg=12); b.box((R[0] - .25, 0, 2.0), (.55, .03, .1), ACC, (0, .3, 0))
    elif P.has("guerrier", "chevalier", "garde", "gardien", "orc", "gobelin", "gobelours", "mercenaire", "paladin", "valkyrie", "lames", "ronin", "escrimeur", "sergent", "brute", "joueur", "heros", "hero", "vagabond", "executeur", "assassin", "voleur", "inquisiteur", "dragonnier"):
        b.box((R[0], 0, 1.75), (.07, .02, .8), ACC if not P.has("orc", "gobelin") else SEC)
    if wings or P.has("archange", "valkyrie", "succube", "cherubin"): add_wings(b, P, 1.35, 1.0)


# ------------------------------ quadrupèdes, volants, serpents, insectes, flottants ------------------------------
def build_quadruped(b, P):
    L = 1.0; legh = .55; low = P.has("croco", "lezard", "cameleon", "tortue", "salamandre", "blaireau", "loutre", "herisson", "serpent")
    if P.has("croco"): L = 1.7
    if low: legh = .26
    bz = legh + .1
    b.sph((0, 0, bz + .2), .35, MAIN, (1.2, 2.0, 1.2), 32, 24)
    hy = -L * .5 - .1; hz = bz + (.4 if not low else .15)
    b.sph((0, hy, hz), .25, SEC, (1, 1.2, 1), 32, 24)
    b.eyes(hy - .1, hz + .1, .1, .045)
    for sx in (-1, 1):
        for sy in (-1, 1):
            p = (sx * .2, sy * L * .33, bz); b.limb(p, (sx * .2, sy * L * .33, 0.02), .09, .06, DARK, seg=12)

def build_winged(b, P):
    if P.tok("cherubin", "archange", "ange"): return build_humanoid(b, P, wings=True)
    b.sph((0, 0, .85), .35, MAIN, (1, 1.5, 1), 32, 24)
    add_wings(b, P, .95, 1.0, SEC, 0.05)

def build_serpent(b, P):
    n = 16
    for i in range(n):
        t = i / (n - 1); r = .12 * (1 - t * 0.3)
        p = (math.sin(i * .75) * .3, -.8 + i * .16, .3 + math.sin(t * math.pi) * .5)
        b.sph(p, r, MAIN if i % 2 == 0 else SEC, seg=24, rings=16)

def build_insect(b, P):
    b.sph((0, 0, .5), .25, MAIN, (1, 1.2, 1), 32, 24)
    b.sph((0, .3, .5), .32, SEC, (1, 1.4, 1), 32, 24)

def build_floating(b, P):
    z0 = 0.55
    b.sph((0, 0, z0 + .45), .4, MAIN, (1, 1, 1.1), 32, 24)
    b.sph((0, 0, z0 + .45), .2, ACC, seg=24, rings=16)

def build_construct(b, P):
    build_humanoid(b, P, metal=True)

BUILDERS = {"humanoid": build_humanoid, "quadruped": build_quadruped, "winged": build_winged, "serpent": build_serpent,
            "insect": build_insect, "floating": build_floating, "construct": build_construct}


# ------------------------------ matériaux et export high-poly ------------------------------
def make_mat(name, rgb, emissive=False, rough=0.85, metal=0.0):
    m = bpy.data.materials.new(name)
    try: m.use_nodes = True
    except Exception: pass
    c = tuple(lin(x) for x in rgb) + (1.0,)
    nt = m.node_tree; nt.nodes.clear()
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
    
    # --- MODE HIGH-POLY : Lissage des normales et Subdivision Surface ---
    for f in me.polygons:
        f.use_smooth = True

    subsurf = obj.modifiers.new(name="HighPolySubsurf", type='SUBSURF')
    subsurf.levels = 1        # Niveau de subdivision en vue (passez à 2 si votre machine est puissante)
    subsurf.render_levels = 2 # Niveau de subdivision au rendu final
    # -------------------------------------------------------------------

    me.calc_loop_triangles()
    return obj, len(me.loop_triangles), P

def cleanup(obj):
    me = obj.data; mats = list(me.materials)
    bpy.data.objects.remove(obj); bpy.data.meshes.remove(me)
    for m in mats: bpy.data.materials.remove(m)

def export_glb(obj, path):
    vl = bpy.context.view_layer; vl.update()
    for o in list(vl.objects):
        if o is not None:
            try: o.select_set(False)
            except Exception: pass
    vl.objects.active = obj; obj.select_set(True)
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_extras=True)

def main():
    for p in (CSV_PATH,):
        if not os.path.isfile(p): raise SystemExit(f"CSV introuvable : {p}")
    os.makedirs(OUT_DIR, exist_ok=True)
    for coll in (bpy.data.meshes, bpy.data.materials):
        for it in list(coll):
            if it.users == 0: coll.remove(it)
    imgs = index_images(IMAGES_DIR)
    print(f"[mobs] {len(imgs)} image(s) trouvée(s)")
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
                except Exception: pass
            P0 = Params(row); source = "image" if pal else "défaut"
            pal = pal or default_palette(P0)
            obj, tris, _ = build_object(row, pal)
            export_glb(obj, out); done += 1
            report.append((row["id"], row["name"], row["rig"], tris, source, os.path.basename(img) if img else "", "ok"))
            print(f"[mobs] OK High-Poly {row['id']} ({tris} tris de base)")
        except Exception as e:
            failed += 1; report.append((row["id"], row["name"], row["rig"], 0, "", "", f"ERREUR {e}"))
            print(f"[mobs] ERREUR {row['id']}: {e}")
        finally:
            if obj is not None:
                try: cleanup(obj)
                except Exception: pass
    rp = os.path.join(os.path.dirname(CSV_PATH), "rapport_generation.csv")
    with open(rp, "w", encoding="utf-8-sig", newline="") as f:
        w = csv.writer(f, delimiter=";"); w.writerow(["id", "nom", "rig", "triangles", "couleurs", "image", "statut"]); w.writerows(report)
    print(f"[mobs] Terminé : {done} créé(s), {skipped} ignoré(s), {failed} erreur(s).")

main()
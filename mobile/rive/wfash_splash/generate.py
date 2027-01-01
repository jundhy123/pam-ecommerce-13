"""Generate the editable RML scene. Requires fonttools and Windows Georgia/Arial."""
import math
import os
from pathlib import Path
import xml.etree.ElementTree as ET

from fontTools.pens.basePen import BasePen
from fontTools.pens.transformPen import TransformPen
from fontTools.svgLib.path import parse_path
from fontTools.ttLib import TTFont

ROOT = Path(__file__).resolve().parent
BLACK, CHAR, GOLD, GRAY, WHITE = "000000", "1A1A1A", "D4AF37", "E0E0E0", "FFFFFF"
INK, MID, SKIN, LIGHT = "303030", "666666", "AAAAAA", "C8C8C8"
counter = 10
tracks = {}


def uid():
    global counter
    counter += 1
    return f"0:{counter}"


def fmt(n):
    return str(round(n, 5))


class Contours(BasePen):
    def __init__(self):
        super().__init__(None)
        self.paths = []
        self.current = None

    def _moveTo(self, p):
        self.current = {"v": [{"p": p}], "closed": False}
        self.paths.append(self.current)

    def _lineTo(self, p):
        self.current["v"].append({"p": p})

    def _curveToOne(self, a, b, p):
        self.current["v"][-1]["out"] = a
        self.current["v"].append({"p": p, "in": b})

    def _qCurveToOne(self, a, p):
        old = self.current["v"][-1]["p"]
        self._curveToOne(tuple(old[i] + (a[i]-old[i])*2/3 for i in range(2)),
                         tuple(p[i] + (a[i]-p[i])*2/3 for i in range(2)), p)

    def _closePath(self):
        self.current["closed"] = True
        v = self.current["v"]
        if len(v) > 1 and v[-1]["p"] == v[0]["p"]:
            if "in" in v[-1]:
                v[0]["in"] = v[-1]["in"]
            v.pop()

    def _endPath(self):
        pass


def path_element(parent, contour, origin):
    vertices = contour["v"]
    area = sum(a["p"][0]*b["p"][1]-b["p"][0]*a["p"][1]
               for a, b in zip(vertices, vertices[1:]+vertices[:1]))
    e = ET.SubElement(parent, "PointsPath", {
        "isClosed": str(contour["closed"]).lower(),
        "isClockwise": str(area >= 0).lower(), "name": "Path"})
    for v in vertices:
        x, y = v["p"]
        attrs = {"x": fmt(x-origin[0]), "y": fmt(y-origin[1])}
        if "in" not in v and "out" not in v:
            ET.SubElement(e, "StraightVertex", attrs)
        else:
            for key in ("in", "out"):
                dx, dy = (v.get(key, v["p"])[0]-x, v.get(key, v["p"])[1]-y)
                attrs[key+"Rotation"] = fmt(math.atan2(dy, dx))
                attrs[key+"Distance"] = fmt(math.hypot(dx, dy))
            ET.SubElement(e, "CubicDetachedVertex", attrs)


class Group:
    def __init__(self, name, pivot=(0, 0), parent=None):
        self.pivot = pivot
        self.id = uid()
        self.children = []
        self.element = ET.Element("Node", {
            "name": name, "id": self.id,
            "x": fmt(pivot[0] - (parent.pivot[0] if parent else 0)),
            "y": fmt(pivot[1] - (parent.pivot[1] if parent else 0))})
        if parent:
            parent.children.append(self.element)

    def group(self, name, pivot):
        return Group(name, pivot, self)

    def paint(self, pen, fill=None, stroke=None, width=1, name="Detail"):
        e = ET.Element("Shape", {"name": name, "id": uid()})
        for contour in pen.paths:
            path_element(e, contour, self.pivot)
        if fill:
            f = ET.SubElement(e, "Fill", {"fillRule": "nonZero"})
            ET.SubElement(f, "SolidColor", {"colorValue": "FF"+fill})
        if stroke:
            s = ET.SubElement(e, "Stroke", {"thickness": fmt(width), "cap": "round", "join": "round"})
            ET.SubElement(s, "SolidColor", {"colorValue": "FF"+stroke})
        self.children.append(e)

    def path(self, d, fill=None, stroke=None, width=1, name="Detail"):
        pen = Contours()
        parse_path(d, pen)
        self.paint(pen, fill, stroke, width, name)

    def ellipse(self, x, y, rx, ry, fill, name="Ellipse"):
        k = .55228475
        self.path(f"M{x+rx} {y} C{x+rx} {y+k*ry} {x+k*rx} {y+ry} {x} {y+ry} "
                  f"C{x-k*rx} {y+ry} {x-rx} {y+k*ry} {x-rx} {y} "
                  f"C{x-rx} {y-k*ry} {x-k*rx} {y-ry} {x} {y-ry} "
                  f"C{x+k*rx} {y-ry} {x+rx} {y-k*ry} {x+rx} {y} Z", fill, name=name)

    def key(self, prop, values):
        tracks.setdefault(self.id, {})[prop] = values

def lettering(group, text, font_file, size, center, baseline, color, spacing=0):
    font = TTFont(font_file)
    glyphs = font.getGlyphSet()
    cmap = font.getBestCmap()
    scale = size / font["head"].unitsPerEm
    names = [cmap[ord(c)] for c in text]
    widths = [glyphs[n].width*scale for n in names]
    x = center - (sum(widths) + spacing*(len(names)-1))/2
    pen = Contours()
    for name, advance in zip(names, widths):
        glyphs[name].draw(TransformPen(pen, (scale, 0, 0, -scale, x, baseline)))
        x += advance + spacing
    group.paint(pen, color, name=text)
    font.close()


def garment(parent, x, y, jacket):
    g = parent.group("Jacket" if jacket else "Outer", (x, y))
    g.path(f"M{x-4} {y+4} C{x-9} {y-4} {x+7} {y-7} {x+7} {y} "
           f"Q{x+7} {y+5} {x} {y+8} L{x} {y+16} L{x-29} {y+29} "
           f"L{x+29} {y+29} L{x} {y+16}", stroke=GOLD, width=1.4, name="Hanger")
    # Transform pairs explicitly so command letters do not affect coordinates.
    def local(d, **kw):
        pen = Contours()
        parse_path(d, pen)
        for contour in pen.paths:
            for v in contour["v"]:
                for k in ("p", "in", "out"):
                    if k in v:
                        v[k] = (v[k][0]+x, v[k][1]+y)
        g.paint(pen, **kw)
    hem = 116 if jacket else 153
    local(f"M-15 25 L-34 34 Q-38 37 -40 46 L-49 91 L-34 96 L-24 59 "
          f"L-26 {hem} Q0 {hem+9} 26 {hem} L24 59 L34 96 L49 91 L40 46 "
          "Q38 37 34 34 L15 25 Q0 35 -15 25 Z",
          fill=INK if jacket else CHAR, stroke=MID, width=1, name="Fabric")
    if jacket:
        local("M-15 25 L-20 38 L-7 57 L0 42 L7 57 L20 38 L15 25 "
              "Q0 35 -15 25 Z", fill=MID, name="Collar")
    else:
        local("M-15 25 L-21 39 L-8 70 L0 46 L8 70 L21 39 L15 25 "
              "Q0 35 -15 25 Z", fill=INK, name="Long lapels")
        local("M-24 98 Q0 104 24 98 L24 105 Q0 111 -24 105 Z",
              fill=MID, name="Outer belt")
        local("M-4 101 L4 101 L4 108 L-4 108 Z", stroke=GOLD, width=1.2, name="Buckle")
    local(f"M-15 27 L-7 54 L0 42 L7 54 L15 27 M0 43 L0 {hem+3} "
          f"M-23 84 L-9 88 M9 88 L23 84 M-46 85 L-34 89 "
          f"M34 89 L46 85 M-23 {hem-5} Q0 {hem+2} 23 {hem-5}",
          stroke=GOLD, width=1, name="Stitching")
    for yy in (62, 75, 88, 101):
        g.ellipse(x+3, y+yy, 1.2, 1.2, GOLD, "Button")
    g.key("rotation", [(0, 0), (1.7, .015 if jacket else -.015),
          (2.45, -.045 if jacket else .02), (2.8, .028 if jacket else -.012),
          (3.2, 0)])
    return g


def main():
    rive = ET.Element("Rive", {"version": "1", "kind": "fragment"})
    art = ET.SubElement(rive, "Artboard", {"id": "0:2", "name": "WFASH Splash",
        "width": "390", "height": "844"})
    root = Group("Composition")
    root.path("M0 0 L390 0 L390 844 L0 844 Z", fill=BLACK, name="Black background")
    scene = root.group("Fitting room", (0, 0))
    scene.key("y", [(0, 200)])
    scene.key("opacity", [(0, 1), (3.05, 1), (3.55, 0)])
    scene.path("M14 407 L376 407", stroke=MID, width=1, name="Floor")
    scene.ellipse(195, 405, 70, 6, CHAR, "Shadow")
    scene.path("M87 376 L87 113 C87 42 135 8 195 8 C255 8 303 42 303 113 "
               "L303 376", stroke=INK, width=2, name="Arch")
    scene.path("M95 368 L95 115 C95 50 139 19 195 19 C251 19 295 50 295 115 "
               "L295 368", stroke=CHAR, width=5, name="Arch inset")
    scene.path("M26 112 L364 112", stroke=MID, width=2, name="Clothing rail")
    garment(scene, 65, 112, False)
    garment(scene, 325, 112, True)
    person = scene.group("Character entrance", (195, 0))
    person.key("x", [(0, 285), (.75, 190), (1, 195)])
    person.key("opacity", [(0, 0), (.28, 1)])
    person.path("M163 270 Q195 277 224 270 L229 329 L218 388 L199 388 "
                "L195 332 L184 389 L164 389 L159 330 Z", fill=INK, name="Trousers")
    person.path("M195 282 L195 332 M166 299 L179 306 M218 298 L207 306",
                stroke=MID, width=1.3, name="Trouser seams")
    person.path("M164 383 L184 383 L184 397 L151 398 Q149 393 164 383 Z "
                "M199 383 L218 383 L233 394 Q235 398 227 398 L198 398 Z",
                fill=CHAR, stroke=MID, width=1, name="Shoes")
    person.path("M151 398 L184 398 M199 398 L231 398 M162 390 L171 390 "
                "M211 390 L220 391", stroke=GOLD, width=.9, name="Shoe details")
    body = person.group("Shoulders and torso", (195, 210))
    body.key("rotation", [(0, 0), (1.15, -.035), (1.65, .025), (2.3, .055), (3, 0)])
    body.path("M181 167 L181 191 Q195 201 209 190 L208 165 Z", fill=SKIN, name="Neck")
    body.path("M174 185 Q195 180 215 185 L231 198 L227 237 L226 274 "
              "Q195 284 162 274 L166 233 L160 199 Z", fill=GRAY, name="Shirt")
    body.path("M181 186 Q195 198 209 186 M169 268 Q195 276 219 268",
              stroke=SKIN, width=1.4, name="Shirt seams")
    left = body.group("Left arm", (164, 198))
    left.path("M165 192 Q154 191 149 204 L139 233 L152 239 L169 214 Z",
              fill=GRAY, name="Left sleeve")
    left.path("M140 232 L152 237 L148 252 Q145 258 141 252 L134 244 "
              "Q132 240 136 239 L141 242 Z", fill=SKIN, name="Left hand")
    left.key("rotation", [(0, -.06), (.8, 0), (1.5, -.05), (2.5, -.12), (3, 0)])
    arm = body.group("Right upper arm", (225, 198))
    arm.path("M216 186 Q230 189 236 203 L244 223 L230 230 L217 211 Z",
             fill=GRAY, name="Right sleeve")
    fore = arm.group("Right forearm and hand", (237, 224))
    fore.path("M230 225 L242 219 L252 230 L266 213 Q269 209 272 211 "
              "L273 215 Q278 212 278 216 L274 224 L255 246 "
              "Q249 251 243 246 Z", fill=SKIN, name="Forearm")
    fore.path("M266 219 L271 216 M265 224 L273 219", stroke=MID, width=1, name="Fingers")
    arm.key("rotation", [(0, .5), (.8, .5), (1.4, .38), (1.9, .65), (2.55, -.65), (2.85, -.57), (3.15, -.6)])
    fore.key("rotation", [(0, .65), (1.5, .55), (1.95, .85), (2.55, -.3), (3.1, -.25)])
    head = body.group("Hair and face", (195, 177))
    head.path("M169 150 Q164 128 179 119 Q189 110 207 116 Q226 120 223 147 "
              "L217 165 L174 170 Z", fill=INK, stroke=MID, width=1, name="Hair")
    head.path("M172 143 Q194 145 208 129 Q220 137 217 154 "
              "Q214 172 201 178 Q187 181 178 166 Z", fill=LIGHT, name="Face")
    head.ellipse(173, 153, 4.5, 7, SKIN, "Ear")
    head.path("M171 141 Q180 137 188 130 M180 128 Q193 119 206 122 "
              "M211 124 Q219 128 220 139", stroke=MID, width=1.3, name="Hair highlights")
    head.path("M182 146 Q187 142 192 145 M202 144 Q208 141 212 145",
              stroke=INK, width=1.8, name="Brows")
    eyes = head.group("Gaze", (197, 151))
    eyes.path("M184 151 Q188 147 193 151 Q188 154 184 151 Z "
              "M202 150 Q207 146 212 150 Q207 153 202 150 Z", fill=WHITE, name="Eye whites")
    eyes.ellipse(188, 151, 1.7, 2, CHAR, "Left eye")
    eyes.ellipse(207, 150, 1.7, 2, CHAR, "Right eye")
    eyes.key("x", [(0, 197), (1.1, 195), (1.5, 194), (1.9, 199), (2.6, 199)])
    head.path("M198 151 L196 160 L200 160 M192 168 Q198 165 204 168",
              stroke=MID, width=1.2, name="Nose and mouth")
    head.key("rotation", [(0, 0), (.9, 0), (1.3, -.22), (1.6, -.2), (2.05, .19), (2.6, .14), (3.1, .1)])
    q = scene.group("Question mark", (239, 110))
    q.path("M232 105 Q233 97 240 97 Q249 97 249 104 Q249 108 244 111 "
           "Q239 114 239 119", stroke=GOLD, width=2, name="Question")
    q.ellipse(239, 124, 1.6, 1.6, GOLD)
    q.key("opacity", [(0, 0), (1.05, 0), (1.3, 1), (1.9, 1), (2.15, 0)])
    transition = root.group("Gold strokes", (195, 422))
    transition.path("M-35 468 C85 370 213 496 423 377 M-35 483 C85 385 213 511 423 392",
                    stroke=GOLD, width=1.8, name="Gold trails")
    transition.key("x", [(0, -300), (3.15, -300), (3.85, 525)])
    transition.key("opacity", [(0, 0), (3.1, 0), (3.3, 1), (3.75, 1), (3.95, 0)])
    brand = root.group("Brand reveal", (195, 422))
    fonts = Path(os.environ.get("WINDIR", "C:/Windows")) / "Fonts"
    lettering(brand, "WFASH", fonts/"georgia.ttf", 64, 195, 410, GOLD, 2)
    lettering(brand, "FASHION • STYLE • LIFESTYLE", fonts/"arial.ttf", 11, 195, 444, WHITE, 1.1)
    lettering(brand, "Elevate Your Style.", fonts/"georgia.ttf", 22, 195, 486, WHITE, .3)
    lettering(brand, "YOUR FASHION DESTINATION", fonts/"arial.ttf", 9, 195, 525, GRAY, 1.5)
    brand.key("opacity", [(0, 0), (3.65, 0), (4.12, 1), (4.85, 1), (5.15, 0)])
    brand.key("scaleX", [(0, .94), (3.65, .94), (4.25, 1)])
    brand.key("scaleY", [(0, .94), (3.65, .94), (4.25, 1)])

    def flush(group):
        for child in group.children:
            if child.tag == "Node":
                # Children are already populated by their owning groups below.
                pass
        group.element.extend(reversed(group.children))

    # Attach node contents recursively in front-to-back Rive draw order.
    # Nodes are registered when created, so fill them through a registry.
    for group in groups:
        flush(group)
    art.append(root.element)
    anim = ET.SubElement(art, "LinearAnimation", {"id": "0:4", "name": "WFASH Intro",
        "fps": "60", "duration": "309", "loopValue": "oneShot"})
    for obj, props in tracks.items():
        keyed = ET.SubElement(anim, "KeyedObject", {"objectId": obj})
        for prop, values in props.items():
            kp = ET.SubElement(keyed, "KeyedProperty", {"property": prop})
            for t, val in values:
                key = ET.SubElement(kp, "KeyFrameDouble", {"frame": str(round(t*60)),
                    "value": fmt(val), "interpolationType": "cubic"})
                ET.SubElement(key, "CubicEaseInterpolator", {"x1": "0.42", "y1": "0", "x2": "0.58", "y2": "1"})
    ET.indent(rive, space="  ")
    ET.ElementTree(rive).write(ROOT/"scene.rml", encoding="utf-8", xml_declaration=True)


groups = []
original_init = Group.__init__
def register(self, *args, **kwargs):
    original_init(self, *args, **kwargs)
    groups.append(self)
Group.__init__ = register

if __name__ == "__main__":
    main()

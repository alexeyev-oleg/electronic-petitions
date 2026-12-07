"""GESHER demo covers: flat illustrations in the brand palette, no text. 1200x675."""
import math, os, sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

sys.dont_write_bytecode = True  # keep scripts/ free of __pycache__

# Usage: python3 scripts/generate-demo-covers.py [output folder]
# Default: shared/mock/media. After a change run scripts/sync-mobile-seed.sh and copy
# the PNG files to apps/public_web/media and apps/admin_web/media.
OUT = sys.argv[1] if len(sys.argv) > 1 else str(Path(__file__).resolve().parents[1] / 'shared/mock/media')
os.makedirs(OUT, exist_ok=True)
K = 2  # supersampling
W, H = 1200 * K, 675 * K

# palette
GRAPHITE = (43, 43, 43)
GRAPHITE2 = (94, 89, 84)
TERRA = (198, 100, 60)
TERRA_D = (174, 88, 52)
TINT = (248, 230, 220)
SAND = (238, 226, 208)
CREAM = (251, 249, 246)
STONE = (214, 206, 196)
SKY = (214, 230, 236)
SKY2 = (238, 242, 240)
SEA = (126, 165, 180)
SEA_D = (98, 140, 158)
SAGE = (143, 165, 138)
SAGE_D = (104, 128, 100)
NIGHT = (44, 52, 72)
NIGHT2 = (78, 84, 104)
WARM = (255, 214, 150)


def s(v):
    return int(round(v * K))


def canvas():
    return Image.new('RGB', (W, H), CREAM)


def vgrad(im, top, bottom, y0=0, y1=None):
    y1 = H if y1 is None else s(y1)
    y0 = s(y0)
    d = ImageDraw.Draw(im)
    for y in range(y0, y1):
        t = (y - y0) / max(1, y1 - y0 - 1)
        c = tuple(round(top[i] + (bottom[i] - top[i]) * t) for i in range(3))
        d.line([(0, y), (W, y)], fill=c)


def poly(d, pts, fill):
    d.polygon([(s(x), s(y)) for x, y in pts], fill=fill)


def rect(d, x0, y0, x1, y1, fill, r=0):
    if r:
        d.rounded_rectangle([s(x0), s(y0), s(x1), s(y1)], radius=s(r), fill=fill)
    else:
        d.rectangle([s(x0), s(y0), s(x1), s(y1)], fill=fill)


def circ(d, cx, cy, r, fill):
    d.ellipse([s(cx - r), s(cy - r), s(cx + r), s(cy + r)], fill=fill)


def line(d, pts, fill, w):
    d.line([(s(x), s(y)) for x, y in pts], fill=fill, width=s(w), joint='curve')


def hills(d, base, color, amp, phase, freq=1.0):
    pts = [(0, 675)]
    for x in range(0, 1201, 20):
        y = base - amp * (0.6 * math.sin((x / 1200) * math.pi * 2 * freq + phase) + 0.4 * math.sin((x / 1200) * math.pi * 5 * freq + phase * 1.7))
        pts.append((x, y))
    pts.append((1200, 675))
    poly(d, pts, color)


def carmel(d, base=330, color=None):
    """Carmel ridge with small houses (Haifa slope)."""
    hills(d, base, color or (226, 214, 200), 40, 0.6, 0.7)


def houses(d, y, n, seed, colors):
    import random
    rnd = random.Random(seed)
    x = rnd.randint(-20, 10)
    while x < 1200:
        w = rnd.randint(34, 70)
        h = rnd.randint(28, 70)
        c = rnd.choice(colors)
        rect(d, x, y - h, x + w, y + 4, c)
        for wx in range(x + 8, x + w - 8, 14):
            for wy in range(int(y - h + 8), int(y - 6), 14):
                if rnd.random() < 0.55:
                    rect(d, wx, wy, wx + 6, wy + 7, (255, 255, 255))
        x += w + rnd.randint(2, 10)
        n -= 1


def tree(d, x, y, r, c=SAGE, trunk=GRAPHITE2):
    rect(d, x - 4, y - r * 0.6, x + 4, y + r * 1.4, trunk)
    circ(d, x, y - r * 0.8, r, c)
    circ(d, x - r * 0.55, y - r * 0.35, r * 0.7, c)
    circ(d, x + r * 0.6, y - r * 0.4, r * 0.75, c)


def palm(d, x, y, h):
    line(d, [(x, y), (x + 8, y - h * 0.5), (x + 4, y - h)], GRAPHITE2, 10)
    top = (x + 4, y - h)
    for a in (-160, -125, -90, -55, -20, 20):
        r = math.radians(a)
        ex, ey = top[0] + math.cos(r) * 70, top[1] + math.sin(r) * 40 + 18
        mx, my = top[0] + math.cos(r) * 38, top[1] + math.sin(r) * 40 - 6
        line(d, [top, (mx, my), (ex, ey)], SAGE_D, 12)


def car(d, x, y, w, color, facing=1):
    h = w * 0.32
    rect(d, x, y - h, x + w, y - h * 0.25, color, r=12)
    poly(d, [(x + w * 0.2, y - h), (x + w * 0.32, y - h * 1.7), (x + w * 0.72, y - h * 1.7), (x + w * 0.85, y - h)], color)
    poly(d, [(x + w * 0.27, y - h * 1.02), (x + w * 0.36, y - h * 1.55), (x + w * 0.5, y - h * 1.55), (x + w * 0.5, y - h * 1.02)], SKY)
    poly(d, [(x + w * 0.54, y - h * 1.02), (x + w * 0.54, y - h * 1.55), (x + w * 0.69, y - h * 1.55), (x + w * 0.79, y - h * 1.02)], SKY)
    for wx in (x + w * 0.22, x + w * 0.78):
        circ(d, wx, y - h * 0.22, h * 0.36, GRAPHITE)
        circ(d, wx, y - h * 0.22, h * 0.15, STONE)


def person(d, x, y, h, color=GRAPHITE, coat=TERRA):
    circ(d, x, y - h * 0.9, h * 0.1, color)
    rect(d, x - h * 0.12, y - h * 0.78, x + h * 0.12, y - h * 0.38, coat, r=h * 0.06)
    rect(d, x - h * 0.1, y - h * 0.4, x - h * 0.02, y, color)
    rect(d, x + h * 0.02, y - h * 0.4, x + h * 0.1, y, color)


def child(d, x, y, h, coat):
    person(d, x, y, h, GRAPHITE, coat)


def sun(d, x, y, r):
    circ(d, x, y, r * 1.5, (250, 232, 200))
    circ(d, x, y, r, (244, 190, 120))


def finish(im, name):
    im = im.resize((1200, 675), Image.LANCZOS)
    im.save(f'{OUT}/{name}.png', optimize=True)


# p1 — evening park, lamps along the path
def p1():
    im = canvas(); vgrad(im, NIGHT, NIGHT2, 0, 420)
    d = ImageDraw.Draw(im)
    circ(d, 1010, 110, 46, (240, 226, 190)); circ(d, 1028, 98, 40, NIGHT)  # moon
    for sx, sy in [(160, 80), (300, 140), (520, 70), (700, 120), (860, 60), (420, 190)]:
        circ(d, sx, sy, 3, (230, 230, 240))
    hills(d, 400, (58, 70, 80), 30, 1.0, 0.6)
    hills(d, 440, (66, 92, 76), 24, 2.0, 0.8)
    rect(d, 0, 470, 1200, 675, (74, 104, 82))
    poly(d, [(520, 675), (700, 675), (640, 470), (590, 470)], (196, 182, 160))
    for tx, ty, r in [(120, 470, 70), (300, 455, 55), (900, 465, 66), (1090, 480, 80), (420, 440, 40), (780, 445, 44)]:
        tree(d, tx, ty, r, (58, 84, 66), (40, 46, 50))
    for lx, ly, hh in [(470, 600, 230), (760, 600, 230), (548, 500, 120), (690, 500, 120)]:
        glow = Image.new('L', (W, H), 0); gd = ImageDraw.Draw(glow)
        gd.ellipse([s(lx - hh * 0.55), s(ly - hh - hh * 0.5), s(lx + hh * 0.55), s(ly - hh + hh * 0.5)], fill=150)
        glow = glow.filter(ImageFilter.GaussianBlur(s(hh * 0.18)))
        im.paste(Image.new('RGB', (W, H), WARM), (0, 0), glow); d = ImageDraw.Draw(im)
        rect(d, lx - 4, ly - hh, lx + 4, ly, GRAPHITE)
        circ(d, lx, ly - hh, hh * 0.07, (255, 236, 190))
    for bx in (300, 860):
        rect(d, bx, 560, bx + 90, 572, TERRA_D, r=4); rect(d, bx + 8, 572, bx + 14, 592, GRAPHITE); rect(d, bx + 76, 572, bx + 82, 592, GRAPHITE)
    finish(im, 'p1-park-lighting')


# p2 — bus stop with a shade canopy in the sun
def p2():
    im = canvas(); vgrad(im, (246, 222, 196), SKY2, 0, 420)
    d = ImageDraw.Draw(im)
    sun(d, 980, 120, 60)
    carmel(d, 360); houses(d, 380, 30, 2, [(222, 206, 190), (232, 220, 206), (210, 196, 182)])
    rect(d, 0, 470, 1200, 675, (200, 194, 186)); rect(d, 0, 470, 1200, 486, STONE)
    rect(d, 0, 560, 1200, 675, (168, 162, 156))
    for x in range(20, 1200, 120):
        rect(d, x, 612, x + 60, 620, CREAM)
    # canopy
    poly(d, [(330, 250), (870, 250), (900, 290), (300, 290)], TERRA)
    rect(d, 300, 290, 900, 300, TERRA_D)
    for px in (340, 860):
        rect(d, px - 7, 300, px + 7, 486, GRAPHITE)
    rect(d, 420, 420, 780, 436, GRAPHITE2, r=6); rect(d, 440, 436, 450, 486, GRAPHITE); rect(d, 750, 436, 760, 486, GRAPHITE)
    poly(d, [(300, 300), (900, 300), (980, 486), (220, 486)], (0, 0, 0))  # placeholder for shadow (overwritten below)
    shadow = Image.new('L', (W, H), 0); sd = ImageDraw.Draw(shadow)
    sd.polygon([(s(300), s(486)), (s(900), s(486)), (s(960), s(530)), (s(260), s(530))], fill=70)
    im2 = canvas(); vgrad(im2, (246, 222, 196), SKY2, 0, 420)
    d = ImageDraw.Draw(im2)
    sun(d, 980, 120, 60)
    carmel(d, 360); houses(d, 380, 30, 2, [(222, 206, 190), (232, 220, 206), (210, 196, 182)])
    rect(d, 0, 470, 1200, 675, (200, 194, 186)); rect(d, 0, 470, 1200, 486, STONE)
    rect(d, 0, 560, 1200, 675, (168, 162, 156))
    for x in range(20, 1200, 120):
        rect(d, x, 612, x + 60, 620, CREAM)
    im2.paste(Image.new('RGB', (W, H), (120, 112, 104)), (0, 0), shadow); d = ImageDraw.Draw(im2)
    poly(d, [(330, 250), (870, 250), (900, 290), (300, 290)], TERRA)
    rect(d, 300, 290, 900, 300, TERRA_D)
    for px in (340, 860):
        rect(d, px - 7, 300, px + 7, 486, GRAPHITE)
    rect(d, 420, 420, 780, 436, GRAPHITE2, r=6); rect(d, 440, 436, 450, 486, GRAPHITE); rect(d, 750, 436, 760, 486, GRAPHITE)
    person(d, 520, 486, 130, GRAPHITE, (120, 150, 170)); person(d, 640, 486, 120, GRAPHITE, TERRA_D)
    rect(d, 960, 330, 972, 486, GRAPHITE2); circ(d, 966, 318, 26, TERRA)
    finish(im2, 'p2-bus-shade')


# p3 — seaside promenade with paving
def p3():
    im = canvas(); vgrad(im, SKY, SKY2, 0, 300)
    d = ImageDraw.Draw(im)
    sun(d, 200, 100, 44)
    rect(d, 0, 300, 1200, 400, SEA); rect(d, 0, 300, 1200, 312, SEA_D)
    for x in range(40, 1200, 160):
        line(d, [(x, 350), (x + 40, 346), (x + 80, 350)], (190, 214, 222), 4)
    rect(d, 0, 400, 1200, 418, GRAPHITE2)
    for x in range(0, 1200, 40):
        rect(d, x + 6, 380, x + 12, 400, GRAPHITE2)
    line(d, [(0, 380), (1200, 380)], GRAPHITE2, 6)
    # paving in perspective
    rect(d, 0, 418, 1200, 675, SAND)
    for i in range(0, 9):
        y = 418 + (i ** 1.6) * 8.5
        line(d, [(0, y), (1200, y)], STONE, 3)
    for i in range(-12, 13):
        line(d, [(600 + i * 26, 418), (600 + i * 150, 675)], STONE, 3)
    # broken tiles highlighted
    poly(d, [(560, 560), (660, 560), (680, 610), (540, 610)], (190, 176, 160))
    line(d, [(570, 568), (610, 590), (600, 605)], GRAPHITE2, 4)
    line(d, [(640, 565), (625, 585), (655, 602)], GRAPHITE2, 4)
    palm(d, 160, 470, 210); palm(d, 1050, 480, 230)
    person(d, 860, 560, 120, GRAPHITE, TERRA)
    rect(d, 900, 540, 960, 548, GRAPHITE2, r=3); circ(d, 910, 556, 9, GRAPHITE); circ(d, 950, 556, 9, GRAPHITE)  # stroller
    rect(d, 905, 512, 955, 542, (120, 150, 170), r=10)
    finish(im, 'p3-promenade')


def bike(d, x, y, r, frame):
    for wx in (x, x + r * 2.6):
        d.ellipse([s(wx - r), s(y - r), s(wx + r), s(y + r)], outline=GRAPHITE, width=s(7))
    line(d, [(x, y), (x + r * 1.1, y - r * 1.1), (x + r * 2.0, y - r * 1.1), (x + r * 2.6, y)], frame, 8)
    line(d, [(x + r * 1.1, y - r * 1.1), (x + r * 1.3, y), (x, y)], frame, 8)
    line(d, [(x + r * 1.3, y), (x + r * 2.0, y - r * 1.1)], frame, 8)
    line(d, [(x + r * 2.0, y - r * 1.1), (x + r * 2.1, y - r * 1.5)], GRAPHITE, 6)
    line(d, [(x + r * 1.0, y - r * 1.3), (x + r * 1.25, y - r * 1.3)], GRAPHITE, 8)


# p4 — bike racks in the centre
def p4():
    im = canvas(); vgrad(im, SKY, SKY2, 0, 380)
    d = ImageDraw.Draw(im)
    rect(d, 60, 120, 380, 470, (232, 214, 196)); rect(d, 400, 60, 760, 470, (222, 206, 190)); rect(d, 780, 150, 1140, 470, (236, 222, 208))
    for bx0, by0, bx1 in [(60, 120, 380), (400, 60, 760), (780, 150, 1140)]:
        for wx in range(bx0 + 30, bx1 - 30, 60):
            for wy in range(by0 + 30, 420, 70):
                rect(d, wx, wy, wx + 30, wy + 40, (196, 210, 216))
    rect(d, 520, 380, 640, 470, TERRA_D)
    rect(d, 0, 470, 1200, 675, (206, 198, 188)); rect(d, 0, 470, 1200, 484, STONE)
    for x in range(140, 1100, 150):
        d.arc([s(x), s(500), s(x + 70), s(640)], 180, 360, fill=GRAPHITE2, width=s(10))
        line(d, [(x + 5, 570), (x + 5, 640)], GRAPHITE2, 10); line(d, [(x + 65, 570), (x + 65, 640)], GRAPHITE2, 10)
    bike(d, 150, 630, 34, TERRA); bike(d, 450, 630, 34, (120, 150, 170)); bike(d, 750, 630, 34, SAGE_D)
    finish(im, 'p4-bike-parking')


# p5 — safe zebra crossing at a school
def p5():
    im = canvas(); vgrad(im, SKY, SKY2, 0, 380)
    d = ImageDraw.Draw(im)
    rect(d, 120, 160, 760, 430, (238, 222, 204)); poly(d, [(100, 170), (440, 80), (780, 170)], TERRA)
    for wx in range(160, 740, 90):
        rect(d, wx, 220, wx + 50, 280, (196, 210, 216)); rect(d, wx, 320, wx + 50, 380, (196, 210, 216))
    rect(d, 400, 330, 480, 430, TERRA_D, r=6)
    circ(d, 440, 130, 22, CREAM)
    tree(d, 900, 400, 70); tree(d, 1080, 410, 60)
    rect(d, 0, 430, 1200, 470, STONE)
    rect(d, 0, 470, 1200, 640, (132, 128, 124)); rect(d, 0, 640, 1200, 675, STONE)
    for i in range(7):
        x = 360 + i * 70
        poly(d, [(x, 470), (x + 44, 470), (x + 60, 640), (x + 6, 640)], CREAM)
    rect(d, 880, 260, 892, 470, GRAPHITE)
    rect(d, 858, 230, 914, 380, GRAPHITE, r=10)
    circ(d, 886, 262, 18, (120, 110, 100)); circ(d, 886, 306, 18, (120, 110, 100)); circ(d, 886, 350, 18, (110, 180, 120))
    person(d, 300, 470, 140, GRAPHITE, (120, 150, 170)); child(d, 250, 470, 95, TERRA); child(d, 210, 470, 88, (232, 190, 90))
    finish(im, 'p5-school-crossing')


# p6 — parking by the promenade at the weekend
def p6():
    im = canvas(); vgrad(im, SKY, SKY2, 0, 260)
    d = ImageDraw.Draw(im)
    rect(d, 0, 260, 1200, 360, SEA); rect(d, 0, 260, 1200, 270, SEA_D)
    sun(d, 1040, 90, 40)
    rect(d, 0, 360, 1200, 400, SAND)
    palm(d, 120, 400, 180); palm(d, 640, 400, 200)
    rect(d, 0, 400, 1200, 675, (150, 146, 142))
    for x in range(40, 1200, 190):
        line(d, [(x, 470), (x - 40, 675)], CREAM, 6)
    car(d, 70, 600, 170, TERRA); car(d, 260, 600, 170, (120, 150, 170)); car(d, 450, 600, 170, CREAM)
    car(d, 640, 600, 170, SAGE_D); car(d, 830, 600, 170, GRAPHITE2)
    rect(d, 1060, 420, 1072, 600, GRAPHITE)
    rect(d, 1026, 380, 1106, 460, (60, 110, 170), r=10)
    circ(d, 1066, 420, 22, CREAM)  # parking sign without a letter
    finish(im, 'p6-promenade-parking')


# p7 — shade over a playground
def p7():
    im = canvas(); vgrad(im, (246, 222, 196), SKY2, 0, 380)
    d = ImageDraw.Draw(im)
    sun(d, 1030, 110, 56)
    carmel(d, 350); houses(d, 380, 30, 7, [(222, 206, 190), (232, 220, 206), (210, 196, 182)])
    rect(d, 0, 430, 1200, 675, (226, 210, 176)); rect(d, 0, 430, 1200, 446, SAGE)
    tree(d, 90, 470, 70); tree(d, 1110, 480, 76)
    # shade sail
    poly(d, [(250, 180), (930, 150), (840, 290), (330, 300)], TERRA)
    poly(d, [(330, 300), (840, 290), (820, 306), (340, 316)], TERRA_D)
    for px, py in [(250, 180), (930, 150), (840, 290), (330, 300)]:
        rect(d, px - 6, py, px + 6, 560, GRAPHITE)
    # slide and swing
    rect(d, 420, 400, 520, 560, (120, 150, 170)); poly(d, [(520, 400), (540, 400), (680, 560), (640, 560)], (232, 190, 90))
    line(d, [(720, 380), (720, 560)], GRAPHITE2, 10); line(d, [(820, 380), (820, 560)], GRAPHITE2, 10); line(d, [(710, 380), (830, 380)], GRAPHITE2, 10)
    line(d, [(750, 380), (750, 500)], GRAPHITE, 4); line(d, [(790, 380), (790, 500)], GRAPHITE, 4); rect(d, 742, 500, 798, 510, TERRA_D)
    child(d, 600, 560, 90, TERRA); child(d, 880, 560, 96, (120, 150, 170))
    finish(im, 'p7-playground-shade')


# c1 — street light that is out
def c1():
    im = canvas(); vgrad(im, NIGHT, NIGHT2, 0, 460)
    d = ImageDraw.Draw(im)
    houses(d, 460, 30, 11, [(60, 66, 84), (70, 76, 94), (54, 60, 76)])
    rect(d, 0, 460, 1200, 675, (70, 74, 82)); rect(d, 0, 460, 1200, 480, (96, 98, 104))
    for x in (180, 980):
        glow = Image.new('L', (W, H), 0); gd = ImageDraw.Draw(glow)
        gd.ellipse([s(x - 140), s(150), s(x + 140), s(470)], fill=120)
        glow = glow.filter(ImageFilter.GaussianBlur(s(40)))
        im.paste(Image.new('RGB', (W, H), WARM), (0, 0), glow); d = ImageDraw.Draw(im)
        rect(d, x - 6, 200, x + 6, 480, GRAPHITE); circ(d, x, 200, 16, (255, 236, 190))
    x = 580
    rect(d, x - 6, 200, x + 6, 480, GRAPHITE); line(d, [(x, 200), (x + 60, 190)], GRAPHITE, 10)
    circ(d, x + 64, 194, 16, (90, 94, 104))
    line(d, [(x + 92, 170), (x + 108, 150)], TERRA, 6); line(d, [(x + 100, 190), (x + 124, 186)], TERRA, 6); line(d, [(x + 88, 210), (x + 104, 226)], TERRA, 6)
    person(d, 640, 600, 120, (30, 34, 44), (60, 64, 76))
    finish(im, 'c1-streetlight')


# e1 — car parked on the sidewalk
def e1():
    im = canvas(); vgrad(im, SKY, SKY2, 0, 330)
    d = ImageDraw.Draw(im)
    houses(d, 360, 30, 21, [(232, 214, 196), (222, 206, 190), (236, 222, 208)])
    rect(d, 0, 360, 1200, 380, (214, 200, 186))
    # sidewalk seen from above at an angle: light paving with a tile grid
    rect(d, 0, 380, 1200, 540, (236, 228, 216))
    for i in range(5):
        y = 380 + i * 32
        line(d, [(0, y), (1200, y)], (214, 204, 190), 3)
    for x in range(-200, 1400, 70):
        line(d, [(x, 380), (x - 60, 540)], (214, 204, 190), 3)
    rect(d, 0, 540, 1200, 556, GRAPHITE2)  # curb
    rect(d, 0, 556, 1200, 675, (132, 128, 124))
    for x in range(30, 1200, 180):
        rect(d, x, 620, x + 90, 630, CREAM)
    tree(d, 1060, 420, 64)
    car(d, 380, 520, 360, TERRA)  # whole car stands on the sidewalk
    person(d, 230, 640, 130, GRAPHITE, (120, 150, 170))  # pedestrian forced onto the road
    finish(im, 'e1-sidewalk-parking')


for f in (p1, p2, p3, p4, p5, p6, p7, c1, e1):
    f()
print('ok')

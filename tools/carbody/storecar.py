"""Store cars into game bodies, the same way for every car (README.md).

    python3 tools/carbody/storecar.py kruzer80

Input, assets/cars/<car>/parts.json: every visible part of the store model as
Studio has it (dumped in Edit with game:GetObjects, never inserted): index,
name, parent, class, CFrame components, Size, colour, material,
transparency, and for MeshParts the mesh id, texture id, MeshSize and the
triangle count at full detail (from Studio's cache, rbxcache.py).

For each car, CARS below says what goes (roof gear, badges, plain parts
and unions, which the body builder cannot use), which texture ids to drop
(stickers, plates), the role of every part (body standard), which four
parts are the tyres, and the real wheelbase. The script then:

  1. finds the four wheel centres; the car's forward, up and right axes
     come from them, so a model built pitched or turned is levelled and
     turned to face -Z;
  2. scales the model so the wheel centres sit on the real wheelbase, with
     the origin on the ground under the wheelbase centre (RIG_SPEC.md);
  3. writes every kept part as a body piece referencing its store mesh id,
     and the Batrol's wheel (the store wheels are far heavier), scaled to
     this car's tyre;
  4. cuts badges out of meshes that must stay (CARS "cuts"): the store mesh
     is saved as assets/cars/<car>/<piece>_source.obj (rbxcache.py), the
     connected islands inside a badge box are removed, and the rest ships as
     a generated piece (src/shared/CarMeshes/<Car>) plus <piece>.obj for
     Studio's 3D Importer (README.md);
  5. writes assets/cars/<car>/catalog.luau with the pieces and the rig
     numbers, and prints the triangle count before and after.
"""
import json
import math
import os
import sys

import numpy as np

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))

# The Batrol's wheel (tools/carbody/batrol.py), in its wheel space, sized for
# a 0.428 m tyre radius: 382 + 4,414 + 1,510 triangles.
BATROL_RADIUS = 0.428
BATROL_WHEEL = [
    {"name": "Rim_Face", "meshId": 8941522368, "color": (248, 248, 248), "material": "SmoothPlastic", "sizeM": (0.5341, 0.508, 0.0382), "offsetM": (-0.1366, 0.022, -0.0005), "triangles": 382},
    {"name": "Rim", "meshId": 8941509678, "color": (202, 203, 209), "material": "SmoothPlastic", "sizeM": (0.5656, 0.5675, 0.3144), "offsetM": (-0.0011, 0.0038, -0.0005), "triangles": 4414},
    {"name": "Tyre", "meshId": 8941514489, "color": (25, 25, 25), "material": "Rubber", "sizeM": (0.8555, 0.856, 0.2888), "offsetM": (0, 0, 0), "triangles": 1510},
]


def role_kruzer80(p):
    col, tr, tex = tuple(p["col"]), p["tr"], p.get("tex")
    if p["p"] == "Shut":
        return "Spare", {}
    # The real lamp lenses, textured with photos of the lamps: all of part 74
    # is the two headlamps, all of part 97 the two tail clusters (CarLamps
    # lights them by clearing the texture).
    if p["i"] == 74:
        return "HeadLamps", {"castShadow": False}
    if p["i"] == 97:
        return "TailLamps", {"castShadow": False}
    if 0 < tr < 1:
        return "Glass", {"castShadow": False}
    if tex in (7179126327, 2972069630) or col == (139, 131, 112) or p["p"] == "SW":
        return "Interior", {"castShadow": False}
    if col == (248, 248, 248):
        return "Body", {"paint": True}
    if col == (17, 17, 17):
        return "Trim", {}
    return "Chrome", {}


def role_kruzer100(p):
    n, tr = p["n"].lower(), p["tr"]
    if n == "primary":
        return "Body", {"paint": True}
    if n == "krasnoesteklo":
        return "TailLamps", {"castShadow": False}
    if 0 < tr < 1 or n.startswith("vehicle_generic_glass") or n == "gredazadstdlt":
        return "Glass", {"castShadow": False}
    if "front light" in n:
        return "HeadLamps", {"castShadow": False}
    if "rear light" in n:
        return "TailLamps", {"castShadow": False}
    if n.startswith("foglight"):
        return "FogLamps", {"castShadow": False}
    if n == "vehiclelights":
        return "Indicators", {"castShadow": False}
    if n.startswith("lcx100") or n == "lcx100dolmattxt" or p["p"] in ("movsteer_0.5", "brake", "throttle", "handbrake", "shifter", "chassis"):
        return "Interior", {"castShadow": False}
    if n == "silver2":
        return "Chrome", {}
    return "Trim", {}


def role_lekzas(p):
    n, tr = p["n"].replace("Meshes/", ""), p["tr"]
    if n.startswith("Paint"):
        return "Body", {"paint": True}
    lamp = {"F Glass (1)": "HeadLamps", "Light(s) CDCBCB": "ReverseLamps"}
    if n in lamp:
        return lamp[n], {"castShadow": False}
    if n.startswith("Light(s) C44747"):  # the tail lamps and the high brake light
        return "TailLamps", {"castShadow": False}
    if n.startswith("Light(s) C8AA6E") or n.startswith("L C8AA6E"):  # indicators and side markers
        return "Indicators", {"castShadow": False}
    if n in ("Light(s) 6A6A6A", "Light(s) 6A6A6A.007"):  # the two low in the bumper
        return "FogLamps", {"castShadow": False}
    if n.startswith("Light(s) 6A6A6A"):  # headlamp reflectors behind the lens
        return "Trim", {}
    if 0 < tr < 1:
        return "Glass", {"castShadow": False}
    if n.startswith("Interieur") or n.startswith("C4BEB9"):
        return "Interior", {"castShadow": False}
    if n.startswith("Dessous"):
        return "Underbody", {}
    if "Chrome" in n or n == "A6A6A6":
        return "Chrome", {}
    return "Trim", {}


KROWNVIK_INTERIOR = {9, 33, 36, 49, 54, 57, 65, 66, 77, 100, 101, 102, 103, 104, 106, 107, 108, 109, 111, 112, 113, 114, 115, 116}


def role_krownvik(p):
    n, tr, col, mat = p["n"], p["tr"], tuple(p["col"]), p["mat"]
    # The lamps are the textured lamp faces (the tail-light mesh, 91, and the
    # headlamp and corner-lamp faces split out of the grille, "cuts"). The
    # kit's own lamp parts (F, FLI, FRI, R, RLI, RRI) are plain boxes it hid
    # inside them to carry its lights: trim here. RV, beside the plate, is
    # the reverse lamp's own shape.
    # The clear covers over the headlamps (124), the corner lamps (92, 93)
    # and the reverse lamps (37) are the whole lamp face: they light with them.
    if p["i"] == 91:
        return "TailLamps", {"castShadow": False}
    if p["i"] in (124, 92, 93):  # over the headlamps and the two corner lamps
        return "HeadLamps", {"castShadow": False}
    if n == "RV" or p["i"] == 37:
        return "ReverseLamps", {"castShadow": False}
    if n == "Color":
        return "Body", {"paint": True}
    if 0 < tr < 1:  # windows, and the clear covers over the lamps
        return "Glass", {"castShadow": False}
    if p["i"] in KROWNVIK_INTERIOR:
        return "Interior", {"castShadow": False}
    if n == "Chrome" or col == (202, 203, 209):
        return "Chrome", {}
    if mat == "Fabric" and p["i"] == 97:  # the floor pan and arches, one mesh
        return "Underbody", {}
    return "Trim", {}


def role_krownvikfleet(p):
    n, tr, tex = p["n"].split("_Meshpart")[0], p["tr"], p.get("tex")
    # Its lamps are parts of their own: the headlamp and its lens with the
    # corner parking lamps light as the whole front lamp (the owner's rule on
    # the Krown Vik); the brake light and the rear lamp face are the tail;
    # the small amber lamps front and rear stay as indicators.
    lamp = {"HeadLight": "HeadLamps", "Lens": "HeadLamps", "ParkingLight1": "HeadLamps", "ParkingLight2": "HeadLamps",
            "LightGlass1": "HeadLamps", "LightGlass2": "HeadLamps",  # the tinted covers: the whole lamp face
            "BrakeLight": "TailLamps", "RearLight": "TailLamps", "ReverseLight": "ReverseLamps",
            "Left1": "Indicators", "Right1": "Indicators", "Left2": "Indicators", "Right2": "Indicators"}
    if n in lamp:
        return lamp[n], {"castShadow": False}
    if 0 < tr < 1:
        return "Glass", {"castShadow": False}
    if p["p"] in ("Interior", "Wheel") or n.endswith("interior") or n in ("RRinterior", "RLinterior", "FRinterior", "FLinterior"):
        return "Interior", {"castShadow": False}
    if p["p"] == "Chassis" or n == "UnderBody":
        return "Underbody", {}
    if tex is None and tuple(p["col"]) == (163, 162, 165):
        return "Body", {"paint": True}
    return "Trim", {}


def role_tahu(p):
    n, i, tr, col, mat = p["n"], p["i"], p["tr"], tuple(p["col"]), p["mat"]
    # Its lamps are the kit's own lamp parts (Lights): F is the outer headlamp
    # and the strip under it, 99 the inner headlamp, 97 the fog lamps; the
    # front ambers (FLI, FRI) and the amber side markers (90) are
    # indicators; at the back R is the upper red section, RLI and RRI the
    # lower, 53 the high brake light, RV the white reverse band between.
    lamp = {121: "HeadLamps", 99: "HeadLamps", 97: "FogLamps", 122: "Indicators", 123: "Indicators", 90: "Indicators",
            126: "TailLamps", 124: "TailLamps", 127: "TailLamps", 53: "TailLamps", 125: "ReverseLamps"}
    if i in lamp:
        return lamp[i], {"castShadow": False}
    if p["p"] == "SW":
        return "SteeringWheel", {"castShadow": False}
    if n == "Color":
        return "Body", {"paint": True}
    if 0 < tr < 1:  # windows, and the red covers over the tail lamps
        return "Glass", {"castShadow": False}
    if col == (49, 49, 49) or (col == (49, 49, 4) and mat == "Sand"):
        return "Interior", {"castShadow": False}
    if col in ((202, 203, 209), (231, 231, 236)) or (col == (163, 162, 165) and mat == "Metal"):
        return "Chrome", {}
    if i == 96:  # the frame and floor pan
        return "Underbody", {}
    return "Trim", {}


def role_sonatta(p):
    n, i, tr = p["n"], p["i"], p["tr"]
    if n == "Paint":
        return "Body", {"paint": True}
    if p["p"] == "Headlights":  # the headlamp and fog lamp units, lens and all
        return "HeadLamps", {"castShadow": False}
    if n.startswith("Taillights"):  # the red strips on the boot lid
        return "TailLamps", {"castShadow": False}
    if n == "Steering Wheel":
        return "SteeringWheel", {"castShadow": False}
    if p["p"] == "Interior":
        return "Interior", {"castShadow": False}
    if 0 < tr < 1:
        return "Glass", {"castShadow": False}
    if n in ("Chrome Trim", "Exhausts"):
        return "Chrome", {}
    if n == "Chassis":
        return "Underbody", {}
    return "Trim", {}


def role_akord(p):
    i, tr, col, tex, mat = p["i"], p["tr"], tuple(p["col"]), p.get("tex"), p["mat"]
    # Its lamps: the clear headlamp covers (91) are the whole lamp face; at
    # the back the red cluster lenses (56, 88) with their cover (89), the
    # round lamps in them (R), the red bars on the boot lid (52); Rev the
    # white reverse lamps; the amber front markers and mirror lamps are
    # indicators. The kit's Light box inside the headlamps stays trim.
    lamp = {91: "HeadLamps", 56: "TailLamps", 88: "TailLamps", 89: "TailLamps", 58: "TailLamps", 52: "TailLamps",
            64: "ReverseLamps", 66: "Indicators", 61: "Indicators", 63: "Indicators"}
    if i in lamp:
        return lamp[i], {"castShadow": False}
    if p["p"] == "SW":
        return "SteeringWheel", {"castShadow": False}
    if 0 < tr < 1:
        return "Glass", {"castShadow": False}
    if col == (205, 205, 205) and not tex:
        return "Body", {"paint": True}
    if tex or col in ((86, 66, 54), (35, 35, 35), (25, 25, 25)):
        return "Interior", {"castShadow": False}
    if col == (163, 162, 165) and mat == "SmoothPlastic":
        return "Chrome", {}
    if i == 85:  # the floor pan
        return "Underbody", {}
    return "Trim", {}


def role_kamri12(p):
    n, i, tr, col = p["n"], p["i"], p["tr"], tuple(p["col"])
    # Its lamps: the headlamp units (159) and the daytime lamp strip (DRL);
    # the tail lamps and fog lamps are islands of the textured trim (145),
    # split out ("cuts"); the high brake lamp inside the rear window (169).
    lamp = {159: "HeadLamps", 176: "HeadLamps", 169: "TailLamps"}
    if i in lamp:
        return lamp[i], {"castShadow": False}
    if p["p"] == "SW":
        return "SteeringWheel", {"castShadow": False}
    if n == "paint":
        return "Body", {"paint": True}
    low = n.lower()
    if any(k in low for k in ("interior", "door", "seat", "leat", "salon")) or n == "lol":
        return "Interior", {"castShadow": False}
    if 0 < tr < 1:
        return "Glass", {"castShadow": False}
    return "Trim", {}


def role_kruzer300(p):
    n, i, tr, col, grp = p["n"], p["i"], p["tr"], tuple(p["col"]), p["p"]
    # Its lamps are the kit's own lamp parts: the low and high beam units,
    # the light strips (DRL), the fog lamps; at the back the red cluster
    # parts (RRL, BRAKE, BRAKE2 the high one), with their red lenses (Lense
    # 124, 162) lit as the whole lamp face; REVERSE; the ambers (LI, RI).
    if n in ("Lowbeam1", "Lowbeam2", "HB1", "DRL"):
        return "HeadLamps", {"castShadow": False}
    if n == "Fog":
        return "FogLamps", {"castShadow": False}
    if n in ("RRL", "BRAKE", "BRAKE2") or (grp == "Lense" and col == (117, 0, 0)):
        return "TailLamps", {"castShadow": False}
    if n == "REVERSE":
        return "ReverseLamps", {"castShadow": False}
    if n in ("LI", "RI", "LI1", "RI1", "LI2", "RI2"):
        return "Indicators", {"castShadow": False}
    if grp == "SW":
        return "SteeringWheel", {"castShadow": False}
    if n == "COLOR":
        return "Body", {"paint": True}
    if 0 < tr < 1:
        return "Glass", {"castShadow": False}
    # The cabin; the door cards (textured parts of the doors). Textured
    # parts elsewhere are outside: the black plastic bumpers, the lamp
    # housings, the tailgate trim.
    if grp in ("Interior", "Seat", "DoorDash", "Display") or (grp == "Door" and p.get("tex")):
        return "Interior", {"castShadow": False}
    if grp == "Chrome" or (col == (163, 162, 165) and grp in ("Mirror", "Door", "Other")):
        return "Chrome", {}
    return "Trim", {}


def role_kabris(p):
    n, i, tr, col, grp = p["n"], p["i"], p["tr"], tuple(p["col"]), p["p"]
    # Its lamps: the headlamp inserts under the clear front lenses (115,
    # 116) and the red tail lenses (150, 151) are seen; the kit's own light
    # parts are invisible Neon shapes it shows when lit, and CarLamps shows
    # them the same way: the low and high beams (89, 91, 73, 74), the brake
    # shapes over the tail lenses and the high brake lamp (84, 85, 86), the
    # reverse lamps (113, 114). The blinkers stay dropped.
    if i in (115, 116, 73, 74, 89, 91):
        return "HeadLamps", {"castShadow": False}
    if i in (150, 151, 84, 85, 86):
        return "TailLamps", {"castShadow": False}
    if i in (113, 114):
        return "ReverseLamps", {"castShadow": False}
    # The body colour parts; the doors' window frames (13, 21, 39, 50) are
    # light grey in the store model, a police two-tone, and read as white
    # frames on a painted car (seen in pearl, 2026-12-21): painted too.
    if col in ((37, 71, 51), (223, 223, 222)):
        return "Body", {"paint": True}
    if 0 < tr < 1:
        return "Glass", {"castShadow": False}
    # The steering wheel: its rim, spokes and hub are parts of their own.
    if i in (25, 26, 27, 29):
        return "SteeringWheel", {"castShadow": False}
    # The cabin: seats, the dash and its pieces (Chassis), the door cards,
    # the pedals, the gauge needles.
    if grp in ("L seat", "R seat", "CarDash", "Chassis", "BP", "GP") or i in (7, 65, 10, 11, 20, 22, 31, 35, 47, 48, 34, 44, 36):
        return "Interior", {"castShadow": False}
    return "Trim", {}


def role_hailuks(p):
    n, grp = p["n"], p["p"]
    # Its lamps are the kit's own lamp parts: the headlamp unit with its
    # clear cover (the whole lamp face), the fog lamps, the red tail cluster
    # (Brake), the reverse strip (RV) and the amber Left/Right strips, each
    # one mesh holding that side's front and rear indicators.
    if n in ("Headlight", "Headlightglass"):
        return "HeadLamps", {"castShadow": False}
    if n == "Foglights":
        return "FogLamps", {"castShadow": False}
    if n == "Brake":
        return "TailLamps", {"castShadow": False}
    if n == "RV":
        return "ReverseLamps", {"castShadow": False}
    if n in ("Left", "Right"):
        return "Indicators", {"castShadow": False}
    if grp == "Paint":
        return "Body", {"paint": True}
    if n == "Glass":
        return "Glass", {"castShadow": False}
    if grp == "Interior":
        return "Interior", {"castShadow": False}
    if n == "Chrome":
        return "Chrome", {}
    return "Trim", {}


def role_kamrilux(p):
    n, i, tr, col = p["n"], p["i"], p["tr"], tuple(p["col"])
    x, y, z = p["cf"][:3]
    # Its lamps: the headlamp units (60, 67) under their clear covers (34,
    # the whole lamp face); the red tail lenses (38, 46, 74, 87), the kit's
    # red strips and high brake lamp (2, 3, 4) and the clear cover over the
    # tail clusters (69); the kit's reverse lamps (7, 8) and indicators.
    if i in (34, 60, 67):
        return "HeadLamps", {"castShadow": False}
    if i in (2, 3, 4, 38, 46, 69, 74, 87):
        return "TailLamps", {"castShadow": False}
    if i in (7, 8):
        return "ReverseLamps", {"castShadow": False}
    if i in (9, 10, 11, 12):
        return "Indicators", {"castShadow": False}
    # The maker named its painted panels PAINT (the black bonnet too).
    if n == "PAINT":
        return "Body", {"paint": True}
    if 0 < tr < 1:
        return "Glass", {"castShadow": False}
    # The steering wheel: the plain wheel (114) under the badged spoke piece
    # that is dropped (115).
    if i == 114:
        return "SteeringWheel", {"castShadow": False}
    if col in ((205, 205, 205), (202, 203, 209), (180, 180, 180)):
        return "Chrome", {}
    # The cabin: everything else inside the doors, above the floor pan.
    if -0.7 <= x <= 5.2 and 2.3 <= y <= 5.9 and 168 <= z <= 180:
        return "Interior", {"castShadow": False}
    return "Trim", {}


KAROLLA_INTERIOR = {"Right", "Left", "FortuneCupHold", "Tachometer", "Speedometer", "Gauge", "Digitals",
                    "Boost PSI Gauge", "Boost PSI Gaug", "Model", "THIS IS NOT THE SHIFTER", "THIS IS NOT TH"}


def role_karolla(p):
    n, i, tr, col, grp = p["n"], p["i"], p["tr"], tuple(p["col"]), p["p"]
    # Its lamps: the clear headlamp covers (the whole lamp face), the red
    # brake lenses, the reverse lenses and their clear cover, the amber
    # corner and bumper indicators with the kit's own, the rear signals.
    if i == 169:
        return "HeadLamps", {"castShadow": False}
    if i == 186:
        return "TailLamps", {"castShadow": False}
    if i in (30, 73):
        return "ReverseLamps", {"castShadow": False}
    if i in (152, 176, 177, 179, 180, 226, 228, 229, 230):
        return "Indicators", {"castShadow": False}
    # The body colour; the right mirror is dark red in the store model.
    if col == (0, 16, 176) or i == 66:
        return "Body", {"paint": True}
    # The steering wheel and its quick-release hub.
    if i in (248, 250, 251, 252, 253, 254, 255, 256):
        return "SteeringWheel", {"castShadow": False}
    # The cabin: seats, gauges and their glass, cup holders, the radio,
    # pedals, shifter, mirror, the cabin shell.
    if grp.startswith(tuple(KAROLLA_INTERIOR)) or i in (65, 163, 190, 231, 241, 243, 245):
        return "Interior", {"castShadow": False}
    if 0 < tr < 1:
        return "Glass", {"castShadow": False}
    return "Trim", {}


def role_ghawwasa(p):
    n, i, tr, grp = p["n"], p["i"], p["tr"], p["p"]
    # Its lamps: the headlamp inserts (122) with the kit's lamp shape over
    # them (127, invisible until lit); the tail clusters (79) with the kit's
    # shape (129) and the high brake lamp (77); the kit's reverse shape
    # (128); the front indicators. The clear lamp covers stay trim, but the
    # inner headlamp cover (120) carries the reflectors' photo in front of
    # the inserts and hid their glow, and the tail cover (125) did the same
    # to the tail clusters (review, 2026-12-22): lenses too.
    if i in (120, 122, 127):
        return "HeadLamps", {"castShadow": False}
    if i in (77, 79, 125, 129):
        return "TailLamps", {"castShadow": False}
    if i == 128:
        return "ReverseLamps", {"castShadow": False}
    if i == 126:
        return "Indicators", {"castShadow": False}
    if i == 121:
        return "Trim", {"castShadow": False}
    # The body colour, the lower two-tone panels with it (one colour in the
    # store model).
    if n in ("Paint", "Paint (Two Tone)"):
        return "Body", {"paint": True}
    if i in (44, 45, 46, 47):
        return "SteeringWheel", {"castShadow": False}
    # The cabin, with the maker's tint layers over it ("(Paint)", see-through
    # dark copies of the cabin meshes).
    if n.endswith("(Paint)") or grp in ("Interior", "Interior Paint") or i in (130, 169):
        return "Interior", {"castShadow": False}
    if 0 < tr < 1:
        return "Glass", {"castShadow": False}
    if n.startswith(("LDpanel", "RDpanel", "LDmisc", "RDmisc", "RearDoorsMisc", "RearDoorsPanel")):
        return "Interior", {"castShadow": False}
    return "Trim", {}


ALTEMA_HEAD = (33, 90, 91, 92)
ALTEMA_TAIL = (30, 44, 82, 83, 84, 85, 100, 281, 282, 287, 288)
ALTEMA_REVERSE = (22, 42, 280, 286)
ALTEMA_INDICATORS = (87, 88, 101, 224)


def role_altema(p):
    n, i, tr, col, mat = p["n"], p["i"], p["tr"], tuple(p["col"]), p["mat"]
    x, y, z = p["cf"][:3]
    # Its lamps are the kit's own lamp parts: the beam strips and their
    # reflector (front), the red tail lenses on the body and the boot lid
    # with the high brake lamp, the reverse strips and their clear lenses,
    # the indicators (front, rear corners, the mirror's).
    if i in ALTEMA_HEAD:
        return "HeadLamps", {"castShadow": False}
    if i in ALTEMA_TAIL:
        return "TailLamps", {"castShadow": False}
    if i in ALTEMA_REVERSE:
        return "ReverseLamps", {"castShadow": False}
    if i in ALTEMA_INDICATORS:
        return "Indicators", {"castShadow": False}
    if col == (248, 248, 248) and mat != "Neon":
        return "Body", {"paint": True}
    if 0 < tr < 1:
        return "Glass", {"castShadow": False}
    if i in (214, 215, 216):
        return "SteeringWheel", {"castShadow": False}
    if -10.6 <= x <= -1.5 and 1.9 <= y <= 5.8 and -15.2 <= z <= -7.6:
        return "Interior", {"castShadow": False}
    return "Trim", {}


CARS = {
    "kruzer80": {
        "title": "The early-90s Japanese full-size 4x4 (store 13118106368), with its interior",
        "wheelbaseM": 2.85,
        # Roof: rack, storage box, jerry cans, spare, light bar and LEDs. "h":
        # a cluster of plain parts and unions on the dash, which the builder
        # cannot use. The tailgate spare wheel ("Shut", 15,521 triangles)
        # stays: the owner wants it.
        "dropGroups": {"Offroader Roof Rack", "Jerry Cans", "Spare Tire", "Light Bar", "LED Lights", "h"},
        # The wheels (body pieces no more: one of them becomes wheelPieces),
        # the grille badge (95), the tailgate emblem (45), the lettering strip
        # over the plate (37), the 4WD and grade badges beside it (39), and
        # the lettering on the rear mudflaps (94).
        "dropParts": {46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 95, 45, 37, 39, 94},
        # The flame stripes.
        "dropTextures": {7183908487},
        # The door mouldings carry the side lettering in the body texture:
        # plain black instead.
        "plain": {6: (17, 17, 17), 13: (17, 17, 17), 22: (17, 17, 17), 30: (17, 17, 17)},
        "tyres": [46, 49, 52, 55],
        # The front-left wheel (tyre, rim, hub), mirrored to all four.
        "wheelParts": {46: "Tyre", 47: "Rim", 48: "Rim_Hub"},
        "frontPart": 90,  # the front bumper
        # The tailgate spare is a full road tyre (0.93 m) and hid most of the
        # right tail lamp. Shrunk to 0.8 about its centre, drawn in towards
        # the door (pivotZ, the door face) and moved 6.3 cm inboard, it fits
        # between the plate mount and the lamp (owner, 2026-09-25).
        "spare": {"parts": {112, 113, 114, 115}, "tyre": 114, "scale": 0.8, "pivotZ": 2.40, "shiftM": (-0.063, 0, 0)},
        # The plate mount, a bare black block that read as a hole: body
        # colour until the game's own plates go on it.
        "paintParts": {36},
        "role": role_kruzer80,
        "paint": (236, 236, 232),
    },
    "lekzas": {
        "title": "The early-2000s Japanese luxury saloon (store 5405292580), with its interior",
        "wheelbaseM": 2.925,
        "dropGroups": set(),
        # The wheels (one becomes wheelPieces) and the brake calipers, which
        # are fixed to the hub and would spin as wheel pieces.
        "dropParts": {3, 4, 5, 6, 7, 9, 10, 11, 12, 13, 17, 18, 19, 20, 21, 23, 24, 25, 26, 27, 2, 14, 16, 28},
        "dropTextures": set(),
        "tyres": [6, 12, 20, 26],
        # The front-left wheel: tyre, rim, centre cap (plain), nuts, disc.
        "wheelParts": {6: "Tyre", 7: "Rim", 3: "Rim_Cap", 4: "Rim_Nuts", 5: "Rim_Disc"},
        "frontPart": 63,  # the amber strip across the front bumper
        # The chrome (part 40: grille slats, window trim, door handles, bumper
        # strips) carries the maker's grille emblem, boot emblem and the two
        # boot scripts as islands of their own. Boxes in the mesh's space.
        "cuts": {
            40: {
                "source": "chrome_source.obj",
                "badges": [
                    ((-0.25, -0.80, -7.95), (0.25, -0.45, -7.65)),  # grille emblem, 652 triangles
                    ((-2.05, -0.10, 7.60), (-1.30, 0.06, 7.85)),  # maker's name, left of the boot
                    ((1.40, -0.10, 7.60), (2.02, 0.06, 7.85)),  # model name, right of the boot
                    ((-0.15, -0.05, 7.75), (0.15, 0.20, 7.90)),  # boot emblem
                ],
            },
        },
        "role": role_lekzas,
        "paint": (211, 190, 150),
    },
    "krownvik": {
        "title": "The mid-2000s American full-size V8 saloon (store 2930898738), with its interior",
        "wheelbaseM": 2.913,
        "dropGroups": set(),
        # The wheels (the front-left becomes wheelPieces), their centre caps
        # (the maker's oval, all of each cap), the tiny badge in the middle
        # of the steering wheel (38), and parts that are invisible in the
        # store model (plate lamps and a plate backing, fully transparent),
        # and the model name in raised letters on the boot panel (35: 672
        # triangles in a part 15 cm wide).
        "dropParts": {130, 131, 132, 133, 135, 136, 137, 138, 140, 141, 142, 143, 145, 146, 147, 148, 38, 31, 88, 123, 35},
        "dropTextures": set(),
        "tyres": [133, 136, 140, 147],
        "wheelParts": {133: "Tyre", 132: "Rim", 131: "Rim_Disc"},
        "frontPart": 83,  # the headlamps
        # The maker's oval is painted into the shared texture 1079416334
        # (u 0.147-0.426, v 0.626-0.742 from the top left): on the grille
        # (part 12, 52 of 200 faces) and the boot badge (part 30, 14 of 50).
        "cuts": {
            # The headlamps and the corner lamps are photos in the same
            # texture and in the same mesh as the grille: their faces become
            # the HeadLamps and Indicators pieces (the real lamp shapes).
            12: {
                "source": "grille_source.obj",
                "uvBoxes": [(0.147, 0.626, 0.426, 0.742)],
                "split": [
                    {"role": "HeadLamps", "uvBoxes": [(0.40, 0.60, 0.73, 0.76)]},
                    # The corner lamps light with the headlamps: the owner
                    # wanted the whole front lamp lit (2026-09-26). Their
                    # amber is in the same faces' texture, so it shows only
                    # with the lamps off.
                    {"role": "HeadLamps", "uvBoxes": [(0.0, 0.49, 0.345, 0.625)]},
                ],
            },
            30: {"source": "bootbadge_source.obj", "uvBoxes": [(0.147, 0.626, 0.426, 0.742)]},
        },
        "role": role_krownvik,
        "paint": (240, 240, 236),
    },
    "krownvikfleet": {
        "title": "The mid-2000s American full-size V8 saloon in fleet trim (store 14407499990), with its interior",
        "wheelbaseM": 2.913,
        "dropGroups": set(),
        # The wheels (the front-left becomes wheelPieces), the grille and boot
        # badges (105, 24: parts of their own), both plates (17, 126) and the
        # engine under the bonnet (42), which is never seen.
        "dropParts": {25, 26, 27, 38, 39, 40, 110, 111, 112, 123, 124, 125, 105, 24, 17, 126, 42},
        "dropTextures": set(),
        "tyres": [123, 110, 38, 25],
        "wheelParts": {123: "Tyre", 125: "Rim", 124: "Rim_Cap"},
        # The store model's left rims and caps face into the car (its right
        # ones face out): turned, the steel wheel and its centre cap show.
        "wheelFlip": {125, 124},
        "frontPart": 128,  # the front bumper
        # The maker's oval on the airbag, painted in the middle of the pad:
        # the pad's faces sample a plain spot of it instead.
        "cuts": {
            29: {"source": "steering_source.obj", "uvFlatten": [((0.07, 0.72, 0.14, 0.78), (0.066, 0.787))]},
        },
        "role": role_krownvikfleet,
        "paint": (240, 240, 236),
    },
    "tahu": {
        "title": "The late-2000s American full-size SUV (store 1370195897), with its interior",
        "wheelbaseM": 2.946,
        # The engine under the bonnet (never seen) and the kit's colliders
        # and seat markers.
        "dropGroups": {"ENGINE", "COLLIDERS", "GS"},
        # The wheels (the front-left becomes wheelPieces); the maker's bowtie
        # on the grille (116) and on the tailgate (46); the model and trim
        # names across the tailgate (51); two invisible parts (140, 144).
        "dropParts": {58, 59, 61, 62, 64, 65, 67, 68, 116, 46, 51, 140, 144},
        # The rim's texture carries the bowtie on the centre cap: plain
        # metal instead (wheelLook).
        "dropTextures": set(),
        "tyres": [58, 61, 64, 67],
        "wheelParts": {58: "Tyre", 59: "Rim"},
        "wheelLook": {59: ((200, 202, 206), "Metal")},
        "frontPart": 115,  # the front bumper
        "cuts": {
            # The front doors' chrome (mirror caps, the moulding strip) carries
            # the model name in raised letters above the strip: six islands
            # each, cut. Boxes in each mesh's space.
            20: {"source": "chromel_source.obj", "badges": [((-0.1, -3.2, 3.5), (0.2, -2.7, 6.6))]},
            34: {"source": "chromer_source.obj", "badges": [((-0.3, -3.5, 3.5), (-0.05, -3.1, 6.6))]},
            # The bowtie in the middle of the airbag, painted into the wheel's
            # texture (u 0.16-0.30, v 0.22-0.375, the ten hub faces): they
            # sample a plain spot of the pad.
            56: {"source": "steering_source.obj", "uvFlatten": [((0.16, 0.22, 0.30, 0.375), (0.166, 0.615))]},
        },
        "role": role_tahu,
        "paint": (236, 236, 232),
    },
    "sonatta": {
        "title": "The mid-2000s Korean family saloon (store 9547275128), with its interior",
        "wheelbaseM": 2.73,
        # The engine under the bonnet, never seen.
        "dropGroups": set(),
        "dropParts": {18},
        "dropTextures": set(),
        # Its wheels are plain parts with decals (no meshes): the Batrol's
        # wheel instead (no wheelParts).
        "tyres": [30, 32, 33, 31],
        "frontPart": 16,  # the grille
        "cuts": {
            # The chrome (window surrounds, door strips, the badges) carries
            # the maker's badge front and back, its name left of the boot,
            # the model name right of it and the engine badge under it, as
            # islands of their own. Boxes in the mesh's space.
            1: {
                "source": "chrome_source.obj",
                "badges": [
                    ((-2.2, -0.9, -57.5), (2.2, 1.2, -56.2)),  # grille badge, 476 faces
                    ((-2.3, 7.6, 55.6), (2.3, 10.0, 56.7)),  # boot badge, 528 faces
                    ((-14.7, 8.4, 54.7), (-10.5, 9.5, 56.0)),  # maker's name
                    ((10.0, 8.4, 54.7), (15.1, 9.5, 56.0)),  # model name
                    ((11.5, 1.3, 56.8), (13.4, 2.1, 57.5)),  # engine badge
                ],
            },
            # The window trim's texture also carries the grille badge's
            # backing (cut) and the tail lamps: the outer clusters on the wings
            # and the inner ones on the boot lid are islands of their own and
            # become the TailLamps piece (red, amber and reverse in one, so
            # it glows as one).
            13: {
                "source": "trim_source.obj",
                "badges": [((-2.2, -6.5, -58.3), (2.2, -4.3, -56.9))],
                "split": [{"role": "TailLamps", "boxes": [
                    ((-21.4, -2.0, 47.3), (-14.4, 2.0, 55.8)),
                    ((14.3, -2.0, 47.3), (21.4, 2.0, 55.8)),
                    ((-15.5, -2.0, 53.6), (-7.4, 1.8, 56.4)),
                    ((7.4, -2.0, 53.6), (15.4, 1.8, 56.4)),
                ]}],
            },
            # The maker's badge in the middle of the airbag, in the wheel's
            # texture (u 0.75-0.83, v 0.76-0.86): a plain spot of the pad.
            9: {"source": "steering_source.obj", "uvFlatten": [((0.75, 0.76, 0.83, 0.86), (0.744, 0.812))]},
        },
        "role": role_sonatta,
        "paint": (240, 240, 236),
    },
    "akord": {
        "title": "The late-2000s Japanese family saloon (store 4913850907), with its interior",
        "wheelbaseM": 2.8,
        "dropGroups": set(),
        # The wheels (the front-left becomes wheelPieces).
        "dropParts": {41, 42, 44, 45, 47, 48, 50, 51},
        "dropTextures": set(),
        "tyres": [42, 45, 48, 51],
        "wheelParts": {42: "Tyre", 41: "Rim"},
        "frontPart": 72,  # the grille
        "cuts": {
            # The grille chrome carries the maker's badge and its surround as
            # two islands of their own at its middle; the boot chrome the badge
            # and the model's script name. Boxes in each mesh's space.
            72: {"source": "grille_source.obj", "badges": [((-7.5, -8.6, 4.1), (7.5, 2.9, 12.0))]},
            54: {"source": "chrome_source.obj", "badges": [
                ((-7.3, -7.3, -41.3), (7.3, 3.4, -32.8)),  # boot badge
                ((43.4, -7.3, -37.5), (70.4, -4.0, -28.1)),  # script name
            ]},
        },
        "role": role_akord,
        "paint": (240, 240, 236),
    },
    "kamri12": {
        "title": "The early-2010s Japanese family saloon in sport trim (store 17767054086), with its interior",
        "wheelbaseM": 2.775,
        "dropGroups": set(),
        # The wheels (the front-left becomes wheelPieces) and their brake
        # calipers, fixed to the hub (they would spin as wheel pieces); the
        # invisible kit parts (airbags, a second steering wheel, SS); the
        # horns behind the bumper; the shark-fin aerial (175: 5,081
        # triangles in a part 8 cm long); and the badges (150 is nothing but
        # the maker's emblem front and back, the model name and the trim
        # badge: six islands, 1,292 faces).
        "dropParts": {3, 4, 5, 6, 7, 20, 21, 22, 23, 24, 37, 38, 39, 40, 41, 54, 55, 56, 57, 58,
                      79, 80, 81, 82, 129, 178, 89, 90, 175, 150},
        "dropTextures": set(),
        "tyres": [38, 21, 4, 55],
        "wheelParts": {38: "Tyre", 41: "Rim", 37: "Rim_Hub", 40: "Rim_Disc"},
        # The tyre's texture carries the maker's lettering on the sidewall:
        # plain rubber.
        "wheelLook": {38: ((28, 28, 30), "Rubber")},
        "frontPart": 176,  # the daytime lamps
        "cuts": {
            # The emblem's backing in the grille: cut, it left a black oval
            # (the owner's "black hole" on the Kamri, 2026-09-27), so it stays
            # as a piece of its own in the body colour, a plain debadged spot.
            156: {"source": "trim_source.obj", "split": [
                {"role": "Body", "paint": True, "boxes": [((-0.85, -1.65, -24.3), (0.85, -0.55, -23.95))]},
            ]},
            # The textured trim's islands at the back corners are the tail
            # lamps, the four at the front corners the fog lamps.
            145: {"source": "lamps_source.obj", "split": [
                {"role": "TailLamps", "boxes": [((-8.5, 1.7, 21.2), (-3.4, 3.8, 23.3)), ((3.4, 1.7, 21.2), (8.5, 3.8, 23.3))]},
                {"role": "FogLamps", "boxes": [((-8.3, -3.8, -23.3), (-6.9, -2.4, -22.5)), ((6.9, -3.8, -23.3), (8.3, -2.4, -22.5))]},
            ]},
            # The maker's emblem in the middle of the airbag, in the wheel's
            # texture (u 0.425-0.473, v 0.475-0.537): a plain spot of the pad.
            179: {"source": "steering_source.obj", "uvFlatten": [((0.425, 0.475, 0.473, 0.537), (0.416, 0.507))]},
        },
        "role": role_kamri12,
        "paint": (240, 240, 236),
    },
    "kruzer300": {
        "title": "The 2020s Japanese full-size 4x4 (store 116150803764919), with its interior",
        "wheelbaseM": 2.85,
        # The kit's colliders, seat and lamp markers and the invisible
        # interior lights and airbags.
        "dropGroups": {"InteriorLights", "Airbags"},
        # The wheels (the front-left becomes wheelPieces) and their fixed
        # brakes; the maker's emblem on the grille (138), the tailgate (120)
        # and the airbag (103); the model name across the tailgate (123); the
        # trim badge on the side (133); the wheel-centre emblems (248, 255,
        # 262, 269); the gauge display (219) and an ambient strip (216, 217).
        "dropParts": {245, 246, 247, 248, 249, 250, 252, 253, 254, 255, 256, 257, 259, 260, 261, 262, 263, 264,
                      266, 267, 268, 269, 270, 271, 138, 120, 103, 123, 133, 219, 216, 217},
        "dropTextures": set(),
        "tyres": [249, 256, 263, 270],
        "wheelParts": {249: "Tyre", 247: "Rim", 245: "Rim_Nuts"},
        # The tyre's texture carries the maker's name on the sidewall.
        "wheelLook": {249: ((28, 28, 30), "Rubber")},
        "frontPart": 186,  # a headlamp
        "cuts": {
            # The black oval the grille emblem sat on: with the emblem gone it
            # read as a hole (the owner's "black hole" on the Kamri), so its
            # two islands are split out of the textured grille plastic and
            # painted body colour, a plain debadged spot.
            178: {"source": "grille_source.obj", "split": [
                {"role": "Body", "paint": True, "boxes": [((-0.95, 1.0, -24.45), (0.95, 2.4, -23.95))]},
            ]},
        },
        "role": role_kruzer300,
        "paint": (240, 240, 236),
    },
    "kruzer100": {
        "title": "The late-90s Japanese full-size 4x4 (store 12753900235), leather interior",
        "wheelbaseM": 2.85,
        "dropGroups": set(),
        # The plate (99); the wheels (one becomes wheelPieces); the fixed
        # brake parts behind them, which would spin as wheel pieces (64, 67,
        # 69, 70).
        "dropParts": {99, 65, 66, 68, 71, 64, 67, 69, 70},
        "dropTextures": set(),
        "tyres": [65, 66, 68, 71],
        "frontPart": 104,  # the front bumper
        "wheelParts": {65: "Tyre"},
        "role": role_kruzer100,
        "paint": (40, 52, 60),
    },
    "kabris": {
        "title": "The early-2010s full-size police saloon (store 120976833845234), with its interior",
        "wheelbaseM": 3.007,
        "dropGroups": {"InteriorLights", "Hubcap"},
        # The kit's invisible tail-light shapes and blinkers, needles' glow,
        # wheel marker and clutch pedal; the maker's emblem on the steering
        # wheel's hub (28); the wheels (the front-left becomes wheelPieces).
        "dropParts": {28, 8, 30, 59, 66, 75, 76, 88, 90, 92, 93, 94, 107, 108, 111, 117, 118,
                      159, 160, 164, 166, 167, 171, 177, 178, 179, 182, 183, 184},
        "dropTextures": set(),
        "tyres": [167, 182, 160, 178],
        "wheelParts": {167: "Tyre", 166: "Tyre_2", 171: "Rim"},
        # The model leaves its tyres the default grey, which the showroom's
        # lamps turn white (2026-12-23): black rubber, as the others'.
        "wheelLook": {167: ((25, 25, 25), "Rubber"), 166: ((25, 25, 25), "Rubber")},
        "frontPart": 54,  # the grille
        "cuts": {
            # The black strip across the boot lid carries the maker's bowtie
            # (two islands) over it and the model name (seven letters) under
            # its left end; the grille and its surround each carry a raised
            # bowtie in the middle. Found in Play, 2026-12-21.
            3: {"source": "trim_source.obj", "badges": [
                ((-0.1, 0.05, -0.02), (0.1, 0.125, 0.02)),
                ((0.29, -0.125, -0.03), (0.485, -0.09, 0.01)),
            ]},
            54: {"source": "grille_source.obj", "badges": [((-0.095, -0.035, 0.005), (0.095, 0.035, 0.05))]},
            55: {"source": "surround_source.obj", "badges": [((-0.09, -0.045, 0.01), (0.09, 0.02, 0.05))]},
        },
        "role": role_kabris,
        "paint": (240, 240, 236),
    },
    "hailuks": {
        "title": "The mid-2000s Japanese double-cab pickup (store 5867303328), with its interior",
        "wheelbaseM": 3.085,
        "dropGroups": set(),
        # A second copy of the front door's card with no texture (35), the
        # engine under the bonnet (42) and its bay (43); the wheels (the
        # front-left becomes wheelPieces).
        "dropParts": {35, 42, 43, 69, 70, 71, 73, 74, 75, 77, 78, 79, 81, 82, 83},
        "dropTextures": set(),
        "tyres": [81, 75, 78, 71],
        "wheelParts": {81: "Tyre", 83: "Rim", 82: "Rim_Face"},
        "frontPart": 17,  # the headlamps
        "cuts": {
            # Every badge is raised lettering in the one chrome mesh: the
            # maker's emblem on the grille (506 faces), the model name across
            # the front bumper (5 letters), the maker's name on the tailgate's
            # left (7 islands), the model name and the trim badge on its right
            # (7), the model name and engine badge on each front door (14
            # islands a side, found in Play). The emblem's black backing in the grille stays: black on
            # the black grille.
            18: {"source": "chrome_source.obj", "badges": [
                ((-4.76, -1.22, -180.37), (4.6, 5.18, -177.06)),
                ((-8.38, -15.36, -184.92), (8.3, -11.71, -184.35)),
                ((-47.61, 12.73, 184.03), (-36.72, 14.71, 184.86)),
                ((31.75, 10.5, 183.63), (47.53, 16.02, 184.92)),
                # The model name and engine badge on each front door.
                ((-61.2, 3.5, -81.5), (-59.4, 10.0, -64.7)),
                ((59.4, 3.5, -81.5), (61.2, 10.0, -64.7)),
            ]},
        },
        "role": role_hailuks,
        "paint": (236, 236, 232),
    },
    "kamrilux": {
        "title": "The late-2000s family saloon in hajwala luxury trim (store 8781961149), with its interior",
        "wheelbaseM": 2.775,
        "dropGroups": set(),
        # The boot's emblem and model name (91), the grille emblem and its
        # black backing (31, 22), the steering wheel's badged spoke piece
        # (115; the plain wheel under it stays), the maker's logos on the
        # front headrests (116, 117); the wheels (the front-left becomes
        # wheelPieces).
        "dropParts": {91, 31, 22, 115, 116, 117, 185, 186, 188, 189, 191, 192, 194, 195},
        "dropTextures": set(),
        "tyres": [185, 189, 192, 195],
        "wheelParts": {185: "Tyre", 186: "Rim"},
        "frontPart": 31,  # the grille emblem
        "role": role_kamrilux,
        "paint": (152, 194, 219),
    },
    "karolla": {
        "title": "The 1990s compact saloon, drift-built (store 11898899178), with its interior",
        "wheelbaseM": 2.465,
        "dropGroups": {"Skunk 2 Intake", "Compressor side", "Compressor sid", "Exhaust side", "Clamps"},
        # The engine bay under the bonnet (the turbo kit and its branded
        # parts: never seen with the bonnet shut); the boot's maker name
        # (184), the maker's emblem on the steering wheel's hub (249), the
        # seat maker's tags on the seats (33, 36, 38, 41); the plate blanks
        # (153, 171, the spots); the wheels (the front-left becomes
        # wheelPieces).
        "dropParts": {45, 48, 49, 50, 51, 52, 53, 54, 55, 114, 115, 116, 117, 118, 119, 120, 121, 122, 123,
                      124, 126, 127, 128, 129, 130, 131, 132, 133, 134, 135,
                      184, 249, 33, 36, 38, 41, 153, 171,
                      3, 6, 8, 10, 13, 15, 17, 20, 22, 24, 27, 29},
        "dropTextures": set(),
        # The intercooler shows through the bumper's mouth: its branded
        # texture goes, plain alloy.
        "plain": {125: (163, 162, 165)},
        "tyres": [29, 8, 15, 22],
        "wheelParts": {29: "Tyre", 27: "Rim", 24: "Rim_Spokes"},
        # The tyre's texture carries sidewall lettering: plain rubber.
        "wheelLook": {29: ((25, 25, 25), "Rubber")},
        "frontPart": 169,  # the headlamp covers
        "role": role_karolla,
        "paint": (0, 16, 176),
    },
    "ghawwasa": {
        "title": "The 1990s full-size luxury saloon (store 11146456458), with its interior",
        "wheelbaseM": 3.04,
        "dropGroups": {"Subs", "Speakers", "BassParts", "Box of Shells"},
        # The boot's badges (5), the bonnet's star (12), the plates (6, 78,
        # the spots), the invisible kit
        # wheel (91), the remote (63), the boot's load (138-148), the boot
        # lid's and bonnet's undersides and hinge (2, 3, 4, 10: never seen
        # shut); the wheels (the front-left becomes wheelPieces).
        "dropParts": {5, 12, 6, 78, 91, 63, 2, 3, 4, 10,
                      138, 139, 140, 141, 142, 144, 145, 146, 147, 148,
                      50, 51, 53, 54, 56, 57, 59, 60},
        # The horn button's emblem disc (46) made plain dark: the star is
        # in its texture, and without the disc the wheel's hub is a hole.
        "plain": {46: (30, 30, 30)},
        "dropTextures": set(),
        "tyres": [50, 53, 56, 59],
        "wheelParts": {50: "Tyre", 51: "Rim"},
        "frontPart": 122,  # the headlamps
        "role": role_ghawwasa,
        "paint": (17, 17, 17),
    },
    "altema": {
        "title": "The mid-2010s family saloon (store 4055256248), with its interior",
        "wheelbaseM": 2.776,
        "dropGroups": set(),
        # Every invisible mesh (the kit's collision shells and lamp shapes);
        # the boot's maker emblem and model name (283); the remote (290);
        # the wheels (the front-left becomes wheelPieces; its tyres are
        # unions, which the body builder cannot use, so the Batrol's tyre).
        "dropParts": set([54, 57, 93, 94, 95, 96, 97, 98, 99, 115, 116, 117, 118, 119, 120, 121, 122, 123, 124, 125, 126, 127, 128, 129, 130, 131, 132, 133, 134, 135, 136, 137, 138, 139, 140, 141, 142, 143, 144, 145, 146, 147, 148, 149, 151, 152, 153, 154, 155, 156, 157, 158, 159, 160, 161, 162, 163, 164, 165, 166, 167, 168, 169, 170, 171, 172, 173, 174, 175, 176, 177, 178, 179, 180, 181, 182, 183, 184, 185, 186, 187, 188, 189, 190, 191, 192, 193, 194, 195, 196, 197, 198, 199, 200, 201, 202, 203, 204, 205, 206, 207, 208, 209, 210, 219, 220, 221, 222, 223, 225, 235, 242, 243, 244, 245, 246, 247, 249, 254, 255, 256, 265, 266, 297, 304, 311, 318]) | {283, 290, 294, 295, 296, 301, 302, 303, 308, 309, 310, 315, 316, 317},
        "dropTextures": set(),
        "tyres": [305, 298, 312, 319],
        "wheelParts": {301: "Rim", 302: "Rim_Hub", 303: "Rim_Face"},
        # Its rims are a photo (with the maker's logo) on an invisible disc
        # and its tyres unions: these give the wheel's size and place, and
        # the catalog swaps in the Akord's wheel (2026-12-22).
        "batrolTyre": True,
        "frontPart": 6,  # the grille
        "cuts": {
            # The maker's ring emblem and its name band are islands of the
            # grille's chrome (6); the name's letters are islands of the
            # black grille behind it (15).
            6: {"source": "grille_source.obj", "badges": [((-0.1, -0.06, 0.0), (0.1, 0.1, 0.13))]},
            15: {"source": "grilleback_source.obj", "badges": [((-0.1, -0.07, 0.0), (0.1, 0.1, 0.14))]},
        },
        "role": role_altema,
        "paint": (248, 248, 248),
    },
}


def euler_yxz(R):
    """Roblox CFrame:ToEulerAnglesYXZ for a rotation matrix (R = Ry Rx Rz)."""
    rx = math.asin(max(-1.0, min(1.0, -R[1, 2])))
    ry = math.atan2(R[0, 2], R[2, 2])
    rz = math.atan2(R[1, 0], R[1, 1])
    return np.degrees([rx, ry, rz])


def num(x, n=4):
    s = f"{x:.{n}f}".rstrip("0").rstrip(".")
    return "0" if s in ("-0", "") else s


def vec(v, n=4):
    return "{ " + ", ".join(num(float(x), n) for x in v) + " }"


def colour(rgb):
    return f"Color3.fromRGB({rgb[0]}, {rgb[1]}, {rgb[2]})"


def read_obj(path):
    """(points, faces, uvs or None). uvs per point, v down like the cache
    (rbxcache.write_obj writes one texture coordinate per point)."""
    P, F, T = [], [], []
    for line in open(path):
        if line.startswith("v "):
            P.append([float(v) for v in line.split()[1:4]])
        elif line.startswith("vt "):
            u, v = (float(x) for x in line.split()[1:3])
            T.append([u, 1 - v])
        elif line.startswith("f "):
            F.append([int(v.split("/")[0]) - 1 for v in line.split()[1:4]])
    return np.array(P), np.array(F, dtype=np.int64), (np.array(T) if len(T) == len(P) else None)


def cut_faces(folder, cut):
    """The source mesh of a CARS "cuts" entry, split: (points, texture
    coordinates or None, faces to keep, [(role, faces)] for each "split",
    faces before). Badge islands inside a "badges" box and faces textured
    from a "uvBoxes" box of the texture (u, v from the top left) are cut;
    faces textured from a "split" entry's boxes become pieces of their own
    (lamps painted into the same mesh as the grille, the Krown Vik)."""
    P, F, T = read_obj(os.path.join(folder, cut["source"]))
    before_n = len(F)
    # Islands: faces joined through shared positions (store meshes split
    # vertices at seams, so weld by position first).
    _, weld = np.unique(np.round(P, 4), axis=0, return_inverse=True)
    weld = weld.ravel()
    parent = np.arange(weld.max() + 1)

    def find(a):
        while parent[a] != a:
            parent[a] = parent[parent[a]]
            a = parent[a]
        return a

    for a, b, c in weld[F]:
        for x, y in ((a, b), (b, c)):
            rx, ry = find(x), find(y)
            if rx != ry:
                parent[rx] = ry
    island = np.array([find(a) for a in weld[F[:, 0]]])
    gone = np.zeros(len(F), dtype=bool)
    for isl in np.unique(island):
        pts = P[F[island == isl].ravel()]
        lo, hi = pts.min(0), pts.max(0)
        for blo, bhi in cut.get("badges", []):
            if np.all(lo >= np.array(blo)) and np.all(hi <= np.array(bhi)):
                gone |= island == isl

    def in_boxes(boxes):
        m = np.zeros(len(F), dtype=bool)
        if T is not None:
            c = T[F].mean(axis=1)
            for u0, v0, u1, v1 in boxes:
                m |= (c[:, 0] >= u0) & (c[:, 0] <= u1) & (c[:, 1] >= v0) & (c[:, 1] <= v1)
        return m

    gone |= in_boxes(cut.get("uvBoxes", []))
    taken = gone.copy()
    splits = []

    def islands_in(boxes):
        m = np.zeros(len(F), dtype=bool)
        for isl in np.unique(island):
            pts = P[F[island == isl].ravel()]
            lo, hi = pts.min(0), pts.max(0)
            for blo, bhi in boxes:
                if np.all(lo >= np.array(blo)) and np.all(hi <= np.array(bhi)):
                    m |= island == isl
        return m

    for sp in cut.get("split", []):
        # A split takes the faces textured from its uvBoxes, or the whole
        # islands inside its mesh-space boxes (lamps that are islands of a
        # trim mesh, the Sonatta's tail lamps).
        m = (in_boxes(sp.get("uvBoxes", [])) | islands_in(sp.get("boxes", []))) & ~taken
        taken |= m
        splits.append((sp["role"], F[m], sp.get("paint", False)))
    # A badge painted in the middle of a surface that must stay (the logo on
    # an airbag): those faces all sample one plain spot of the texture
    # instead, so the surface keeps its colour and loses the badge.
    flat = np.full((len(F), 2), np.nan)
    for box, uv in cut.get("uvFlatten", []):
        flat[in_boxes([box])] = uv
    keep = ~taken
    return P, T, F[keep], splits, before_n, flat[keep]


def make_piece(name, P, T, F, p, B, origin, mps, flat=None):
    """A generated piece from store mesh faces, in car space. flat: per face,
    a texture point every corner of that face samples instead (NaN: keep)."""
    import meshkit

    # Mesh space to world (the part's CFrame, mesh scaled to its Size) to car space.
    scale = np.array(p["s"], dtype=float) / np.array(p["ms"], dtype=float)
    Rw = np.array(p["cf"][3:], dtype=float).reshape(3, 3)
    world = (P * scale) @ Rw.T + np.array(p["cf"][:3], dtype=float)
    car = (world - origin) @ B * mps
    used = np.unique(F)
    remap = -np.ones(len(car), dtype=np.int64)
    remap[used] = np.arange(len(used))
    car, F = car[used], remap[F]
    uvs = T[used] if T is not None else np.zeros((1, 2))
    # Smooth normals, area weighted, shared across split seams.
    fn = np.cross(car[F[:, 1]] - car[F[:, 0]], car[F[:, 2]] - car[F[:, 0]])
    _, w2 = np.unique(np.round(car, 5), axis=0, return_inverse=True)
    w2 = w2.ravel()
    acc = np.zeros((w2.max() + 1, 3))
    for k in range(3):
        np.add.at(acc, w2[F[:, k]], fn)
    N = acc[w2]
    N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-12)
    lo, hi = car.min(0), car.max(0)
    centre = (lo + hi) / 2
    uv_face = np.stack([F[:, k] for k in range(3)], axis=1) if T is not None else np.zeros((len(F), 3), dtype=np.int64)
    if T is not None and flat is not None and not np.isnan(flat).all():
        points = {}
        for f in np.where(~np.isnan(flat[:, 0]))[0]:
            key = (float(flat[f, 0]), float(flat[f, 1]))
            if key not in points:
                points[key] = len(uvs)
                uvs = np.vstack([uvs, [key]])
            uv_face[f] = points[key]
    tris = np.stack([np.stack([F[:, k], F[:, k], uv_face[:, k]], axis=1) for k in range(3)], axis=1)
    return meshkit.Piece(name, car - centre, N, uvs, tris, hi - lo, centre)


def car_frame(car, by):
    """The car's frame from its wheels (docstring steps 1 and 2).

    Returns B (columns: right, up, back), the origin, metres per model
    stud, the tyre centres, the tyre radius in studs, and the front and
    rear axle groups.
    """
    # Wheel centres, and the car's axes from them.
    C = np.array([by[i]["cf"][:3] for i in car["tyres"]], dtype=float)
    radius_st = float(np.mean([max(by[i]["s"]) / 2 for i in car["tyres"]]))
    centre = C.mean(axis=0)
    # Pair the tyres into axles along their longest horizontal spread; the
    # axle nearer CARS[...]["frontPart"] is the front.
    d = (C - centre)[:, [0, 2]]
    along = d @ np.linalg.svd(d)[2][0]
    groups = [C[along > 0], C[along <= 0]]
    nose = np.array(by[car["frontPart"]]["cf"][:3], dtype=float)
    groups.sort(key=lambda g: np.linalg.norm(g.mean(axis=0) - nose))
    front, rear = groups
    fwd = front.mean(axis=0) - rear.mean(axis=0)
    wheelbase_st = float(np.linalg.norm(fwd))
    fwd /= wheelbase_st
    side = front[0] - front[1]
    up = np.cross(side, fwd)
    up /= np.linalg.norm(up)
    if up[1] < 0:
        up = -up
    right = np.cross(fwd, up)
    right /= np.linalg.norm(right)
    fwd = np.cross(up, right)
    # Car space: +X right, +Y up, +Z back (forward is -Z).
    B = np.stack([right, up, -fwd], axis=1)
    mps = car["wheelbaseM"] / wheelbase_st
    origin = centre - up * radius_st
    return B, origin, mps, C, radius_st, front, rear


def build(key):
    car = CARS[key]
    folder = os.path.join(ROOT, "assets", "cars", key)
    parts = json.load(open(os.path.join(folder, "parts.json")))
    by = {p["i"]: p for p in parts}

    B, origin, mps, C, radius_st, front, rear = car_frame(car, by)
    right = B[:, 0]
    track_m = float(np.mean([abs((g[0] - g[1]) @ right) for g in (front, rear)])) * mps

    def place(p):
        R = B.T @ np.array(p["cf"][3:], dtype=float).reshape(3, 3)
        pos = B.T @ (np.array(p["cf"][:3], dtype=float) - origin) * mps
        return R, pos

    spare = car.get("spare")
    if spare:
        pivot = place(by[spare["tyre"]])[1].copy()
        pivot[2] = spare["pivotZ"]

    kept, dropped = [], []
    before = sum(p.get("tris", 0) for p in parts)
    for p in parts:
        gone = p["p"] in car["dropGroups"] or p["i"] in car["dropParts"] or p["c"] != "MeshPart"
        (dropped if gone else kept).append(p)

    lines = []
    names = {}
    tris_after = 0
    lo = np.full(3, np.inf)
    hi = np.full(3, -np.inf)
    generated = []
    for p in kept:
        role, opts = car["role"](p)
        names[role] = names.get(role, 0) + 1
        name = role if names[role] == 1 else f"{role}_{names[role]}"
        R, pos = place(p)
        if p["i"] in car.get("cuts", {}):
            P, T, keep, splits, before_n, flat = cut_faces(folder, car["cuts"][p["i"]])
            parts_out = [(name, keep, opts)]
            for srole, sfaces, spaint in splits:
                names[srole] = names.get(srole, 0) + 1
                sname = srole if names[srole] == 1 else f"{srole}_{names[srole]}"
                # A split marked paint (a badge's backing filling the hole it
                # left, the Kamri SE's) takes the body colour.
                parts_out.append((sname, sfaces, {"paint": True} if spaint else {"castShadow": False}))
            for pname, pfaces, popts in parts_out:
                piece = make_piece(pname, P, T, pfaces, p, B, origin, mps, flat if pfaces is keep else None)
                generated.append(piece)
                lo, hi = np.minimum(lo, piece.offset - piece.size / 2), np.maximum(hi, piece.offset + piece.size / 2)
                tex = f"textureId = {p['tex']}, " if p.get("tex") and p["tex"] not in car["dropTextures"] else ""
                shadow = "castShadow = false, " if popts.get("castShadow") is False else ""
                look = ("paint = true, " if popts.get("paint")
                        else f"{tex}color = {colour(p['col'])}, material = Enum.Material.{p['mat']}, ")
                lines.append(
                    "{ " + f'name = "{pname}", mesh = "{key.capitalize()}/{pname}", {look}'
                    f"{shadow}sizeM = {vec(piece.size)}, offsetM = {vec(piece.offset)}" + " },"
                )
                tris_after += piece.triangles
            print(f"{name}: {before_n:,} faces -> " + ", ".join(f"{n} {len(f):,}" for n, f, _ in parts_out))
            continue
        size = np.array(p["s"], dtype=float) * mps
        if spare and p["i"] in spare["parts"]:
            pos = pivot + (pos - pivot) * spare["scale"] + np.array(spare["shiftM"])
            size = size * spare["scale"]
        if p["i"] in car.get("paintParts", ()):
            opts = {"paint": True}
        corners = np.array([[sx, sy, sz] for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1)]) * size / 2
        w = corners @ R.T + pos
        lo, hi = np.minimum(lo, w.min(0)), np.maximum(hi, w.max(0))
        f = [f'name = "{name}"', f"meshId = {p['mesh']}"]
        tex = p.get("tex")
        if p["i"] in car.get("plain", {}):
            p = dict(p, col=car["plain"][p["i"]])
            tex = None
            opts = {}
        if tex and tex not in car["dropTextures"]:
            f.append(f"textureId = {tex}")
        if opts.get("paint"):
            f.append("paint = true")
        else:
            f.append(f"color = {colour(p['col'])}")
            f.append(f"material = Enum.Material.{p['mat']}")
        if p["tr"] > 0:
            f.append(f"transparency = {num(p['tr'], 2)}")
        if opts.get("castShadow") is False:
            f.append("castShadow = false")
        f.append(f"sizeM = {vec(size)}")
        f.append(f"offsetM = {vec(pos)}")
        rot = euler_yxz(R)
        if np.abs(rot).max() > 1e-3:
            f.append(f"rotationDeg = {vec(rot, 3)}")
        lines.append("{ " + ", ".join(f) + " },")
        tris_after += p.get("tris", 0)

    if generated:
        import meshkit

        meshkit.write_luau(
            os.path.join(ROOT, "src", "shared", "CarMeshes", key.capitalize()),
            "storecar",
            [f"{car['title']}: store meshes with the badges cut out.", "Car space, metres."],
            generated,
        )
        # The same pieces for Studio's 3D Importer: an uploaded mesh id needs no
        # EditableMesh (which a live game only gets with the owner ID verified).
        for piece in generated:
            meshkit.write_obj(os.path.join(folder, piece.name + ".obj"), [piece], offsets=False)

    k = radius_st * mps / BATROL_RADIUS
    wlines = []
    if car.get("wheelParts"):
        # Wheel space: origin at the wheel centre, axle along X, authored as
        # a left wheel (outer face -X), which car space already is for a
        # left wheel.
        hub = np.array(by[car["tyres"][0]]["cf"][:3], dtype=float)
        for i, wname in car["wheelParts"].items():
            p = by[i]
            R = B.T @ np.array(p["cf"][3:], dtype=float).reshape(3, 3)
            if i in car.get("wheelFlip", ()):
                # A wheel face the store model has pointing into the car:
                # turned about the vertical to face out.
                R = np.diag([-1.0, 1.0, -1.0]) @ R
            pos = B.T @ (np.array(p["cf"][:3], dtype=float) - hub) * mps
            f = [f'name = "{wname}"', f"meshId = {p['mesh']}"]
            look = car.get("wheelLook", {}).get(i)
            if look:
                # A wheel piece made plain (its texture carried a badge).
                p = dict(p, col=look[0], mat=look[1], tex=None)
            if p.get("tex") and p["tex"] not in car["dropTextures"]:
                f.append(f"textureId = {p['tex']}")
            f.append(f"color = {colour(p['col'])}")
            f.append(f"material = Enum.Material.{p['mat']}")
            f.append(f"sizeM = {vec(np.array(p['s'], dtype=float) * mps)}")
            f.append(f"offsetM = {vec(pos)}")
            f.append(f"rotationDeg = {vec(euler_yxz(R), 3)}")
            wlines.append("{ " + ", ".join(f) + " },")
            tris_after += 4 * p.get("tris", 0)
        if car.get("batrolTyre"):
            # The store tyre is a union (the body builder takes meshes only):
            # the Batrol's tyre, scaled to this car's.
            w = BATROL_WHEEL[2]
            wlines.append(
                "{ " + f'name = "{w["name"]}", meshId = {w["meshId"]}, color = {colour(w["color"])}, '
                f'material = Enum.Material.{w["material"]}, sizeM = {vec(np.array(w["sizeM"]) * k)}, '
                f'offsetM = {vec(np.array(w["offsetM"]) * k)}, rotationDeg = {{ 0, 90, 0 }}' + " },"
            )
            tris_after += 4 * w["triangles"]
        wheel_width = float(min(by[car["tyres"][0]]["s"])) * mps
    else:
        for w in BATROL_WHEEL:
            wlines.append(
                "{ " + f'name = "{w["name"]}", meshId = {w["meshId"]}, color = {colour(w["color"])}, '
                f'material = Enum.Material.{w["material"]}, sizeM = {vec(np.array(w["sizeM"]) * k)}, '
                f'offsetM = {vec(np.array(w["offsetM"]) * k)}, rotationDeg = {{ 0, 90, 0 }}' + " },"
            )
            tris_after += 4 * w["triangles"]
        wheel_width = BATROL_WHEEL[2]["sizeM"][2] * k

    rig = {
        "wheelbaseM": car["wheelbaseM"],
        "trackWidthM": round(track_m, 4),
        "wheelRadiusM": round(radius_st * mps, 4),
        "wheelWidthM": round(wheel_width, 4),
    }
    out = [
        f"-- GENERATED by tools/carbody/storecar.py {key}: paste into CarCatalog.{key}.",
        f"-- rig: {rig}",
        f"-- body: x {lo[0]:.3f}..{hi[0]:.3f}, y {lo[1]:.3f}..{hi[1]:.3f}, z {lo[2]:.3f}..{hi[2]:.3f} m; {mps:.5f} m per model stud",
        f"-- triangles: {before:,} in the store model, {tris_after:,} here ({len(kept)} parts kept, {len(dropped)} dropped)",
        "pieces = {",
    ]
    out += ["\t" + l for l in lines] + ["},", "wheelPieces = {"] + ["\t" + l for l in wlines] + ["},"]
    with open(os.path.join(folder, "catalog.luau"), "w") as fh:
        fh.write("\n".join(out) + "\n")
    print("\n".join(out[:4]))


def spots(key, indices):
    """Prints store parts' centres in car space (metres, before the car's
    scale) and the facing of their thinnest side: the numbers for
    CarPlateMounts (README.md, "Plates")."""
    car = CARS[key]
    parts = json.load(open(os.path.join(ROOT, "assets", "cars", key, "parts.json")))
    by = {p["i"]: p for p in parts}
    B, origin, mps, *_ = car_frame(car, by)
    for i in indices:
        p = by[i]
        R = B.T @ np.array(p["cf"][3:], dtype=float).reshape(3, 3)
        pos = B.T @ (np.array(p["cf"][:3], dtype=float) - origin) * mps
        size = np.array(p["s"], dtype=float) * mps
        thin = int(np.argmin(size))
        normal = R[:, thin]
        if normal[2] * pos[2] < 0:
            normal = -normal  # point out of the car
        # Positive when the face looks up, its top leaning in toward the car:
        # CarPlateMounts' tiltDeg.
        tilt = math.degrees(math.atan2(normal[1], abs(normal[2])))
        print(f"{key} part {i} {p['n']!r}: posM = {{ {pos[0]:.3f}, {pos[1]:.3f}, {pos[2]:.3f} }}, "
              f"size {size[0]:.3f} x {size[1]:.3f} x {size[2]:.3f} m, "
              f"tiltDeg = {tilt:.1f}")


if __name__ == "__main__":
    if len(sys.argv) > 2 and sys.argv[2] == "--spots":
        spots(sys.argv[1], [int(x) for x in sys.argv[3].split(",")])
    else:
        for key in sys.argv[1:] or list(CARS):
            build(key)

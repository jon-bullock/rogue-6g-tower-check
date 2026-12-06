"""Open the Sionna scene viewer in the browser.

Usage: python view_scene.py san_francisco 10 1.5 [locations.json]
The scene name is "empty" or one of the names in sionna.rt.scene.
The next two numbers are the tower height and the phone height, in meters.
The optional JSON file has "transmitters", "phones", and "observers", each a list of [east, north, height].
An empty list leaves that group out of the page. "caption" is the sentence above the view.
The page draws the same rays the trial uses: the direct path, wall bounces, and the bend around a corner.
"""
import json
import sys
import tempfile
import webbrowser
from pathlib import Path

import numpy as np
import pythreejs as p3s
import sionna.rt as rt
from sionna.rt import PathSolver, PlanarArray, Receiver, Transmitter, load_scene
from link_paths import solver_kwargs
from sionna.rt.preview import Previewer

SCENES = (
    "floor_wall",
    "simple_reflector",
    "double_reflector",
    "triple_reflector",
    "simple_wedge",
    "box",
    "box_one_screen",
    "box_two_screens",
    "box_knife",
    "simple_street_canyon",
    "simple_street_canyon_with_cars",
    "etoile",
    "munich",
    "florence",
    "san_francisco",
)

PHONES = (
    ("UE1", [200.0, 400.0, 1.5]),
    ("UE2", [0.0, -400.0, 1.5]),
    ("UE3", [150.0, -250.0, 1.5]),
    ("UE4", [-100.0, -500.0, 1.5]),
)


def load_named_scene(name):
    if name in ("", "empty"):
        return load_scene()
    if name not in SCENES:
        raise RuntimeError("Unknown Sionna scene: " + name)
    return load_scene(getattr(rt.scene, name))


def as_pairs(values):
    # A lone [east, north] can arrive as a flat list of two numbers.
    if not values:
        return []
    if isinstance(values[0], (int, float)):
        return [values]
    return values


def site_position(xy, fallback_z):
    height = float(xy[2]) if len(xy) > 2 else fallback_z
    return [float(xy[0]), float(xy[1]), height]


def listed(spec, key, fallback):
    if key in spec:
        return as_pairs(spec[key])
    return as_pairs(fallback)


ROLE_COLORS = {
    "Observer": (
        (0.12, 0.47, 0.95),
        (0.05, 0.25, 0.72),
        (0.40, 0.72, 1.00),
        (0.15, 0.62, 0.78),
    ),
    "Legitimate": (
        (0.95, 0.72, 0.08),
        (0.85, 0.48, 0.05),
    ),
    "Rogue off the line": (
        (0.92, 0.27, 0.08),
        (0.78, 0.12, 0.05),
    ),
    "Rogue on the line": (
        (0.75, 0.08, 0.32),
        (0.55, 0.02, 0.22),
    ),
    "Closer rogue": (
        (0.55, 0.12, 0.75),
        (0.38, 0.05, 0.55),
    ),
    "UE": (
        (0.10, 0.62, 0.28),
        (0.20, 0.78, 0.35),
        (0.02, 0.45, 0.32),
        (0.45, 0.82, 0.15),
        (0.00, 0.55, 0.48),
        (0.30, 0.55, 0.12),
    ),
}


def as_names(values, count, fallback):
    if values is None:
        names = []
    elif isinstance(values, str):
        names = [values]
    else:
        names = [str(item) for item in values]
    if len(names) != count:
        return [fallback(index) for index in range(1, count + 1)]
    return names


def role_key(name):
    for key in (
        "Rogue off the line",
        "Rogue on the line",
        "Closer rogue",
        "Legitimate",
        "Observer",
        "UE",
    ):
        if name.startswith(key):
            return key
    return "UE"


def color_for(name, used):
    key = role_key(name)
    palette = ROLE_COLORS[key]
    index = used.get(key, 0)
    used[key] = index + 1
    return palette[index % len(palette)]


def add_one(scene, kind, name, xy, fallback_z, color):
    position = site_position(xy, fallback_z)
    radio = kind(name, position=position, color=color)
    scene.add(radio)
    return name, position, color


def load_spec(spec_path):
    if not spec_path:
        return {}
    with open(spec_path, encoding="utf-8") as handle:
        return json.load(handle)


def add_radios(scene, spec, tower_h, phone_h):
    transmitters = listed(spec, "transmitters", [[0.0, 0.0, tower_h]])
    phones = listed(spec, "phones", [])
    observers = listed(spec, "observers", [])
    tx_names = as_names(spec.get("transmitterNames"), len(transmitters), lambda i: f"tx{i}")
    phone_names = as_names(spec.get("phoneNames"), len(phones), lambda i: f"UE{i}")
    observer_names = as_names(spec.get("observerNames"), len(observers), lambda i: f"Observer {i}")
    devices = []
    used = {}
    for name, xy in zip(tx_names, transmitters):
        color = color_for(name, used)
        devices.append(add_one(scene, Transmitter, name, xy, tower_h, color))
    for name, xy in zip(phone_names, phones):
        color = color_for(name, used)
        devices.append(add_one(scene, Receiver, name, xy, phone_h, color))
    for name, xy in zip(observer_names, observers):
        color = color_for(name, used)
        devices.append(add_one(scene, Receiver, name, xy, 0.0, color))
    return str(spec.get("caption") or ""), devices


def trace_paths(scene, raw=None):
    # Same search the trial uses. An empty radio list has nothing to draw.
    if len(scene.transmitters) == 0 or len(scene.receivers) == 0:
        return None
    return PathSolver(deterministic=True)(scene, **solver_kwargs(raw))


def path_count(paths):
    if paths is None:
        return 0
    return int(np.count_nonzero(np.array(paths.valid)))


def html_color(color):
    return "#%02x%02x%02x" % tuple(int(round(channel * 255)) for channel in color)


def device_note(devices):
    if not devices:
        return ""
    parts = []
    for name, _position, color in devices:
        parts.append(
            "<span style=\"display:inline-block;width:12px;height:12px;"
            "border-radius:50%;background:{bg};margin:0 4px 0 10px;"
            "vertical-align:middle;\"></span>{label}".format(
                bg=html_color(color), label=name
            )
        )
    return "<p>" + "".join(parts) + "</p>\n"


def ray_note(count, caption="", devices=None):
    note = ""
    if caption:
        note += "<p>" + caption + "</p>\n"
    note += device_note(devices or [])
    note += "<p>Gray is the direct path. Blue is a wall bounce. Purple is the bend around a corner.</p>\n"
    if count == 0:
        note += "<p>No ray reached a receiver.</p>\n"
    else:
        note += "<p>" + str(count) + " rays are drawn.</p>\n"
    return note


def show_device_labels(widget, devices):
    # A name sits above each marker. The side legend uses the same color.
    if not devices:
        return
    span = widget._scene_scale()
    width = max(0.12 * span, 16.0)
    height = max(0.035 * span, 5.0)
    lift = max(0.02 * span, 3.0)
    for key in ("Transmitter", "Receiver"):
        widget._legend_labels.pop(key, None)
    for name, position, color in devices:
        texture = p3s.TextTexture(string=name, color=html_color(color), size=64, squareTexture=False)
        material = p3s.SpriteMaterial(map=texture, transparent=True, depthTest=False)
        spot = (float(position[0]), float(position[1]), float(position[2]) + lift)
        sprite = p3s.Sprite(material=material, position=spot, scale=(width, height, 1.0))
        point = np.array(spot, dtype=float)
        widget._add_child(sprite, point, point, persist=False)
        widget._add_legend_items([(name, widget._circular_legend_item(color))])


def main():
    name = sys.argv[1].strip().lower() if len(sys.argv) > 1 else "san_francisco"
    tower_h = float(sys.argv[2]) if len(sys.argv) > 2 else 10.0
    phone_h = float(sys.argv[3]) if len(sys.argv) > 3 else 1.5
    spec_path = sys.argv[4] if len(sys.argv) > 4 else ""
    spec = load_spec(spec_path)
    scene = load_named_scene(name)
    scene.frequency = float(spec.get("fc", 3.5e9))
    scene.tx_array = PlanarArray(num_rows=1, num_cols=1, pattern="iso", polarization="V")
    scene.rx_array = PlanarArray(num_rows=1, num_cols=1, pattern="iso", polarization="V")
    caption = ""
    devices = []
    if any(key in spec for key in ("transmitters", "phones", "observers")):
        caption, devices = add_radios(scene, spec, tower_h, phone_h)
    else:
        used = {}
        color = color_for("Legitimate", used)
        scene.add(Transmitter("Legitimate", position=[0.0, 0.0, tower_h], color=color))
        devices.append(("Legitimate", [0.0, 0.0, tower_h], color))
        for label, position in PHONES:
            phone_color = color_for(label, used)
            scene.add(Receiver(
                label,
                position=[position[0], position[1], phone_h],
                color=phone_color,
            ))
            devices.append((label, [position[0], position[1], phone_h], phone_color))
    widget = Previewer(scene, resolution=(960, 700))
    widget.plot_radio_devices()
    try:
        show_device_labels(widget, devices)
    except Exception as exc:
        print("Labels were not drawn. " + str(exc))
    drawn = 0
    try:
        paths = trace_paths(scene, spec.get("paths"))
        drawn = path_count(paths)
        if paths is not None and drawn > 0:
            widget.plot_paths(paths, line_width=2.0)
    except Exception as exc:
        print("Ray trace was not drawn. " + str(exc))
    widget.center_view()
    page = "<!DOCTYPE html><html><head><meta charset=\"utf-8\"><title>Sionna " + name + "</title></head><body>\n"
    page += ray_note(drawn, caption, devices)
    page += widget._repr_html_()
    page += "\n</body></html>\n"
    out = Path(tempfile.gettempdir()) / ("sionna_view_" + name + ".html")
    out.write_text(page, encoding="utf-8")
    webbrowser.open(out.resolve().as_uri())
    print(out)


if __name__ == "__main__":
    main()

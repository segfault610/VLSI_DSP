# Clean layer-coloured pictures of the finished layouts (dark background, only the useful layers).
#   cd modules/05_rtl_to_gds && klayout -z -r ../../instructor/tools/render_gds.py
import pya
LAYERS = [(65, 20, 0x2e7d32), (66, 20, 0xc62828), (67, 20, 0x5c6bc0), (68, 20, 0x29b6f6),   # diff poly li1 met1
          (69, 20, 0xec407a), (70, 20, 0x66bb6a), (71, 20, 0xffca28), (72, 20, 0xff7043)]   # met2 met3 met4 met5
for d in ("mac", "dsp_unit", "kalman1d"):
    view = pya.LayoutView()
    view.load_layout(f"gds/{d}.gds.gz", True)
    view.set_config("background-color", "#101418"); view.set_config("grid-visible", "false")
    view.set_config("text-visible", "false")
    view.clear_layers()
    for layer, dt, color in LAYERS:
        p = pya.LayerPropertiesNode()
        p.source = f"{layer}/{dt}"; p.fill_color = p.frame_color = color
        p.dither_pattern = 0 if layer < 69 else 5; p.width = 1
        view.insert_layer(view.end_layers(), p)
    view.max_hier(); view.zoom_fit()
    view.save_image(f"gds/{d}.png", 1000, 1000)

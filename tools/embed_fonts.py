"""Writes app/font_data.blood from the subset fonts in tools/fonts."""
import base64, pathlib
root = pathlib.Path(__file__).resolve().parent.parent
out = ["/// The fonts in tools/fonts, cut down to Latin letters. Written by tools/embed_fonts.py.", "namespace leporello.font_data", ""]
for name in ["NotoSans-Regular", "NotoSans-Bold", "NotoSerif-Regular", "NotoSerif-Bold", "Elegant-Regular", "Elegant-Bold", "Modern-Regular", "Modern-Bold", "Handwriting-Regular", "Handwriting-Bold", "Script-Regular"]:
    data = base64.b64encode((root / "tools/fonts" / f"{name}.ttf").read_bytes()).decode()
    const = name.replace("Noto", "").replace("-", "_").upper()
    out.append(f'pub const {const}: str = "{data}"')
(root / "app/font_data.blood").write_text("\n".join(out) + "\n")

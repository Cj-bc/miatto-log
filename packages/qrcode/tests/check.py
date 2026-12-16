"""QR コードの読み取りテスト。

cases.json の各ケースを cases.typ で PNG にし、zxing-cpp で読み取って中身を比べる。
  pip install zxing-cpp pillow
  python3 packages/qrcode/tests/check.py
"""
import json
import pathlib
import subprocess
import sys
import tempfile

import zxingcpp
from PIL import Image

here = pathlib.Path(__file__).resolve().parent
root = here.parents[2]
cases = json.loads((here / "cases.json").read_text())

with tempfile.TemporaryDirectory() as tmp:
    out = pathlib.Path(tmp) / "page-{0p}.png"
    subprocess.run(
        ["typst", "compile", "--root", str(root), "--ppi", "200",
         str(here / "cases.typ"), str(out)],
        check=True,
    )
    pages = sorted(pathlib.Path(tmp).glob("page-*.png"))
    assert len(pages) == len(cases), f"{len(pages)} pages for {len(cases)} cases"
    failed = 0
    for case, png in zip(cases, pages):
        results = zxingcpp.read_barcodes(Image.open(png))
        texts = [r.text for r in results if r.format == zxingcpp.BarcodeFormat.QRCode]
        ok = texts == [case["data"]]
        failed += not ok
        label = f'{case["style"]:6} {json.dumps(case.get("args", {}), ensure_ascii=False)} {case["data"][:40]!r}'
        print(("ok   " if ok else "FAIL ") + label + ("" if ok else f" -> {texts}"))

print(f"{len(cases) - failed}/{len(cases)} passed")
sys.exit(1 if failed else 0)

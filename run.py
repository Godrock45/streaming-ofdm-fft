import pathlib
import subprocess
import sys

import model

root = pathlib.Path(__file__).resolve().parent
build = root / "build"
build.mkdir(exist_ok=True)

stim, gold, scores = [], [], {}
for name, frame in model.frames():
    result = model.fft64(frame)
    stim += [f"{re & 0xFFFF:04x}{im & 0xFFFF:04x}" for re, im in frame]
    gold += [f"{model.bitrev(i) << 32 | (re & 0xFFFF) << 16 | im & 0xFFFF:010x}" for i, (re, im) in enumerate(result)]
    if "PSK" in name or "QAM" in name:
        scores.setdefault(name, []).append(model.sqnr(frame, result))
(build / "stim.hex").write_text("\n".join(stim) + "\n")
(build / "gold.hex").write_text("\n".join(gold) + "\n")

rtl = sorted(str(p) for p in (root / "rtl").glob("*.sv"))
subprocess.run(["iverilog", "-g2012", "-Wall", "-Wno-timescale", "-s", "tb_fft64", "-o", "build/fft64.vvp",
                "tb/tb_fft64.sv", *rtl], cwd=root, check=True)

ok = True
for gap in (0, 30, 70):
    out = subprocess.run(["vvp", "-n", "build/fft64.vvp", f"+TOTAL={len(stim)}", f"+GAP={gap}"],
                         cwd=root, capture_output=True, text=True).stdout
    print("\n".join(line for line in out.splitlines() if line.startswith(("PASS", "FAIL", "mismatch"))))
    ok &= "PASS" in out
for name, values in scores.items():
    print(f"{name:6s} SQNR {min(values):.1f} to {max(values):.1f} dB")
sys.exit(0 if ok else 1)

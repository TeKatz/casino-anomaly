import re
from pathlib import Path

base = Path(__file__).parent
for name in [
    "pool_build_arch.gd",
    "pool_build_pool.gd",
    "pool_build_doors.gd",
    "pool_build_interior.gd",
    "pool_build_lighting.gd",
]:
    path = base / name
    text = path.read_text(encoding="utf-8")
    fixed, count = re.subn(r"\bvar (\w+) :=", r"var \1 =", text)
    path.write_text(fixed, encoding="utf-8")
    print(f"{name}: {count} replacements")

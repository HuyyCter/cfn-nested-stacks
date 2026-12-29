"""Kiem tra docs/parameters.md khop voi templates/*.yaml.
Cach chay (trong repo, venv bat):  python tools/check_params_doc.py
Tu dong kiem: ten, Kieu, Default, NoEcho, Allowed. Phan Y nghia chi in ra de doc bang mat (--meaning).
"""
import re, sys, yaml
sys.stdout.reconfigure(encoding="utf-8")
TPL = "templates"; DOC = "docs/parameters.md"
SHOW_MEANING = "--meaning" in sys.argv
yaml.SafeLoader.add_multi_constructor("!", lambda l, s, n: None)

CIDR = r"^(\d{1,3}\.){3}\d{1,3}/\d{1,2}$"
NAME = r"^[a-zA-Z][a-zA-Z0-9]*$"
ALNUM = r"^[a-zA-Z0-9]+$"

doc, cur = {}, None
for line in open(DOC, encoding="utf-8").read().splitlines():
    m = re.match(r"## \d\. `(\w+)\.yaml`", line)
    if m: cur = m.group(1); doc[cur] = {}; continue
    if line.startswith("## "): cur = None
    if cur and line.startswith("| `"):
        c = [x.strip() for x in line.strip().strip("|").split("|")]
        doc[cur][c[0].strip("`")] = c

def fmt(v): return str(v).lower() if isinstance(v, bool) else str(v)
problems = 0
def bad(t, k, msg):
    global problems; problems += 1; print(f"[LOI] {t}.{k}: {msg}")

for t in sorted(doc):
    params = yaml.load(open(f"{TPL}/{t}.yaml", encoding="utf-8"), Loader=yaml.SafeLoader)["Parameters"]
    if set(params) != set(doc[t]):
        bad(t, "*", f"thieu {set(params)-set(doc[t])} / thua {set(doc[t])-set(params)}")
    for k, p in params.items():
        if k not in doc[t]: continue
        c = doc[t][k]; kieu, dflt, allowed = c[1], c[2].strip("`"), c[3]
        want_type = p["Type"].replace("<", r"\<").replace(">", r"\>")
        if want_type not in kieu: bad(t, k, f"Kieu doc='{kieu}' template='{p['Type']}'")
        want_d = fmt(p["Default"]) if "Default" in p else "—"
        if dflt != want_d: bad(t, k, f"Default doc='{dflt}' template='{want_d}'")
        if bool(p.get("NoEcho")) != ("NoEcho" in kieu): bad(t, k, "NoEcho khong khop")
        for v in p.get("AllowedValues", []):
            if f"`{v}`" not in allowed: bad(t, k, f"Allowed thieu gia tri '{v}'")
        pat = p.get("AllowedPattern")
        if pat:
            ok = {CIDR: "CIDR", NAME: "Tên DB/User", ALNUM: "chữ và số"}.get(pat)
            if (ok and ok not in allowed) or (not ok and pat not in allowed):
                bad(t, k, f"Allowed thieu pattern {pat}")
        lo, hi = p.get("MinLength"), p.get("MaxLength")
        if hi is not None and f"{lo} đến {hi}" not in allowed: bad(t, k, f"Allowed thieu 'dai {lo} den {hi}'")
        lo, hi = p.get("MinValue"), p.get("MaxValue")
        if hi is not None and f"{lo} đến {hi}" not in allowed: bad(t, k, f"Allowed thieu '{lo} den {hi}'")
        if lo is not None and hi is None and f"Từ {lo} trở lên" not in allowed: bad(t, k, f"Allowed thieu 'Tu {lo} tro len'")
        if not any(x in p for x in ("AllowedValues","AllowedPattern","MinLength","MinValue")) and allowed != "—":
            bad(t, k, f"template khong gioi han gi nhung doc ghi '{allowed}'")
        if SHOW_MEANING:
            print(f"\n{t}.{k}\n  TEMPLATE: {p.get('Description','(khong co)')}\n  DOC     : {c[4]}")
print(f"\nDa kiem tra {sum(len(v) for v in doc.values())} parameter. So loi: {problems}")
sys.exit(1 if problems else 0)

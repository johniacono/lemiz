"""Apply the hand-checked corrections in tools/proofread/ to the built data files. Run it after build_site.py
(it can be run again at any time: what is already applied is left alone).

  proofread/en.json       {French sentence: English translation}  replaces the machine translation of that sentence
  proofread/titles.json   {French title: English title}  replaces the machine translation of a livre or chapter title
  proofread/glosses.json  {word: [part of speech, gender, [English senses]]}  an English entry added to the dictionary
                          for a word of the book that had none for that part of speech

Usage: python3 apply_proofread.py [SITE_DIR]      (SITE_DIR defaults to the folder above tools/)
"""
import glob, json, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
site = sys.argv[1] if len(sys.argv) > 1 else os.path.dirname(HERE)
data = os.path.join(site, "data")

def js(obj):
    return json.dumps(obj, ensure_ascii=False, separators=(",", ":"))

# ---- sentence translations
tr = json.load(open(os.path.join(HERE, "proofread", "en.json"), encoding="utf-8"))
changed = files = 0
used = set()
for path in sorted(glob.glob(os.path.join(data, "tome*", "*.js"))):
    src = open(path, encoding="utf-8").read()
    m = re.fullmatch(r'LM_CHAPTER\(("[^"]+"),(.*)\);\n', src, re.S)
    if not m:
        sys.exit(f"unexpected format: {path}")
    d = json.loads(m.group(2))
    n = 0
    for pf, pe in zip(d["fr"], d["en"]):
        if len(pf) != len(pe):
            sys.exit(f"French and English out of step: {path}")
        for i, s in enumerate(pf):
            if s in tr:
                used.add(s)
                if pe[i] != tr[s]:
                    pe[i] = tr[s]; n += 1
    if n:
        with open(path, "w", encoding="utf-8") as f:
            f.write(f"LM_CHAPTER({m.group(1)},{js(d)});\n")
        changed += n; files += 1
print(f"translations: {changed} sentences replaced in {files} chapters; {len(tr) - len(used)} of {len(tr)} corrections match no sentence")

# ---- livre and chapter titles (the table of contents)
tt = json.load(open(os.path.join(HERE, "proofread", "titles.json"), encoding="utf-8"))
path = os.path.join(data, "tomes.js")
src = open(path, encoding="utf-8").read()
m = re.fullmatch(r"window\.LM_TOMES=(.*);\n", src, re.S)
if not m:
    sys.exit("unexpected format: tomes.js")
tomes = json.loads(m.group(1))
n = 0
for t in tomes:
    for lv in t["livres"]:
        for x in [lv] + lv["chapters"]:
            if x["title"] in tt and x.get("titleEn") != tt[x["title"]]:
                x["titleEn"] = tt[x["title"]]; n += 1
if n:
    with open(path, "w", encoding="utf-8") as f:
        f.write("window.LM_TOMES=" + json.dumps(tomes, ensure_ascii=False, indent=1) + ";\n")
print(f"titles: {n} replaced")

# ---- dictionary
gl = json.load(open(os.path.join(HERE, "proofread", "glosses.json"), encoding="utf-8"))
path = os.path.join(data, "dict.js")
src = open(path, encoding="utf-8").read()
m = re.fullmatch(r"window\.LM_DICT=(.*);\n", src, re.S)
if not m:
    sys.exit("unexpected format: dict.js")
D = json.loads(m.group(1))
added = 0
for w, (pos, g, senses) in gl.items():
    ents = D["d"].setdefault(w, [])
    if any(e[0] == "e" and e[1] == pos and not e[4] for e in ents):
        continue  # the word has an English entry of its own for this part of speech (from Wiktionary, or added earlier)
    ents.insert(0, ["e", pos, g, senses, None])  # first: it is the sense the word has in the book
    added += 1
if added:
    with open(path, "w", encoding="utf-8") as f:
        f.write("window.LM_DICT=" + js(D) + ";\n")
print(f"dictionary: {added} English entries added, {len(gl) - added} already there")

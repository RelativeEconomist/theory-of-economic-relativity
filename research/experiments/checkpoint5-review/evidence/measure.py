from pathlib import Path
from collections import defaultdict, Counter
import hashlib
import json
import re

ROOT = Path.cwd()
PROJECTS = {
    "ter": ROOT / "ter/research/experiments/ter-flagship-1",
    "competitor": ROOT / "competitor",
}
BUILDS = ("lean-toolchain", "lakefile.toml", "lake-manifest.json")
BOUNDARY = re.compile(
    r"^(?:@\[[^\n]*?\]\s+)*(?:(?:private|protected|noncomputable|unsafe|local)\s+)*"
    r"(theorem|lemma|def|structure|inductive|abbrev|instance|opaque|"
    r"import|namespace|section|end|variable|universe|open|set_option|omit|include|attribute|#\w+)\b"
)
THEOREM = re.compile(r"^(?:@\[[^\n]*?\]\s+)*(?:theorem|lemma)\s+(\S+)", re.M)
DEFS = {"def", "structure", "inductive", "abbrev", "instance", "opaque"}

def uncomment(text):
    out = []
    i = depth = 0
    while i < len(text):
        if text.startswith("/-", i):
            depth += 1
            i += 2
        elif depth and text.startswith("-/", i):
            depth -= 1
            i += 2
        elif not depth and text.startswith("--", i):
            stop = text.find("\n", i)
            i = len(text) if stop < 0 else stop
        elif not depth and text[i] == '"':
            stop = i + 1
            while stop < len(text):
                if text[stop] == "\\":
                    stop += 2
                elif text[stop] == '"':
                    stop += 1
                    break
                else:
                    stop += 1
            out.append(text[i:stop])
            i = stop
        else:
            if not depth or text[i] == "\n":
                out.append(text[i])
            i += 1
    assert depth == 0
    return "".join(out)

def lean_files(project):
    return sorted(p for p in project.rglob("*.lean") if '.lake' not in p.relative_to(project).parts)

def category(project, file):
    if file.name in ("TERFlagship1.lean", "IndependentArch.lean", "Audit.lean", "AxiomAudit.lean"):
        return "build and audit"
    if project == "ter":
        return "generic interfaces" if file.name == "TER.lean" else "benchmark"
    return {"Allocation": "general single-good allocation", "Schedule": "general event engine",
            "Benchmark": "benchmark"}[file.parent.name]

def collect(project, file):
    raw = file.read_text()
    plain = uncomment(raw)
    lines = plain.splitlines()
    totals = Counter(physical=len(raw.splitlines()))
    latest = "other"
    for line in lines:
        if not line.strip():
            continue
        match = BOUNDARY.match(line)
        if match:
            token = match[1]
            if token in DEFS:
                latest = "defLines"
                totals["definitions"] += 1
            elif token in ("theorem", "lemma"):
                latest = "theoremLines"
                totals["theorems"] += 1
            else:
                latest = "other"
        totals["substantive"] += 1
        totals[latest] += 1
    assert not re.search(r"\b(?:sorry|admit|native_decide|axiom)\b", plain), file
    local_theorems = THEOREM.findall(plain)
    assert len(local_theorems) == totals["theorems"], file
    namespace = re.search(r"^namespace\s+(\S+)", plain, re.M)
    return totals, [namespace[1] + "." + n for n in local_theorems] if namespace else []

summary = {}
for project, directory in PROJECTS.items():
    files = lean_files(directory)
    by_group = defaultdict(Counter)
    details = {}
    named = []
    for file in files:
        totals, names = collect(project, file)
        by_group[category(project, file)] += totals
        details[str(file.relative_to(directory))] = dict(totals)
        named.extend(names)
    all_files = sorted([*files, *(directory / f for f in BUILDS)])
    manifest = "".join(
        f"{hashlib.sha256(file.read_bytes()).hexdigest()}  {file.relative_to(directory)}\n"
        for file in all_files
    )
    (ROOT / f"{project}-sources.sha256").write_text(manifest)
    main = "TERFlagship1" if project == "ter" else "IndependentArch"
    (ROOT / f"{project}-all-audit.lean").write_text(
        f"import {main}\n" + "".join(f"#print axioms {name}\n" for name in named)
    )
    summary[project] = {
        "sourceDigest": hashlib.sha256(manifest.encode()).hexdigest(),
        "files": len(all_files),
        "groups": by_group,
        "details": details,
        "theorem_names": len(named),
    }
(ROOT / "metrics.json").write_text(json.dumps(summary,indent=2,sort_keys=True)+"\n")
for project, result in summary.items():
    print(project, result['files'], result['sourceDigest'], result['theorem_names'])
    for category, counts in result['groups'].items():
        print(f"  {category}: {dict(counts)}")
    for path, counts in result['details'].items():
        print(f"    {path}: {counts}")

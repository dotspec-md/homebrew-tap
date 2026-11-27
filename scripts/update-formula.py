"""Pin the formula to the most recent published dotspec release."""
from pathlib import Path
import re
import subprocess

upstream = "https://github.com/dotspec-md/dotspec.git"
tag = subprocess.check_output([
    "gh", "release", "list", "--repo", "dotspec-md/dotspec", "--exclude-drafts",
    "--limit", "1", "--json", "tagName", "--jq", ".[0].tagName // empty",
], text=True).strip()
if not tag:
    raise SystemExit(0)
if not re.fullmatch(r"v\d+\.\d+\.\d+(?:-[a-z]+\.\d+)?", tag):
    raise SystemExit(f"Unsupported release tag {tag}")
ref = f"refs/tags/{tag}"
lines = subprocess.check_output(["git", "ls-remote", upstream, ref, ref + "^{}"], text=True)
refs = {name: sha for sha, name in (line.split() for line in lines.splitlines())}
revision = refs.get(ref + "^{}") or refs[ref]
formula = Path("Formula/dotspec.rb")
text = re.sub(r"^  (url|version) .*\n", "", formula.read_text(), flags=re.MULTILINE)
stable = f'  url "{upstream}", tag: "{tag}", revision: "{revision}"\n  version "{tag[1:]}"\n'
formula.write_text(text.replace('  license ', stable + '  license ', 1))

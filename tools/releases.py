"""Range 01 publisher v1.0. Run from repository root with Python 3."""
import hashlib, json, os, re, shutil, subprocess, sys, tempfile, zipfile
from pathlib import Path

repo = "Juniorduc44/zombieSurvival"
base = "https://github.com/" + repo
rows = json.loads(Path("builds.json").read_text())
out = Path("dist")
out.mkdir(exist_ok=True)
seen = set()

def run(*args):
    return subprocess.check_output(args)

def package(row):
    v, ref = row["version"], row["commit"]
    assert re.fullmatch(r"v[0-9]+(?:\.[0-9]+){1,2}[a-z]?", v) and v not in seen
    seen.add(v)
    assert re.fullmatch("[a-f0-9]{40}", ref)
    assert ('"' + v[1:] + '"') in run("git","show",ref+":core/version.gd").decode()
    # Raw .glb files do not load without the .godot/imported/ scene cache.
    # Generate it headless and ship it so `bash play.sh` works on a fresh extract.
    engine = os.environ.get("GODOT_BIN") or shutil.which("godot") or shutil.which("godot4")
    imported_dir = Path(".godot/imported")
    if engine:
        run(engine, "--headless", "--path", ".", "--import")
    elif not (imported_dir.is_dir() and any(imported_dir.iterdir())):
        raise RuntimeError("Godot 4.8 not found (set GODOT_BIN); cannot build the import cache")
    stem = "Range01_Godot_" + v
    archive = out / (stem+".zip")
    names = set()
    with zipfile.ZipFile(archive,"w") as z:
        for entry in run("git","ls-tree","-rz",ref).split(b"\0"):
            if not entry:
                continue
            info, path = entry.decode().split("\t",1)
            mode, kind, oid = info.split()
            if not path.startswith(("game/","core/","config/","tests/","docs/",".godot/imported/")) and path not in ("play.sh","project.godot","README.md","CHANGELOG.md"):
                continue
            if path.endswith((".zip",".log",".jsonl",".csv",".part")):
                continue
            if path.endswith(".bin") and not path.startswith("tests/fixtures/"):
                continue
            assert kind=="blob" and mode in ("100755","100644") and ".." not in Path(path).parts
            data=run("git","cat-file","blob",oid)
            if any(p in data.lower() for p in (b"/home/",b"/users/",b"/workspace/",b"c:\\users\\")):
                raise ValueError("Local path in "+path)
            item=zipfile.ZipInfo(stem+"/"+path)
            item.create_system=3
            item.external_attr=int(mode,8)<<16
            z.writestr(item,data,compress_type=zipfile.ZIP_DEFLATED)
            names.add(path)
        if imported_dir.is_dir():
            for path in sorted(p.as_posix() for p in imported_dir.rglob("*") if p.is_file()):
                data = Path(path).read_bytes()
                item = zipfile.ZipInfo(stem + "/" + path)
                item.create_system = 3
                item.external_attr = 0o100644 << 16
                z.writestr(item, data, compress_type=zipfile.ZIP_DEFLATED)
                names.add(path)
    assert {"project.godot","play.sh","game/range.tscn"} <= names
    with zipfile.ZipFile(archive) as z:
        assert z.testzip() is None
    digest=hashlib.sha256(archive.read_bytes()).hexdigest()
    notes=out/(v+".md")
    text=row["notes"]+"\n\n**Try this first** — "+row["try_first"]
    text+="\n\nDownload **"+archive.name+"** under Assets. Extract it, import project.godot in Godot 4.8 Standard and press F5. On Linux you can also run `bash play.sh`.\n"
    for picture in row.get("images",[]):
        path="docs/images/"+picture+".jpg"
        assert path in names
        text+=f"\n![{picture} · Blender preview](https://raw.githubusercontent.com/{repo}/{ref}/{path})\n"
    notes.write_text(text+"\nSHA-256 `"+digest+"`\n")
    print(v, archive.name, digest, flush=True)
    return archive,notes

def publish(row,archive,notes):
    v=row["version"]
    def gh(*args):
        return run("gh","release",*args,"--repo",repo)
    check=subprocess.run(["gh","release","view",v,"--repo",repo],stdout=subprocess.DEVNULL)
    if check.returncode:
        gh("create",v,str(archive),"--target",row["commit"],"--title",v+" · "+row["title"],"--notes-file",str(notes),"--draft")
    with tempfile.TemporaryDirectory() as tmp:
        gh("download",v,"--pattern",archive.name,"--dir",tmp)
        if (Path(tmp)/archive.name).read_bytes()!=archive.read_bytes():
            raise RuntimeError("Existing asset differs. Stopping at "+v)
    if gh("view",v,"--json","isDraft","--jq",".isDraft").strip()==b"true":
        gh("edit",v,"--draft=false","--latest="+("true" if row==rows[-1] else "false"))

# Packaging an experimental version must leave the mainline archives alone.
if "--only" in sys.argv:
    version = sys.argv[sys.argv.index("--only") + 1]
    rows = [row for row in rows if row["version"] == version]
    if len(rows) != 1 or "--publish" in sys.argv:
        raise SystemExit("Use --only VERSION for a single local package.")
    if run("git", "rev-parse", "HEAD").decode().strip() != rows[0]["commit"]:
        raise SystemExit("Run --only in a fresh checkout of the pinned game commit.")
builds=[(r,*package(r)) for r in rows]
if "--publish" in sys.argv:
    for build in builds:
        publish(*build)

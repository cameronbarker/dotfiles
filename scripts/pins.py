"""Generate checksummed Linux externals from GitHub release metadata."""
import json
import pathlib
import sys
import urllib.request


def release(repo):
    name = repo.split("/")[-1]
    if len(sys.argv) > 1:
        return json.loads((pathlib.Path(sys.argv[1]) / f"pb-{name}.json").read_text())
    with urllib.request.urlopen(f"https://api.github.com/repos/{repo}/releases/latest") as response:
        return json.load(response)


versions = {}
for repo, pattern, target in [
    ("neovim/neovim", "nvim-linux-{cpu}.tar.gz", ".local/nvim"),
    ("jdx/mise", "mise-{tag}-linux-{cpu}", ".local/bin/mise"),
    ("walles/moor", "moor-{tag}-linux-{cpu}", ".local/bin/moor"),
    ("ryanoasis/nerd-fonts", "Meslo.zip", ".local/share/fonts/Meslo"),
]:
    data = release(repo)
    for arch in ("amd64", "arm64"):
        cpu = {"neovim/neovim": "x86_64", "jdx/mise": "x64"}.get(repo, arch) if arch == "amd64" else arch
        name = pattern.format(tag=data["tag_name"], cpu=cpu)
        asset = next(item for item in data["assets"] if item["name"] == name)
        algorithm, digest = asset["digest"].split(":")
        if algorithm != "sha256" or len(digest) != 64:
            raise ValueError(name)
        versions.setdefault(arch, {})[target] = {"url": asset["browser_download_url"], "sha256": digest}

extensions = {}
data = release("dlvhdr/gh-dash")
for os in ("linux", "darwin"):
    for arch in versions:
        platform = f"{os}-{arch}"
        asset = next(item for item in data["assets"] if item["name"].endswith("_" + platform))
        extensions[platform] = {"url": asset["browser_download_url"], "sha256": asset["digest"].split(":")[1]}

bootstrap = {}
data = release("twpayne/chezmoi")
for arch in versions:
    asset = next(item for item in data["assets"] if item["name"].endswith(f"_linux_{arch}.tar.gz"))
    bootstrap[arch] = {"url": asset["browser_download_url"], "sha256": asset["digest"].split(":")[1]}

pathlib.Path("home/.chezmoidata/versions.json").write_text(json.dumps({"versions": versions, "ghDash": extensions, "bootstrap": bootstrap}, indent=2) + "\n")

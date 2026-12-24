"""Record one seeded random battle (or one Best of X match) in the Shorts layout, then quit.

    python tools/record_short.py --seed 12345                 # one battle
    python tools/record_short.py --seed 12345 --match 3       # a Best of 3
    python tools/record_short.py --seed 12345 --speed fast    # at the TAB speed FAST (2x)
    python tools/record_short.py --seed 12345 --out fight.mp4

Godot's Movie Maker renders every frame at a fixed 60 fps, sound included, so nothing is dropped
however slow the machine is. It needs a real window: headless draws nothing.

With ffmpeg on PATH (or --ffmpeg PATH) the frames are saved losslessly as PNGs plus a WAV and turned
into a 1080x1920 mp4: each game pixel is blown up 8x with nearest neighbour, then scaled down to
1080x1920 with area averaging, so the pixels stay sharp and even. Without ffmpeg you get Godot's
MJPEG .avi instead, to convert yourself.

Godot is found as in CLAUDE.md: --godot, then `godot` on PATH, then the editor's executable_path
in .godot/editor/project_metadata.cfg.
"""
import argparse
import os
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GAME_W, GAME_H = 256, 455  # SHORTS_H in base.gd


def find_godot(given):
    if given:
        return given
    for name in ("godot", "godot4"):
        found = shutil.which(name)
        if found:
            return found
    cfg = os.path.join(ROOT, ".godot", "editor", "project_metadata.cfg")
    if os.path.exists(cfg):
        m = re.search(r'executable_path="([^"]+)"', open(cfg, encoding="utf-8").read())
        if m:
            exe = m.group(1)
            console = exe.replace(".exe", "_console.exe")
            return console if os.path.exists(console) else exe
    sys.exit("Godot not found: pass --godot PATH")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--seed", type=int, required=True, help="the battle (or match) seed: G shows it in the game")
    ap.add_argument("--match", type=int, choices=(3, 5, 7), help="record a Best of X match instead of one battle")
    ap.add_argument("--speed", choices=("speed", "slow", "fast"), default="speed", help="the TAB game speed")
    ap.add_argument("--out", help="output file (default: shorts/seed_N.mp4, or .avi without ffmpeg)")
    ap.add_argument("--godot", help="the Godot executable")
    ap.add_argument("--ffmpeg", help="the ffmpeg executable (default: ffmpeg on PATH)")
    a = ap.parse_args()

    godot = find_godot(a.godot)
    ffmpeg = a.ffmpeg or shutil.which("ffmpeg")
    name = "seed_%d%s" % (a.seed, "_bo%d" % a.match if a.match else "")
    out = os.path.abspath(a.out or os.path.join(ROOT, "shorts", name + (".mp4" if ffmpeg else ".avi")))
    os.makedirs(os.path.dirname(out), exist_ok=True)

    game_args = ["--shorts", "--random", "--seed", str(a.seed), "--once", "--speed", a.speed]
    if a.match:
        game_args += ["--match", str(a.match)]

    tmp = tempfile.mkdtemp(prefix="short_") if ffmpeg else None
    movie = os.path.join(tmp, "frame.png") if ffmpeg else out
    cmd = [godot, "--path", ROOT, "--write-movie", movie, "--fixed-fps", "60", "--"] + game_args
    print("recording:", " ".join(cmd))
    subprocess.run(cmd, check=True)
    if not ffmpeg:
        print("no ffmpeg found: left the raw recording at", out)
        return

    # frame00000000.png ... plus frame.wav; Godot may save the frames at window size, so first
    # bring them back to one pixel per game pixel
    vf = ("scale=%d:%d:flags=neighbor,scale=%d:%d:flags=neighbor,scale=1080:1920:flags=area,setsar=1"
          % (GAME_W, GAME_H, GAME_W * 8, GAME_H * 8))
    cmd = [ffmpeg, "-y", "-framerate", "60", "-i", os.path.join(tmp, "frame%08d.png"),
           "-i", os.path.join(tmp, "frame.wav"), "-vf", vf, "-c:v", "libx264", "-crf", "16",
           "-preset", "slow", "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "192k", "-shortest", out]
    print("converting:", " ".join(cmd))
    subprocess.run(cmd, check=True)
    shutil.rmtree(tmp, ignore_errors=True)
    print("wrote", out)


if __name__ == "__main__":
    main()

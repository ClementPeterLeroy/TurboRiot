"""Build-time conversion only. Runtime uses Godot's native Theora decoder."""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[1]


def probe(binary, path):
    return json.loads(subprocess.check_output(
        [binary, "-v", "error", "-count_packets", "-count_frames", "-show_streams", "-show_format", "-of", "json", str(path)],
        text=True, encoding="utf-8"))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ffmpeg", default="ffmpeg")
    parser.add_argument("--ffprobe", default="ffprobe")
    args = parser.parse_args()
    source = ROOT / "resources/px/intro_turbo_riot.mp4"
    output = source.with_suffix(".ogv")
    candidate = ROOT / ".godot/v075_startup/intro_candidate.ogv"
    candidate.parent.mkdir(parents=True, exist_ok=True)
    before = probe(args.ffprobe, source)
    command = [args.ffmpeg, "-hide_banner", "-y", "-i", str(source), "-map", "0:v:0", "-map", "0:a?",
               "-c:v", "libtheora", "-q:v", "8", "-pix_fmt", "yuv420p", "-fps_mode", "passthrough",
               "-c:a", "libvorbis", "-q:a", "6", str(candidate)]
    subprocess.run(command, check=True)
    after = probe(args.ffprobe, candidate)
    src_video = next(s for s in before["streams"] if s["codec_type"] == "video")
    video = next(s for s in after["streams"] if s["codec_type"] == "video")
    for field in ["width", "height", "avg_frame_rate", "nb_read_packets", "nb_read_frames"]:
        if video[field] != src_video[field]:
            raise RuntimeError(f"Conversion changed {field}: {src_video[field]} -> {video[field]}")
    src_audio = [s for s in before["streams"] if s["codec_type"] == "audio"]
    audio = [s for s in after["streams"] if s["codec_type"] == "audio"]
    if len(src_audio) != len(audio):
        raise RuntimeError("Conversion lost an audio track")
    for src, dst in zip(src_audio, audio):
        for field in ["sample_rate", "channels"]:
            if src[field] != dst[field]:
                raise RuntimeError(f"Conversion changed audio {field}")
    duration = float(after["format"]["duration"])
    if abs(duration-float(before["format"]["duration"])) > 0.05:
        raise RuntimeError("Converted duration differs by more than codec padding")
    candidate.replace(output)
    metadata = {"source": "res://resources/px/intro_turbo_riot.mp4", "runtime": "res://resources/px/intro_turbo_riot.ogv",
                "duration_seconds": duration, "width": video["width"], "height": video["height"],
                "frame_rate": video["avg_frame_rate"], "frames": int(video["nb_read_packets"]),
                "has_audio": bool(audio), "source_sha256": hashlib.sha256(source.read_bytes()).hexdigest(),
                "runtime_sha256": hashlib.sha256(output.read_bytes()).hexdigest()}
    source.with_suffix(".json").write_text(json.dumps(metadata, indent=2)+"\n", encoding="utf-8")
    report = {"metadata": metadata, "command": command, "source_probe": before, "runtime_probe": after}
    (ROOT/"artifacts/v075_startup_conversion.json").write_text(json.dumps(report, indent=2)+"\n", encoding="utf-8")
    print(json.dumps(metadata, indent=2))


if __name__ == "__main__":
    main()

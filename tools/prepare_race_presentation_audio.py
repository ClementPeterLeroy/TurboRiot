"""Prepare the supplied confirmation recording for native Godot WAV import.

Leaves the countdown, fanfare and all supplied source recordings unchanged.
"""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess
import wave

ROOT = Path(__file__).resolve().parents[1]

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--ffmpeg', default='ffmpeg')
    args = parser.parse_args()
    source = ROOT / 'resources/sfx/reserve/Race_Selection_Validation.wav'
    target = ROOT / 'resources/audio/race_selection_validation.wav'
    # Source is 96 kHz stereo 24-bit WAVE_FORMAT_EXTENSIBLE PCM. Decode to
    # interleaved signed 16-bit PCM and write a standard fmt-16 WAV header.
    command = [args.ffmpeg, '-v', 'error', '-i', str(source), '-f', 's16le',
               '-acodec', 'pcm_s16le', '-ar', '96000', '-ac', '2', 'pipe:1']
    pcm = subprocess.check_output(command)
    with wave.open(str(target), 'wb') as output:
        output.setnchannels(2)
        output.setsampwidth(2)
        output.setframerate(96000)
        output.writeframes(pcm)
    report = {'source': source.relative_to(ROOT).as_posix(),
              'runtime': target.relative_to(ROOT).as_posix(), 'sample_rate': 96000,
              'channels': 2, 'runtime_bits': 16, 'frames': len(pcm)//4,
              'duration': len(pcm)/4/96000,
              'source_sha256': hashlib.sha256(source.read_bytes()).hexdigest(),
              'runtime_sha256': hashlib.sha256(target.read_bytes()).hexdigest()}
    (ROOT/'artifacts/v075_race_confirmation_conversion.json').write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps(report,indent=2))

if __name__ == '__main__':
    main()

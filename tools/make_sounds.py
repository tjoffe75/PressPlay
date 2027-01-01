"""Makes the sounds in PressPlay/Media: soft.mp3 and clear.mp3, for when a proc comes.

Usage: python tools/make_sounds.py   Only on Windows, which turns them into mp3. Needs nothing else.
"""
import array
import math
import pathlib
import subprocess
import tempfile
import wave

OUT = pathlib.Path(__file__).resolve().parent.parent / "PressPlay" / "Media"
RATE = 44100

# name: (length in seconds, loudness, [(start, tone in Hz, strength, how fast it fades)], [(overtone, strength)])
SOUNDS = {
    "soft": (0.60, 0.45, [(0.00, 587.33, 1.0, 9), (0.08, 880.00, 0.8, 8)], [(1, 1.0), (2, 0.12)]),
    "clear": (0.60, 0.75, [(0.00, 783.99, 0.9, 11), (0.09, 1174.66, 1.0, 9), (0.18, 1567.98, 0.8, 8)],
              [(1, 1.0), (2, 0.35), (3, 0.12)]),
}

ENCODE = r"""
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Runtime.WindowsRuntime
$null = [Windows.Storage.StorageFile, Windows.Storage, ContentType=WindowsRuntime]
$null = [Windows.Media.Transcoding.MediaTranscoder, Windows.Media.Transcoding, ContentType=WindowsRuntime]
$null = [Windows.Media.MediaProperties.MediaEncodingProfile, Windows.Media.MediaProperties, ContentType=WindowsRuntime]
$ways = [System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 }
$op = $ways | Where-Object { $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' } | Select-Object -First 1
$act = $ways | Where-Object { $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncActionWithProgress`1' } | Select-Object -First 1
function Wait-Op($o, $type) { $t = $op.MakeGenericMethod($type).Invoke($null, @($o)); $t.Wait(); $t.Result }
$dir = Wait-Op ([Windows.Storage.StorageFolder]::GetFolderFromPathAsync('DIR')) ([Windows.Storage.StorageFolder])
foreach ($name in 'NAMES'.Split(' ')) {
  $from = Wait-Op ($dir.GetFileAsync("$name.wav")) ([Windows.Storage.StorageFile])
  $to = Wait-Op ($dir.CreateFileAsync("$name.mp3")) ([Windows.Storage.StorageFile])
  $mp3 = [Windows.Media.MediaProperties.MediaEncodingProfile]::CreateMp3([Windows.Media.MediaProperties.AudioEncodingQuality]::Low)
  $mp3.Audio.ChannelCount = 1
  $mp3.Audio.Bitrate = 64000
  $tool = New-Object Windows.Media.Transcoding.MediaTranscoder
  $ready = Wait-Op ($tool.PrepareFileTranscodeAsync($from, $to, $mp3)) ([Windows.Media.Transcoding.PrepareTranscodeResult])
  if (-not $ready.CanTranscode) { throw "$name : $($ready.FailureReason)" }
  $act.MakeGenericMethod([double]).Invoke($null, @($ready.TranscodeAsync())).Wait()
}
"""


def tone(length, loud, notes, overtones):
    """Bells: each note begins at once and fades away. The end is faded to nothing, so that it does not click."""
    samples = []
    for i in range(int(length * RATE)):
        t, v = i / RATE, 0.0
        for start, hz, strength, fade in notes:
            if t >= start:
                s = t - start
                wave_ = sum(a * math.sin(2 * math.pi * hz * n * s) * math.exp(-fade * (n - 1) * s) for n, a in overtones)
                v += strength * min(1, s / 0.006) * math.exp(-fade * s) * wave_
        samples.append(v * min(1, (length - t) / 0.08))
    top = max(abs(v) for v in samples)
    return array.array("h", (int(v / top * loud * 32767) for v in samples))


def main():
    with tempfile.TemporaryDirectory() as folder:
        for name, sound in SOUNDS.items():
            with wave.open(str(pathlib.Path(folder, name + ".wav")), "wb") as w:
                w.setnchannels(1)
                w.setsampwidth(2)
                w.setframerate(RATE)
                w.writeframes(tone(*sound).tobytes())
        script = ENCODE.replace("DIR", str(pathlib.Path(folder).resolve())).replace("NAMES", " ".join(SOUNDS))
        subprocess.run(["powershell", "-NoProfile", "-Command", script], check=True, timeout=60)
        for name in SOUNDS:
            data = pathlib.Path(folder, name + ".mp3").read_bytes()
            (OUT / (name + ".mp3")).write_bytes(data)
            print(f"{name}.mp3: {len(data) / 1024:.1f} KB")


if __name__ == "__main__":
    main()

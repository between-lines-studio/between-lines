"""Render the small, loopable procedural music bed used by the main menu."""

from __future__ import annotations

import math
import struct
import wave
from pathlib import Path


SAMPLE_RATE = 22_050
TEMPO = 84
BEAT = 60.0 / TEMPO
BARS = 8
DURATION = BARS * 4 * BEAT
OUTPUT = Path("shared/assets/audio/music/menu_theme.wav")
CLICK_OUTPUT = Path("shared/assets/audio/sfx/ui_click.wav")

CHORDS = [
	(50, 57, 61, 66),  # D major 7
	(55, 62, 66, 71),  # G major 7
	(47, 54, 57, 62),  # B minor 7
	(45, 52, 57, 59),  # A suspended 2
	(50, 57, 61, 66),
	(55, 62, 66, 71),
	(47, 54, 57, 62),
	(50, 57, 61, 66),
]
MELODIES = [
	(74, 78, 81, 78),
	(79, 83, 86, 83),
	(78, 81, 86, 81),
	(76, 81, 83, 81),
	(74, 78, 81, 86),
	(83, 86, 90, 86),
	(78, 81, 86, 81),
	(78, 74, 73, 74),
]


def midi_hz(note: int) -> float:
	return 440.0 * 2.0 ** ((note - 69) / 12.0)


def add_tone(buffers: list[list[float]], start: float, duration: float, note: int, gain: float, kind: str, pan: float = 0.0) -> None:
	start_frame = round(start * SAMPLE_RATE)
	frames = min(round(duration * SAMPLE_RATE), len(buffers[0]) - start_frame)
	frequency = midi_hz(note)
	left_gain = gain * math.sqrt((1.0 - pan) * 0.5)
	right_gain = gain * math.sqrt((1.0 + pan) * 0.5)
	for offset in range(max(0, frames)):
		elapsed = offset / SAMPLE_RATE
		phase = math.tau * frequency * elapsed
		if kind == "pad":
			attack = min(1.0, elapsed / 0.28)
			release = min(1.0, (duration - elapsed) / 0.55)
			envelope = max(0.0, min(attack, release)) * 0.72
			sample = math.sin(phase) + 0.16 * math.sin(phase * 2.0)
		else:
			envelope = math.exp(-5.2 * elapsed) * min(1.0, elapsed / 0.008)
			sample = math.sin(phase) + 0.28 * math.sin(phase * 2.0) + 0.09 * math.sin(phase * 3.0)
		index = start_frame + offset
		value = sample * envelope
		buffers[0][index] += value * left_gain
		buffers[1][index] += value * right_gain


def main() -> None:
	frame_count = round(DURATION * SAMPLE_RATE)
	buffers = [[0.0] * frame_count, [0.0] * frame_count]
	bar_length = BEAT * 4.0

	for bar, chord in enumerate(CHORDS):
		bar_start = bar * bar_length
		for voice, note in enumerate(chord):
			add_tone(buffers, bar_start, bar_length, note, 0.038, "pad", (voice - 1.5) * 0.12)
		for beat_index, note in enumerate(MELODIES[bar]):
			# Leave the last beat of the loop clear so the opening note feels like a new phrase.
			if bar == BARS - 1 and beat_index == 3:
				continue
			add_tone(buffers, bar_start + beat_index * BEAT, 0.48, note, 0.075, "pluck", -0.16 if beat_index % 2 == 0 else 0.16)
		for beat_index, note in ((0, chord[0] - 12), (2, chord[0] - 12)):
			add_tone(buffers, bar_start + beat_index * BEAT, 0.62, note, 0.032, "pad", 0.0)

	peak = max(max(abs(sample) for sample in channel) for channel in buffers)
	scale = 0.68 / peak if peak else 1.0
	OUTPUT.parent.mkdir(parents=True, exist_ok=True)
	with wave.open(str(OUTPUT), "wb") as output:
		output.setnchannels(2)
		output.setsampwidth(2)
		output.setframerate(SAMPLE_RATE)
		frames = bytearray()
		for left, right in zip(buffers[0], buffers[1]):
			frames.extend(struct.pack("<hh", round(max(-1.0, min(1.0, left * scale)) * 32767), round(max(-1.0, min(1.0, right * scale)) * 32767)))
		output.writeframes(frames)
	print(f"Wrote {OUTPUT} ({DURATION:.1f} seconds, {SAMPLE_RATE} Hz stereo).")
	write_click()


def write_click() -> None:
	"""Render a short wooden desk tap with a rounded, descending note."""
	import random

	click_duration = 0.24
	frame_count = round(click_duration * SAMPLE_RATE)
	rng = random.Random(417)
	previous_noise = 0.0
	frames = bytearray()
	for index in range(frame_count):
		elapsed = index / SAMPLE_RATE
		noise = rng.uniform(-1.0, 1.0)
		high_tap = (noise - previous_noise) * 0.045 * math.exp(-115.0 * elapsed)
		previous_noise = noise
		body = 0.28 * math.sin(math.tau * 185.0 * elapsed) * math.exp(-32.0 * elapsed)
		note_frequency = 660.0 * (1.0 - 0.14 * elapsed / click_duration)
		note = 0.24 * math.sin(math.tau * note_frequency * elapsed) * math.exp(-18.0 * elapsed)
		sample = max(-0.9, min(0.9, body + note + high_tap))
		pcm = round(sample * 32767)
		frames.extend(struct.pack("<hh", pcm, pcm))
	CLICK_OUTPUT.parent.mkdir(parents=True, exist_ok=True)
	with wave.open(str(CLICK_OUTPUT), "wb") as output:
		output.setnchannels(2)
		output.setsampwidth(2)
		output.setframerate(SAMPLE_RATE)
		output.writeframes(frames)
	print(f"Wrote {CLICK_OUTPUT} ({click_duration:.2f} seconds, {SAMPLE_RATE} Hz stereo).")


if __name__ == "__main__":
	main()

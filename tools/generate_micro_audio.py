"""
Acoustic Micro-Audio Generator for Tactile UI Click Cues.
Synthesizes crisp, high-end physical clicks and ticks (16-bit PCM WAV).
"""
import os
import wave
import math
import struct
import random

def generate_click(filename, base_freq=1800.0, thud_freq=340.0, duration_ms=18, sample_rate=44100):
    num_samples = int(sample_rate * (duration_ms / 1000.0))
    samples = []
    
    for i in range(num_samples):
        t = i / sample_rate
        # Envelope: ultra-fast attack (1ms), fast exponential decay
        if t < 0.001:
            env = t / 0.001
        else:
            env = math.exp(-(t - 0.001) * 220.0)

        # High snap transient + lower body resonance + noise burst
        snap = math.sin(2.0 * math.pi * base_freq * t)
        thud = math.sin(2.0 * math.pi * thud_freq * t) * 0.65
        noise = (random.random() * 2.0 - 1.0) * math.exp(-t * 600.0) * 0.4

        val = (snap * 0.6 + thud + noise) * env
        # Clamp to [-1.0, 1.0]
        val = max(-1.0, min(1.0, val))
        samples.append(int(val * 32767))

    os.makedirs(os.path.dirname(os.path.abspath(filename)), exist_ok=True)
    with wave.open(filename, 'wb') as wav_file:
        wav_file.setnchannels(1) # mono
        wav_file.setsampwidth(2) # 16-bit
        wav_file.setframerate(sample_rate)
        for s in samples:
            wav_file.writeframes(struct.pack('<h', s))
    print(f"Generated tactile click: {filename} ({duration_ms}ms, {base_freq}Hz)")

def main():
    target_dir = "assets/audio"
    os.makedirs(target_dir, exist_ok=True)
    
    # 3 variations of tactile mechanical clicks (with subtle pitch variance)
    generate_click(f"{target_dir}/click_mechanical_1.wav", base_freq=1920.0, thud_freq=360.0, duration_ms=16)
    generate_click(f"{target_dir}/click_mechanical_2.wav", base_freq=2150.0, thud_freq=380.0, duration_ms=14)
    generate_click(f"{target_dir}/click_mechanical_3.wav", base_freq=1740.0, thud_freq=330.0, duration_ms=18)
    
    # Soft dial tick for kinetic rotation
    generate_click(f"{target_dir}/dial_tick.wav", base_freq=2800.0, thud_freq=450.0, duration_ms=10)
    
    # Punch thud for action impact
    generate_click(f"{target_dir}/punch_thud.wav", base_freq=1100.0, thud_freq=180.0, duration_ms=28)

if __name__ == "__main__":
    main()

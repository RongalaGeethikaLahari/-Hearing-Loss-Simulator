# Hearing-Loss-Simulator
Created a program in MATLAB that can simulate frequency selective hearing loss in various audiograms. This program uses frequency-dependent attenuation of the audio and then shows original and processed spectrograms along with an interactive graphical user interface to compare audio.
# Frequency-selective auditory attenuation simulator

A MATLAB app that shows and plays what audio might sound like when some frequencies are turned down, using an audiogram-style hearing profile. It is a teaching illustration, not a clinical tool.

**Explore the attenuation curve**

This runs the same mapping as `updateProcessing` in the code.

Hearing profile Effect strength: 100%

Plays a browser version of the app’s 4-second synthetic tone mix. Keep the volume low.

180 Hz −3.3 dB

420 Hz −5.5 dB

900 Hz −9.1 dB

1800 Hz −17.6 dB

3200 Hz −27.3 dB

| Frequency | 250 Hz | 500 Hz | 1000 Hz | 2000 Hz | 4000 Hz | 8000 Hz |
| --- | --- | --- | --- | --- | --- | --- |
| Attenuation (dB) | 3.3 | 6.5 | 9.8 | 19.5 | 32.5 | 39.0 |

## What it does

You pick a hearing profile and an effect strength. The app turns the profile into a gain curve, filters the audio in the frequency domain, and shows original and processed spectrograms side by side. You can listen to both.

| Feature | Detail |
| --- | --- |
| Input | Built-in 4 s synthetic tone mix, or any WAV via Load WAV (mono or stereo, any sampling rate) |
| Profiles | Normal, high-frequency loss, low-frequency loss, flat moderate loss, sloping mild-to-severe |
| Strength | Slider from 0% to 150% |
| Outputs | Two spectrograms, gain-vs-frequency plot, info panel (rate, duration, peak, RMS), playback |
| Requirements | MATLAB only; no toolbox calls in the code. Needs a release with the `turbo` colormap (R2020b or later) |

### The five audiogram profiles (dB hearing level)

| Profile | 250 Hz | 500 Hz | 1000 Hz | 2000 Hz | 4000 Hz | 8000 Hz |
| --- | --- | --- | --- | --- | --- | --- |
| Normal hearing | 0 | 0 | 0 | 0 | 0 | 0 |
| High-frequency loss | 5 | 10 | 15 | 30 | 50 | 60 |
| Low-frequency loss | 45 | 35 | 20 | 10 | 5 | 5 |
| Flat moderate loss | 35 | 35 | 40 | 40 | 35 | 40 |
| Sloping mild-to-severe | 10 | 15 | 25 | 40 | 55 | 70 |

## Processing chain

Select a step to see what it does and the code behind it.

1. 1\. Choose a profile
2. 2\. Map loss to attenuation
3. 3\. Build the frequency axis
4. 4\. Interpolate to every bin
5. 5\. Convert to linear gain
6. 6\. Mirror for the full spectrum
7. 7\. Filter
8. 8\. Draw spectrograms

### 1. Choose a profile

The dropdown picks one row of six audiogram thresholds at 250, 500, 1000, 2000, 4000 and 8000 Hz.

```
idx = find(strcmp(profileDrop.Value,profiles(:,1)),1);
hearingLoss = profiles{idx,2};
```

## App layout

The window is a 5×4 grid. Select a region for its role.

Title

Controls

Original spectrogram

Attenuated spectrogram

Attenuation curve

Info panel

Status

Select a region.

## Run it

```
project/
└── auditory_attenuation_simulator_fixed.m
```

1. Open the file in MATLAB.
2. Make the file name and function name agree. The file is `auditory_attenuation_simulator_fixed.m` but the function inside is `auditory_attenuation_simulator`. MATLAB runs by file name, so either call the file name or rename the file as the header comment says.
3. Run it:

```
auditory_attenuation_simulator
```

4. The demo signal loads automatically. Change the profile or slider, or press Load WAV.

## Notes and limits

**Illustrative, not clinical.** The code multiplies each audiogram threshold by 0.65, caps it at 45 dB, then scales by the slider. That is a made-up rule, not a hearing-aid fitting formula, and the app says so in its info panel.

**Strength above 100% is clipped.** At 150% the 70 dB point would reach 67.5 dB, but the final clamp holds attenuation at 55 dB, so the curve flattens.

**Whole-file, zero-phase filtering.** The app takes one FFT of the entire signal, multiplies by a symmetric gain, and inverts. That is simple and exact for the magnitude, but it is not real-time, and sharp gain changes can cause pre-ringing or circular wrap-around on short clips.

**Linear interpolation in Hz.** Gains between the six audiogram points are interpolated on a linear frequency axis, then drawn on a log axis, so the curve looks bent between 2 kHz and 8 kHz.

### Possible next steps

- Add recruitment or compression, since real loss changes loudness growth, not just level.
- Let users type their own six thresholds.
- Use `ValueChangingFcn` for the slider; it currently reprocesses only on release.
- Process in short overlapping frames for real-time use.

Generated from the code in `auditory_attenuation_simulator_fixed.m`.

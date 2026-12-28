# Measurements

Everything here was measured by us in December 2026 unless an entry is linked. SDR is in dB, higher is closer to the real recording. Never compare scores between different sets of songs. A run is a whole run, and the number of runs is given; where it says other programs were open, a quiet PC may be faster.

## On an NVIDIA card, measured

RTX 3090, Ryzen 9 7900X, Windows 11, nothing else in use. Three real songs, 32-bit float stems written to disk. Medians, seconds per song. The Python programs run on PyTorch 2.13 through short scripts of ours, tuned to be as fast as we could make them; the stock tools are listed too. BS-Roformer-SW is a different model, the cleanest one we found to download. The race was run before the last window was made to end with the song. One run per song since then took 3.65, 2.92 and 2.51 s kept running.

| kept running, model already loaded | 3:06 | 2:27 | 2:05 |
|---|---|---|---|
| nobleed `--stay` | **3.58** | **2.84** | **2.43** |
| BS-Roformer-SW, tuned and compiled | 5.06 | 4.03 | 3.51 |
| the same SubRoFormer, authors' code, tuned and compiled | 7.20 | 5.85 | 4.95 |

| started fresh for each song | 3:06 | 2:27 | 2:05 | runs |
|---|---|---|---|---|
| nobleed | **4.35** | **3.62** | **3.20** | 3 |
| BS-Roformer-SW, tuned | 13.33 | 11.12 | 9.93 | 3 |
| the same SubRoFormer, authors' code, tuned | 15.82 | 13.50 | 12.46 | 3 |
| BS-Roformer-SW, as `audio-separator` 0.48 runs it | 26.66 | 21.99 | 19.22 | 1 |
| SubRoFormer, as its authors' command runs it | 45.58 | 37.09 | 32.35 | 1 |

- Kept running: 4 rounds each. The compiled Python programs need 8 to 12 s for their first song even with a saved compilation, about 28 s without; that round is not what the median shows.
- The authors' command puts a window every 0.5 s, three times the work of the 1.5 s used in the other SubRoFormer rows.
- The default rounds inputs, weights and short sums to half precision. On the 3:06 song its stems differ from `--full` by 58 to 65 dB below drums, bass and other, and 47 dB below this song's very quiet vocals. The perceptual checkpoint has not been run on the card.
- 50 MUSDB18 test clips of 7 s, median SDR in dB. The last window now ends with the song; before, it ran into silence, and the authors' code cut the same way lost as much.

| | drums | bass | other | vocals | average |
|---|---|---|---|---|---|
| nobleed on the card | 11.07 | **9.69** | 7.84 | **12.47** | 10.27 |
| before that change, nobleed and the authors' code alike | 10.85 | 8.36 | 7.08 | 12.44 | 9.68 |
| BS-Roformer-SW | **11.67** | 9.58 | **8.07** | 11.78 | **10.28** |

- **These clips flatter SubRoFormer.** What BS-Roformer-SW was trained on is not published. On MVSEP's public test of 100 songs, with entries made by others, it is clearly cleaner: 12.19 dB on average ([entry](https://mvsep.com/quality_checker/entry/8374)) against 10.28 for SubRoFormer base ([entry](https://mvsep.com/quality_checker/entry/11118)).
- Matrix units need an RTX 30 card or newer. RTX 20 and GTX 16 cards should get the full-precision kernels, but only the RTX 3090 has been tested. Older cards are refused.
- The kernels are Blood functions in `gpu/kernels.blood`, `gpu/halves.blood`, `gpu/long.blood` and `gpu/swift.blood`. After changing one, `gpu/make.sh DIR` rewrites `gpu/code.blood`, which is what gets built in.

## BS-Roformer-SW, measured

Guitar and piano, which the model also hears, are added to `other`. `--window SECONDS` sets how much of the song it hears at once: 13.35 by default, as in the model's settings. Windows start half a window apart.

Seconds per song on the same PC, **with other programs open and not raced against Python**:

| | 3:06 | 2:27 | 2:05 | runs |
|---|---|---|---|---|
| card, kept running (`--stay`) | 3.40 | 2.81 | 2.30 | 3, median |
| card, started fresh | 4.22 | | | 3, median |
| card, started fresh, `--full` | 16.48 | | | 1 |
| CPU | | | 65.0 | 1 |

The first run after the program or the driver changes takes 1 to 2 s longer, while the driver compiles the kernels.

**What the speed costs.** By default the card works in half precision and the CPU in 16-bit whole numbers, with sums in full. The bar was: no further from full precision than Python's own fast mode, stem by stem. Distance from Python's full precision in dB below each stem; higher is closer:

| song | on | vocals | drums | bass | other |
|---|---|---|---|---|---|
| 2:05 | card | 55.3 | 69.5 | 69.8 | 62.2 |
| | Python, card, half precision | 54.2 | 67.3 | 66.9 | 59.5 |
| | CPU | 54.9 | 70.2 | 71.4 | 63.8 |
| | Python, CPU, bfloat16 | 32.2 | 48.7 | 48.7 | 39.4 |
| 2:27 | card | 61.7 | 69.5 | 68.8 | 69.1 |
| | Python, card, half precision | 57.2 | 66.9 | 65.5 | 67.7 |
| 3:06 | card | 66.5 | 70.9 | 63.9 | 64.8 |
| | Python, card, half precision | 63.7 | 68.0 | 59.0 | 60.4 |

The CPU's fast mode was compared on the 2:05 song only.

### Several models at once, and careful listening

BS-Roformer-SW, with the vocals averaged from it, [BS-Roformer Leap Xe](https://huggingface.co/pcunwa/BS-Roformer-Leap) (one stem, 90 bands, 16 layers) and SubRoFormer base. Same PC, other programs open, not raced against Python. Seconds per song:

| card | 3:06 | 2:27 | 2:05 | runs |
|---|---|---|---|---|
| all three, kept running | 14.60 | 11.46 | 9.79 | 3, median |
| all three, started fresh | 16.26 | | | 3, median |
| Leap Xe's shape alone, kept running (made-up weights, same work) | 7.62 | | | 3, median |
| **the ensemble of five, kept running** | **19.81** | | | 3, median |
| the ensemble of five, started fresh (whole command) | 24.04 | | | 3, median |
| the ensemble of five on the CPU alone (whole command) | 569 | | | 1 |
| the ensemble of five with `--window 20 --overlap 8 --flips` (whole command) | 284.5 | | | 1 |

- The ensemble took 41 and 51 s before HTDemucs worked beside the card and SubRoFormer ran once for both its stems (2 runs, PC in use). The stems are the same: vocals and drums to the bit, bass and other to 148 dB. On the CPU alone a 14 s clip takes 31 s (1 run, windows of 10 s, card busy with other work).

- The three hold about 2.9 GB of the card's memory. On the CPU, with made-up weights in Leap Xe's shape, they took 103.6 s for a 45 s clip (1 run).
- With `--window 20 --overlap 8 --flips` the 45 s clip took 64 s on the card (1 run).
- A combined run gives what mixing three single runs by hand gives, to 145 dB or better, and its stems add up to the song within -141 dB. The three models' vocals line up to the sample.

**How clean the combined stems are:** MVSEP's Multisong test scored `--ensemble` with `--window 20 --overlap 8 --flips` on 28 December 2026 as ["nobleed ensemble"](https://mvsep.com/quality_checker/entry/11607). SDR in dB: vocals 11.93, drums 14.18, bass 14.76, other 8.91, instrumental 18.24; 12.44 on average, against 12.19 for plain BS-Roformer-SW. That is fifth by the average of the four stems and eighth by bass, which is how the site sorts. The faster plain `--ensemble` is ["nobleed ensemble fast"](https://mvsep.com/quality_checker/entry/11608): vocals 11.92, drums 14.12, bass 14.73, other 8.89, instrumental 18.23; 12.41 on average, 0.03 dB behind and sixth.

Distance from Python in full precision on a 45 s clip on the card, dB below each stem, higher is closer. The second model is a real one for lead vocals (62 bands, 12 layers). "Careful" is SW with `--overlap 4 --flips`, against our own Python version of the same:

| | vocals | drums | bass | other |
|---|---|---|---|---|
| Leap Xe, `--full` | 114.5 | | | 137.5 |
| Leap Xe | 61.2 | | | 84.2 |
| Leap Xe, Python in half precision | 60.1 | | | 83.1 |
| lead vocals, `--full` | 114.8 | | | 138.0 |
| lead vocals | 69.3 | | | 92.6 |
| lead vocals, Python in half precision | 66.1 | | | 89.4 |
| MVSEP's Mega 53 bass model's shape, made-up weights, `--full` | 113.4 | | | 133.0 |
| the same | 63.6 | | | 83.3 |
| the same, Python in half precision | 57.7 | | | 77.5 |
| SW careful, `--full` | 116.2 | 126.5 | 116.2 | 117.6 |
| SW careful | 66.6 | 78.1 | 70.3 | 71.5 |

On the CPU, 14 s with windows of 10 s: Leap Xe's vocals are 62.6 dB from Python's.

### In full precision

How far the stems of `--full` are from the Python version's (PyTorch in full precision on the same card, same windows; see the note on its 22 kHz tone), in dB below each stem; higher is closer:

| song | on | vocals | drums | bass | other |
|---|---|---|---|---|---|
| 2:05 | card | 102.2 | 121.0 | 121.0 | 108.6 |
| 2:05 | CPU | 101.1 | 120.9 | 120.9 | 107.8 |
| 2:05, 20 s windows | card | 102.1 | 123.1 | 116.9 | 105.3 |
| 3:06 | card | 95.0 | 122.3 | 104.9 | 105.5 |
| 2:27 | card | 80.6 | **78.6** | 106.8 | **74.3** |

- **Two stems of the 2:27 song miss the bar of 80.** It comes from a few seconds of its quiet fade-out, where the model tips between drums and other on the last bits of its numbers. Moving every sample of the input by the smallest step a 32-bit float has puts Python's own drums 28 to 33 dB from its 64-bit result on that window; nobleed is 27.7 dB from it. Python on the CPU and on the card agree to 86.9 (drums) and 81.9 dB (other) there.
- On an ordinary 13-second window nobleed is as close to Python's 64-bit result as Python's 32-bit run is: 108 to 127 dB against 111 to 126.
- **Python on the card adds a faint 22 kHz tone**, about 80 dB below full scale. It hands the inverse transform a highest bin with an imaginary part, which a real sound cannot have; the CPU's transform ignores it, the card's does not. The table's reference has that part set to zero. Against the untouched card run the figures are 40 to 68 dB; against untouched Python on the CPU (2:05 song only) 103 to 125.
- Published score of the Python version, entered by someone else: 12.19 dB on average on MVSEP's Multisong test ([entry](https://mvsep.com/quality_checker/entry/8374)). nobleed running SW alone has not been sent in; its ensemble has, see above.

## SubRoFormer, measured

Same 4-thread cloud Xeon, nothing else running.

| one 2-second window | seconds | runs |
|---|---|---|
| nobleed, 8-bit (AVX-512 VNNI build) | 1.55 to 1.65 | 3 |
| nobleed, full (AVX2 build) | 4.83 to 5.14 | 3 |
| PyTorch, authors' code, 32-bit float | 6.57 to 7.08 | 3 |

- Real 3:06 song, windows 1.5 s apart: 223.7 s (1 run). HTDemucs in nobleed on the same song: 55.4 s (1 run).
- Full arithmetic matches PyTorch: the difference is 84 to 87 dB below each stem. 8-bit moved the score by 0.022 dB at most on 2 clips.
- The authors' default is a window every 0.5 s. On 2 clips 1.5 s scored 9.75 dB against 9.80, for a third of the work.
- 50 MUSDB18 test clips of 7 s, median SDR in dB (higher is cleaner), 8-bit, windows 1.5 s apart:

| | drums | bass | other | vocals | average |
|---|---|---|---|---|---|
| HTDemucs | 9.50 | **9.04** | 5.19 | 8.88 | 8.15 |
| SubRoFormer base | **10.84** | 8.34 | **7.00** | **12.43** | **9.65** |
| clips where SubRoFormer is better | 43 | 28 | 43 | 49 | |

- The perceptual checkpoint is a near tie with base on 10 of those clips (8.60 against 8.51).

These numbers are from before the last window was made to end with the song; see the card's table above for what that changed.

**Known weakness:** on 8 of the 50 clips the SubRoFormer bass stem scores below 1 dB (BS-Roformer-SW: 5). On the two checked, 83 and 93% of the bass went into `other`.

### On Windows

Ryzen 9 7900X, 24 threads, SubRoFormer base, nothing else in use, whole run with loading and writing, seconds. The Python programs are tuned (24 threads, bfloat16).

| on the CPU | 30 s clip, median of 3 | 2:05 song, 1 run |
|---|---|---|
| nobleed | **13.1** | **50.9** |
| BS-Roformer-SW | 54.0 | 227.7 |
| the same SubRoFormer, authors' code | 61.4 | 250.7 |

## HTDemucs, measured

30 s generated song, 4-thread shared cloud Xeon at 2.3 GHz, Python Demucs 4.1.0 with the same overlap and no random shift.

| | whole run | runs |
|---|---|---|
| nobleed | 12.7 to 14.2 s | 6 |
| Python Demucs, all CPU instructions (AVX-512) | 16.7 to 18.0 s | 4 |
| Python Demucs, limited to AVX2 like nobleed | 23.7 s | 1 |

**Real song (3:06, commercial release), 2 runs each, interleaved:** nobleed 66.5 and 74.9 s, Python Demucs 96.7 and 108.4 s. Median 1.45 times faster. Peak memory 907 MB against 1,723 MB.

- Stems match Python Demucs: the difference is 92 to 130 dB (118 to 126 on the real song) below each stem.

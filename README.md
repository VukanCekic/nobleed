# nobleed

Give it a song, get the drums, bass, vocals and everything else back as four WAV files. It runs on your own PC, on an NVIDIA card or on the CPU alone.

It is written entirely in [Blood](https://blood-lang.org), GPU kernels included: no Python, no C, no CUDA toolkit. It runs five published models on the same song and blends their results.

## How good, how fast

[MVSEP](https://mvsep.com/quality_checker/multisong_leaderboard) scores stem splitters on the same 100 songs, whose real stems only they have. Average of the four stems (SDR in dB, higher is closer to the real recording), read on 28 December 2026. By that average nobleed is 5th and nobleed fast 6th:

| entry | average | a 3:06 song |
|---|---|---|
| [nobleed](https://mvsep.com/quality_checker/entry/11607) | **12.44** | 4 min 45 s |
| [nobleed fast](https://mvsep.com/quality_checker/entry/11608) | **12.41** | **24 s** |
| [BS-Roformer-SW alone](https://mvsep.com/quality_checker/entry/8374), the best single model in the blend | 12.19 | |
| [Logic Pro 13.0.1](https://mvsep.com/quality_checker/entry/11585) | 12.04 | |
| [FL Studio 26.2.3](https://mvsep.com/quality_checker/entry/11587) | 11.46 | |
| [Ableton Live 12.3 beta](https://mvsep.com/quality_checker/entry/9259) | 10.67 | |
| [Cubase 16 Pro](https://mvsep.com/quality_checker/entry/11086) | 10.07 | |

- MVSEP's own list sorts by bass alone, where nobleed is 8th and nobleed fast 10th.
- Anyone can send an entry in, so the rows named after an app are not those companies' own results.
- Times are start to finish on an RTX 3090 and a Ryzen 9 7900X, with other programs open: the median of 3 runs for fast, 1 run for the other. Without a card, fast took 9 min 29 s (1 run).

Every other number, and how it was measured, is in [docs/measurements.md](docs/measurements.md).

## Get it running

There is no ready-made program to download yet, so you build it once.

### 1. What you need

- **[Blood 0.0.23](https://github.com/anomalyco/blood/releases/tag/v0.0.23)**
- **Clang 16 or newer, with `lld-link`** on Windows. Use the installer from [LLVM's releases](https://github.com/llvm/llvm-project/releases). Put its `bin` folder on `PATH`, or point `BLOOD_CC` at `clang.exe`.
- **On Windows:** Visual Studio Build Tools with the C++ desktop workload and a Windows 10 or 11 SDK.
- **For the card:** an RTX 20, GTX 16 or newer with NVIDIA's ordinary driver.

### 2. Build it

In PowerShell on Windows:

    git clone https://github.com/VukanCekic/nobleed
    cd nobleed
    $env:BLOOD_CPU = "native"
    blood build nobleed.main --release -o nobleed.exe

On Linux:

    BLOOD_CPU=native blood build nobleed.main --release -o nobleed

`native` makes a program for the CPU you build on. Leave it out if the program has to run on other PCs too.

### 3. Get the models

No models are included. Put these five files, 1.5 GB together, into one folder and keep their names:

| file | adds | licence, as stated where it is published |
|---|---|---|
| [BS-Roformer-SW.ckpt](https://huggingface.co/Noshibest/BS-Roformer-SW/resolve/main/BS-Roformer-SW.ckpt) | 75% of the bass, 90% of the drums, 20% of the vocals | this copy is tagged MIT by its uploader; who trained it is not known |
| [bs_leap_xe_voc.ckpt](https://huggingface.co/pcunwa/BS-Roformer-Leap/resolve/main/Xe/bs_leap_xe_voc.ckpt) | 60% of the vocals | none stated |
| [subroformer_base_4stem_1400000_ema.safetensors](https://huggingface.co/archimickey/SubRoformer/resolve/main/checkpoints/subroformer_base_4stem_1400000_ema.safetensors) | 20% of the vocals, 10% of the drums | MIT |
| [d12395a8-e57c48e6.th](https://dl.fbaipublicfiles.com/demucs/hybrid_transformer/d12395a8-e57c48e6.th) | 15% of the bass | "only for scientific purposes", says its author |
| [bs_mega_53stem_bass_mvsep.ckpt](https://huggingface.co/noblebarkrr/BS-Roformer-MVSep-Mega-53-stems/resolve/main/v1/bs_mega_53stem_bass_mvsep.ckpt) | 10% of the bass | none stated; the original is in an MIT repository |

`other` is what drums, bass and vocals leave of the song, so the four stems always add up to it.

### 4. Split a song

nobleed fast:

    ./nobleed --ensemble models/ song.wav out/

nobleed, about 0.03 dB better for 12 times the work:

    ./nobleed --ensemble models/ song.wav out/ --window 20 --overlap 8 --flips

It reads 16, 24 or 32-bit and float WAV, mono or stereo, 8 to 384 kHz, and writes four 32-bit float WAVs.

## One model instead of five

    ./nobleed MODEL song.wav out/

nobleed can tell which kind of model it gets:

- **SubRoFormer**, the `.safetensors` file above. Needs only 415 MB.
- **BS-Roformer** checkpoints with 256 numbers a token, a hop of 512, and either SW's six stems or one stem. One stem is written as `vocals`, whatever it is, and the rest of the song as `other`.
- **HTDemucs**, the original [955717e8-8726e21a.th](https://dl.fbaipublicfiles.com/demucs/hybrid_transformer/955717e8-8726e21a.th). Always on the CPU.

## Options

| option | what it does |
|---|---|
| `--device cpu\|gpu\|auto` | where the work is done. `auto`, the default, takes an NVIDIA card if it can |
| `--stay` | loads the models once, then splits a song for every line `SONG.wav\|OUT_DIR` it reads from its input |
| `--vocals MODEL`, `--bass MODEL`, `--drums MODEL` | also splits with that model and averages its stem in |
| `--share PERCENT` | how much the model named just before counts for in its stem |
| `--window SECONDS` | how much of the song a BS-Roformer hears at once |
| `--overlap N` | every moment is heard in N windows |
| `--flips` | every window is heard three times: as it is, with left and right swapped, and upside down |
| `--small`, `--full` | forces small numbers (8-bit, on the CPU) or full precision. By default it takes what is faster |

The shares in the ensemble follow each model's score on MVSEP's leaderboard and how far the models' stems lie apart on its 100 songs.

## What is not proven

- Only an RTX 3090 has been tested. RTX 20 and GTX 16 cards should work with the full-precision kernels; older ones are refused.
- The card has not been tried on Linux, and nothing has been tried on a Mac.
- The ensemble has not been raced against the same five models in Python. One of them, BS-Roformer-SW, was timed both ways, but not side by side: see [the measurements](docs/measurements.md).

## Working on it

    blood check
    blood test

`blood test --engine vm` needs no Clang and leaves out the tests in `gpu/` and the one in `song_tests.blood`. After changing `gpu/kernels.blood`, `gpu/halves.blood`, `gpu/long.blood` or `gpu/swift.blood`, run `gpu/make.sh SCRATCH_DIR`: it rewrites `gpu/code.blood`, which is what gets built in. `tools/windows/build.sh` builds the Windows program on Linux.

## Credits and licence

The models are other people's work: [SubRoFormer](https://github.com/ArchiMickey/SubRoformer) by ArchiMickey and co-authors, [Demucs](https://github.com/facebookresearch/demucs) by Meta, [BS-Roformer Leap](https://huggingface.co/pcunwa/BS-Roformer-Leap) by pcunwa, the 53-stem model from [ZFTurbo's training code](https://github.com/ZFTurbo/Music-Source-Separation-Training) cut out by noblebarkrr, and BS-Roformer-SW by an unknown trainer. The engine that runs them and the blend are nobleed's.

nobleed is Copyright (C) 2026 Vukan Cekic and free software under the [GNU General Public License, version 3](LICENSE). That covers the code here, not the models, which have their own terms. Notices for the code it follows are in [docs/third-party.md](docs/third-party.md).

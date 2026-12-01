# AutoClipper

> **High-Performance, AI-Powered YouTube & Video to Shorts / Reels / TikTok Pipeline.**  
> Optimized for fast, isolated execution with hardware NVENC 60fps export and smart VRAM management (compatible with any NVIDIA GPU from 4GB VRAM entry-level cards up to modern RTX 30/40 series).

---

## Key Features

* **Flexible Clipping Strategies:**
  * **AI Viral Highlights:** Uses semantic heuristics & hook scoring to extract the most engaging moments from podcasts, gameplays, and streams.
  * **Episodic Slicing by Duration:** Cuts full VODs into consecutive sequential episodes of a target length (e.g. 60s, 90s each), snapping cleanly to natural sentence/speech boundaries without cutting off words mid-sentence.
  * **Episodic Slicing by Count:** Divides any video into an exact number of equal parts (e.g. split a VOD into 5, 10, or up to 100 equal parts).
* **Universal NLE Codec Compatibility:**
  * Option to ingest in **H.264 (Universal NLE)**, **HEVC (H.265)**, or **Native (AV1 / VP9)**.
  * Resolves DaVinci Resolve Free / Premiere Pro AV1 "Media Offline" errors via high-speed hardware NVENC transcoding.
* **Faster-Whisper Transcription:**
  * Supports models from `tiny` (~400 MB VRAM) and `small` (~850 MB VRAM) up to `turbo` (~1.6 GB VRAM) and `large-v3` (~3.5 GB VRAM).
  * Hindi & Devanagari optimization with `Nirmala UI` font and automatic orphan matra fixing (zero dotted circles).
  * Greedy search decoding (`beam_size=1`) and automatic VRAM flushing after transcription.
* **Smart Dynamic Framing:**
  * **Centered Subject (Gaming):** Centers the in-game protagonist without needing face detection.
  * **Split-Screen (Streamer + Game):** Stacks facecam on top and gameplay on bottom for reactions and live streams.
  * **Auto Face Tracking & Custom Horizontal Pan Offset Slider.**
* **Multi-Aspect Ratio Export:**
  * `9:16` (Vertical Shorts / Reels / TikTok)
  * `4:5` (Instagram Feed & Reels — wider framing with higher pixel sharpness)
  * `3:4` (Standard Portrait)
  * `16:9` (Original Landscape / Widescreen)
* **Hardware NVENC 60fps Encoding:**
  * Real-time GPU export with Lanczos resampling, loudness normalization (-14 LUFS), and automatic CPU (`libx264`) fallback if NVENC is unavailable.
* **One-Click Batch Rendering:** Render all detected clips or episodic parts in sequence automatically.
* **Zero C-Drive Bloat:** All virtual environments, Hugging Face models, temporary caches, and renders stay 100% isolated inside the project directory.

---

## GPU VRAM & Hardware Guide

| Whisper Model | VRAM Required | Recommended GPU |
| :--- | :--- | :--- |
| **`tiny` / `base`** | ~400 MB – 500 MB | Any Intel Iris Xe, AMD Radeon iGPU, or budget GPU |
| **`small`** *(Default)* | ~850 MB | NVIDIA GPUs with 4GB+ VRAM (GTX / RTX) |
| **`medium`** | ~1.8 GB – 2.0 GB | NVIDIA RTX 3050 / 3060 (6GB) |
| **`turbo` (large-v3)** | ~1.6 GB – 2.2 GB | NVIDIA RTX 3060, 4060, 4070 |
| **`large-v3`** | ~3.2 GB – 3.8 GB | NVIDIA RTX 3070, 3080, 4080, 4090 (8GB+ VRAM) |

> **Note:** No manual model download is required. The first time you select any Whisper model, AutoClipper automatically downloads it into the local `cache/` folder and reuses it on future runs. If a selected model exceeds your GPU's available VRAM, it automatically falls back to CPU (`int8`) mode.

---

## Quick Start (Windows)

1. **Clone the repository:**
   ```bash
   git clone https://github.com/ashishh-pingale/Auto-Shorts-Clipper.git
   cd Auto-Shorts-Clipper
   ```
2. **Run Step 1 (One-Click Setup):**
   * Double-click **`scripts\1_install_setup.bat`**  
     *(Automatically detects Python, creates an isolated `.venv`, installs CUDA-enabled PyTorch & `requirements.txt`, configures NVIDIA cuBLAS/cuDNN acceleration, and downloads portable FFmpeg if not already installed).*
3. **Run Step 2 (Optional Diagnostic):**
   * Double-click **`scripts\2_test_gpu_nvenc.bat`** to confirm your GPU and hardware NVENC 60fps encoding are operational.
4. **Run Step 3 (Launch the Dashboard):**
   * Double-click **`scripts\3_run_app.bat`** (or **`scripts\run.bat`**)
   * Open your browser at `http://127.0.0.1:7860`
5. **Updating to a New Version:**
   * When AutoClipper notifies you of a new version in the UI, double-click **`scripts\update.bat`** to pull the latest code and update dependencies without touching your `.venv`, cached models, or `outputs/`.

---

## How to Use AutoClipper

### Step 1: Load Source Media & Encoding Presets
1. In the **Source Media & Project Ingestion** panel on the left, paste a **YouTube URL** or enter a **local `.mp4` file path**.
   * *Tip:* If you already downloaded a video previously, select it directly from **Project Media Pool (Cached in temp/)** to skip re-downloading.
2. Select your **Resolution** (`1440p 2K` is recommended for crisp vertical crops).
3. Select your **Video Codec**:
   * Choose **`H.264 (Universal NLE)`** if you plan to edit clips in **DaVinci Resolve Free** or **Adobe Premiere Pro** (automatically transcodes YouTube AV1/VP9 streams via NVENC so they never show "Media Offline").
   * Choose **`Native (AV1 / VP9)`** for the fastest download with no transcoding.
4. Pick a **Speech Recognition Model** matching your GPU VRAM (`small` is the fast default for 4GB+ GPUs). Any newly selected model is downloaded automatically on first use and cached locally in `cache/`.

### Step 2: Configure Slicing Strategy & Analyze
1. In **Slicing Strategy & Detection**, choose how you want the video cut:
   * **AI Viral Highlights:** Automatically detects and scores the best hooks and engaging moments.
   * **Episodic Series (Fixed Duration per Part):** Slices the full video sequentially into parts of your chosen length (`30s` to `180s`), snapping cleanly to natural speech boundaries.
   * **Episodic Series (Fixed Number of Parts):** Splits the entire video evenly into `2` to `100` sequential parts.
2. Set **Duration per Part** or **Total Number of Parts** accordingly.
3. Click **Analyze Media & Detect Clips**.
   * AutoClipper downloads/verifies the media, extracts 16kHz mono audio, transcribes with `faster-whisper` (then immediately flushes VRAM), and populates the **Timeline Clips Pool & Candidate Breakdown** table on the right.

### Step 3: Reframe, Style Subtitles & Export
1. In **Effect Controls: Reframing & Subtitle Studio**:
   * **Aspect Ratio:** Pick `Vertical 9:16` for Shorts/Reels/TikTok, `Portrait 4:5` or `3:4` for wider Instagram posts, or `Horizontal 16:9` to keep widescreen.
   * **Framing Mode:** Pick `Centered Subject (Gaming)` for gameplay, `Split-Screen (Streamer + Game)` for facecam + gameplay, `Auto Face Tracking` for podcasts/talking heads, or `Custom Offset` with the **Horizontal Pan Adjustment** slider (`0%` Left to `100%` Right).
   * **Subtitle Typography & Caption Style:** Choose a font (`Poppins`, `Nirmala UI` for native Hindi/Devanagari + English, `Segoe UI`, `Impact`, or `Arial Black`) and highlight color (`Electric Yellow`, `Neon Green`, or `Clean White`).
2. Select a clip number in **Active Target Clip # to Export** and click **Render Selected Clip (NVENC)**—or click **Batch Render All Clips** to render every detected clip automatically.

### Step 4: Preview & Collect Output Files
* View the finished 60fps render immediately in the **Program Monitor: Rendered Output (NVENC 60 FPS)** tab on the right.
* All exported `.mp4` shorts and clips are saved in the **`outputs/`** folder inside the project directory.
* To terminate all background processes cleanly at any time, run **`scripts\stop_all.bat`**.

---

## Project Architecture

```text
Auto-Shorts-Clipper/
├── scripts/
│   ├── 1_install_setup.bat    # Step 1: All-in-one Python, CUDA & FFmpeg installer
│   ├── 2_test_gpu_nvenc.bat   # Step 2: GPU diagnostic test
│   ├── 3_run_app.bat          # Step 3: Launch Web UI dashboard
│   ├── run.bat                # Direct launch script
│   ├── update.bat             # One-click Git & dependency updater
│   └── stop_all.bat           # Clean task & process killer
├── version.txt                # Current AutoClipper release version
├── core_autoclip/
│   ├── downloader.py          # yt-dlp 1440p/2K/4K ingestion, codec checking & NVENC transcode
│   ├── transcriber.py         # Faster-Whisper CUDA engine with live streaming logs
│   ├── highlight_detector.py  # Viral hook heuristics & Episodic Series Slicer
│   ├── clip_extractor.py      # Stream copy lossless slicing
│   ├── smart_cropper.py       # Centered character, Face Tracking & Facecam Split-Screen
│   ├── subtitle_generator.py  # Animated karaoke ASS captions (Poppins / Nirmala UI)
│   └── renderer.py            # Hardware NVENC 60fps render engine
├── requirements.txt           # Declared project dependencies
├── app.py                     # AutoClipper NLE Studio Web Dashboard
└── README.md                  # Documentation & usage guide
```

---

## Author & Credits

Developed by **[Ashish Pingale](https://github.com/ashishh-pingale)**.

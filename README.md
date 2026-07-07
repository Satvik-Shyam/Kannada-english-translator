<div align="center">

# ಕನ್ನಡ AI Book Summary Platform

### _Transform English Books into Intelligent Kannada Audio Summaries_

[![Flutter](https://img.shields.io/badge/Flutter-3.11-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev/)
[![Python](https://img.shields.io/badge/Python-3.11-3776AB?style=for-the-badge&logo=python&logoColor=white)](https://www.python.org/)
[![FastAPI](https://img.shields.io/badge/FastAPI-0.115-009688?style=for-the-badge&logo=fastapi&logoColor=white)](https://fastapi.tiangolo.com/)
[![DeepSeek](https://img.shields.io/badge/DeepSeek-Chat-4F46E5?style=for-the-badge&logo=openai&logoColor=white)](https://deepseek.com/)
[![Google ML Kit](https://img.shields.io/badge/ML_Kit-OCR-4285F4?style=for-the-badge&logo=google&logoColor=white)](https://developers.google.com/ml-kit)

![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)
![Version](https://img.shields.io/badge/Version-1.0.0-blue?style=for-the-badge)
![Status](https://img.shields.io/badge/Status-Production_Ready-brightgreen?style=for-the-badge)

</div>

## 🌟 **What Is This Platform?**

A full-stack mobile application that ingests English book content (by title, raw text, or physical book cover scan), processes it through a multi-stage **parallelized MapReduce summarization engine**, translates the result into natural conversational **Kannada (ಕನ್ನಡ)**, and generates audio narration — all with **LLM-as-a-Judge** quality evaluation.

> **🎯 Mission**: _Bridge the language gap for Kannada readers by making English book knowledge accessible through native-language audio summaries_

### ✨ **Why This Platform?**

<table>
<tr>
<td width="50%">

**📖 For Kannada Readers**

- Consume English book insights in your native language
- Listen hands-free with audio narration
- Adjustable summary length (3–15 minutes)
- Variable playback speed (0.75x–2x)

</td>
<td width="50%">

**⚡ For Developers**

- Dual-pathway ingestion (title-based or raw text)
- On-device OCR scanner for physical books
- Async quality evaluation pipeline
- MD5-based response caching

</td>
</tr>
</table>

### 🏆 **Key Differentiators**

| Feature | Traditional Summarizers | This Platform |
|---------|----------------------|---------------|
| **Language Output** | English Only | Kannada (ಕನ್ನಡ) + English |
| **Audio Narration** | Text Only | gTTS Kannada MP3 |
| **Document Size** | ~10K chars | Up to 6.3MB / 90+ pages |
| **Processing** | Single-pass | Parallel MapReduce (ThreadPoolExecutor) |
| **Quality Check** | None | LLM-as-a-Judge (5 dimensions) |
| **Input Methods** | Paste text | Title, paste, camera OCR |
| **Caching** | None | MD5-hash response cache |

---

## 🚀 **Core Features**

### 🧠 **Intelligent Summarization Engine**

- **📚 Title-Based Generation**: Send a book title — DeepSeek-Chat generates a summary from training knowledge (~15s, ~$0.005)
- **📄 Raw Text Pipeline**: Paste full book text; supports documents up to **6.3MB / 1.2M words** via strategic sampling and parallel chunking
- **⚡ MapReduce Architecture**: `ThreadPoolExecutor` with `as_completed` — chunks processed in parallel (4–6 workers), then consolidated into a cohesive summary
- **📏 Configurable Length**: 4 modes — Short (3 min), Medium (5 min), Long (10 min), Detailed (15 min)
- **🔁 Automatic Retry**: Failed chunks gracefully degrade (empty string) without blocking the pipeline

### 🎙️ **Kannada Translation & TTS**

- **🈶 Neural Translation**: DeepSeek-Chat translates English summaries to natural conversational Kannada (temperature 0.5)
- **🔊 Audio Synthesis**: Google Text-to-Speech (`gTTS`, `lang="kn"`) generates MP3 files
- **🎛️ Player Controls**: Play/pause, seek ±10s/30s, speed 0.75x–2x, progress slider
- **📲 Dynamic URL Resolution**: Audio URLs auto-resolve for emulator (10.0.2.2) and physical devices (LAN IP)

### 📷 **Camera-Based Book Scanner**

- **🔍 On-Device OCR**: Google ML Kit `TextRecognizer` — no data leaves the device
- **📸 Real-Time Capture**: `CameraController.startImageStream()` processes NV21 frames at ~720p
- **🔄 Frame Deduplication**: Prevents UI flicker by ignoring repeated detections
- **🧪 Emulator Fallback**: "Simulate Scan" button for testing without camera hardware
- **🔒 Privacy-First**: All OCR processing is on-device; only confirmed titles are sent to backend

### 📊 **Quality Evaluation (LLM-as-a-Judge)**

- **🤖 Automated Scoring**: DeepSeek evaluates summaries across 5 dimensions (0–100)
- **📐 Dimensions**: Coverage, Clarity, Coherence, Conciseness, Engagement
- **🎯 Grading Scale**: A (90+), B (80–89), C (70–79), D (60–69), F (<60)
- **⚡ Non-Blocking**: Quality card loads asynchronously while the user reads the summary
- **🛡️ Fallback Logic**: Graceful degradation to conservative defaults on parse failure
- **🎨 Animated UI**: Scores render with `TweenAnimationBuilder` (easeOutCubic curve)

### 🗄️ **Backend Architecture**

- **⚡ FastAPI**: Async endpoints with `run_in_executor` for thread-pool offloading
- **🔌 3 REST Endpoints**: `/generate`, `/generate-from-title`, `/rate-summary`
- **💾 MD5 Caching**: `hashlib.md5(input + ":::" + length)` — identical requests serve from disk
- **🎵 Static Audio Serving**: `/audio` mount serves generated MP3s
- **📝 Pydantic Schemas**: Strict request/response validation

---

## 🏗️ **System Architecture**

### 🎯 **Full Stack Overview**

<table>
<tr>
<th width="25%">📱 **Frontend**</th>
<th width="25%">⚙️ **Backend**</th>
<th width="25%">🤖 **AI Layer**</th>
<th width="25%">🗄️ **Infrastructure**</th>
</tr>
<tr>
<td valign="top">

**Flutter 3.11** - Cross-platform UI
**Riverpod** - State management
**Dio** - HTTP client
**JustAudio** - Audio playback
**Google ML Kit** - On-device OCR
**CachedNetworkImage** - Cover loading
**Google Fonts (Inter)** - Typography

</td>
<td valign="top">

**Python 3.11** - Core language
**FastAPI** - Async web framework
**Uvicorn** - ASGI server
**gTTS** - Text-to-speech
**python-dotenv** - Config
**Pydantic** - Data validation

</td>
<td valign="top">

**DeepSeek-Chat** - Summarization
**DeepSeek-Chat** - Translation
**DeepSeek-Chat** - Quality evaluation
**ThreadPoolExecutor** - Parallel processing
**Strategic Sampling** - Large doc reduction

</td>
<td valign="top">

**Android 5.0+** - Target OS
**File System** - Audio/cache storage
**LAN Networking** - Device ↔ server
**MD5 Hashing** - Cache keys
**JSON** - Data interchange

</td>
</tr>
</table>

### 🔄 **Data Flow Architecture**

<div align="center">

```
                         ┌──────────────────┐
                         │   FLUTTER APP    │
                         │  (Riverpod UI)   │
                         └────────┬─────────┘
                                  │
                    ┌─────────────┼─────────────┐
                    │             │             │
                    ▼             ▼             ▼
             ┌──────────┐ ┌──────────┐ ┌──────────┐
             │Discover  │ │ Library  │ │ Reader   │
             │ Tab      │ │ Tab (OCR)│ │ Tab      │
             └────┬─────┘ └────┬─────┘ └────┬─────┘
                  │            │            │
                  └────────────┼────────────┘
                               │
                               ▼
                    ┌──────────────────┐
                    │   ApiService     │
                    │   (Dio Client)   │
                    └────────┬─────────┘
                             │
                    HTTP POST │ (JSON)
                             ▼
                    ┌──────────────────┐
                    │  FASTAPI SERVER  │
                    │   (routes.py)    │
                    └────────┬─────────┘
                             │
              ┌──────────────┼──────────────┐
              │              │              │
              ▼              ▼              ▼
     ┌────────────┐  ┌────────────┐  ┌────────────┐
     │ /generate  │  │/generate- │  │/rate-      │
     │            │  │from-title │  │summary     │
     └─────┬──────┘  └─────┬──────┘  └─────┬──────┘
           │               │               │
           ▼               ▼               ▼
     ┌─────────────────────────────────────────┐
     │          ORCHESTRATOR                    │
     │  process_book() / process_book_by_title()│
     └──────┬──────────────────────┬────────────┘
            │                      │
            ▼                      ▼
     ┌────────────┐         ┌────────────┐
     │SUMMARIZER  │         │TITLE       │
     │(MapReduce) │         │GENERATOR   │
     └──────┬─────┘         └──────┬──────┘
            │                      │
            └──────────┬───────────┘
                       ▼
              ┌────────────────┐
              │  TRANSLATOR    │
              │(EN → Kannada)  │
              └───────┬────────┘
                      │
                      ▼
              ┌────────────────┐
              │  TTS ENGINE    │
              │ (gTTS → MP3)   │
              └───────┬────────┘
                      │
                      ▼
              ┌────────────────┐
              │  CACHE LAYER   │
              │ (MD5 hashing)  │
              └────────────────┘
```

</div>

---

## 🔄 **How It Works — End-to-End Flow**

<table>
  <tr>
    <td width="60px" align="center"><h3>**1️⃣**</h3></td>
    <td>
      <h3>📖 **Choose Input Method**</h3>
      <ul>
        <li>🖼️ <strong>Discover Tab</strong>: Browse curated book covers, tap to select</li>
        <li>📷 <strong>Library Tab</strong>: Scan physical book cover with camera OCR</li>
        <li>⌨️ <strong>Reader Tab</strong>: Type a book title or paste raw text</li>
        <li>🎯 Select summary length: Short (3min) → Detailed (15min)</li>
      </ul>
    </td>
  </tr>
  <tr>
    <td align="center"><h3>**2️⃣**</h3></td>
    <td>
      <h3>🚀 **API Request**</h3>
      <ul>
        <li>📤 Flutter sends POST via Dio to FastAPI server</li>
        <li>📦 Payload: <code>{title/text, summary_length}</code></li>
        <li>⏱️ Timeout: 60s connect, 600s receive (for large docs)</li>
      </ul>
    </td>
  </tr>
  <tr>
    <td align="center"><h3>**3️⃣**</h3></td>
    <td>
      <h3>🧠 **Summarization Engine**</h3>
      <ul>
        <li><strong>Title path</strong>: Direct DeepSeek call with knowledge lookup</li>
        <li><strong>Text path</strong>: Strategic sampling → Dynamic chunking → Parallel ThreadPoolExecutor → Consolidation pass</li>
        <li>📐 Adapts chunk size and worker count based on total text length</li>
        <li>📏 Brief mode activates for texts >200K chars (2–3 sentence extractions per chunk)</li>
      </ul>
    </td>
  </tr>
  <tr>
    <td align="center"><h3>**4️⃣**</h3></td>
    <td>
      <h3>🈶 **Kannada Translation**</h3>
      <ul>
        <li>📝 English summary → DeepSeek with conversational Kannada prompt</li>
        <li>🌡️ Temperature 0.5 for balanced creativity/accuracy</li>
        <li>📏 Max tokens 1000 for consistent output length</li>
        <li>🔤 Returns only Kannada script text</li>
      </ul>
    </td>
  </tr>
  <tr>
    <td align="center"><h3>**5️⃣**</h3></td>
    <td>
      <h3>🔊 **Audio Generation**</h3>
      <ul>
        <li>🗣️ Kannada text → Google gTTS with <code>lang="kn"</code></li>
        <li>💾 Saved as UUID-named MP3 in <code>audio/</code> directory</li>
        <li>🔗 URL dynamically constructed from request origin</li>
      </ul>
    </td>
  </tr>
  <tr>
    <td align="center"><h3>**6️⃣**</h3></td>
    <td>
      <h3>💾 **Caching**</h3>
      <ul>
        <li>🔑 Cache key: <code>MD5(text + ":::" + length)</code></li>
        <li>📁 Stored as JSON in <code>cache/{hash}.json</code></li>
        <li>⏩ Same input → instant cache hit (skip entire pipeline)</li>
      </ul>
    </td>
  </tr>
  <tr>
    <td align="center"><h3>**7️⃣**</h3></td>
    <td>
      <h3>📊 **Quality Evaluation (Async)**</h3>
      <ul>
        <li>🤖 LLM-as-a-Judge: DeepSeek scores 5 dimensions (0–100)</li>
        <li>📐 Coverage, Clarity, Coherence, Conciseness, Engagement</li>
        <li>🎯 Grade: A/B/C/D/F with animated progress bars</li>
        <li>⏳ Non-blocking — user reads summary while quality loads</li>
      </ul>
    </td>
  </tr>
  <tr>
    <td align="center"><h3>**8️⃣**</h3></td>
    <td>
      <h3>🎧 **Audio Playback**</h3>
      <ul>
        <li>📱 Persistent mini-player bar at bottom of app</li>
        <li>🎛️ Expanded player with seek, speed control, progress slider</li>
        <li>🔄 Speed: 0.75x / 1x / 1.25x / 1.5x / 2x</li>
        <li>🌐 Toggle between Kannada text and English text display</li>
      </ul>
    </td>
  </tr>
</table>

---

## 🧠 **The Summarizer — Deep Dive**

### 📐 **Adaptive Chunk Configuration**

| Text Length | Chunk Size | Workers | Brief Mode | Samples |
|-------------|-----------|---------|------------|---------|
| ≤ 50K chars | 2,000 | 4 | No | Full text |
| 50K–100K | 5,000 | 4 | No | Full text |
| 100K–200K | 15,000 | 4 | No | Full text |
| 200K–500K | 50,000 | 6 | Yes | Full text |
| 500K–1M | 150,000 | 6 | Yes | 10 × 30K |
| > 1M chars | 150,000 | 6 | Yes | 10 × 30K |

### 🔬 **Strategic Sampling Algorithm**

For texts exceeding **500,000 characters**:
```
n = min(10, total_length // 30000)
step = total_length // n
samples = []
for i in range(n):
    pos = i * step
    samples.append(text[pos:pos + 30000])
return "\n\n".join(samples)
```

This preserves linear content distribution across the document while reducing processing load by up to **95%** (6.3MB → ~300K chars).

### ⚡ **Parallel Execution Model**

```
Input Text
    │
    ▼
┌─────────────────────────────┐
│ Dynamic Chunk Generator     │
│ chunk_size = f(text_length) │
└───────────┬─────────────────┘
            │
            ▼
┌─────────────────────────────┐
│ ThreadPoolExecutor          │
│ (max_workers=4 or 6)        │
│                             │
│  ┌──────┐ ┌──────┐ ┌──────┐│
│  │Chunk1│ │Chunk2│ │ChunkN││
│  │  ↓   │ │  ↓   │ │  ↓   ││
│  │LLM   │ │LLM   │ │LLM   ││
│  │Summ. │ │Summ. │ │Summ. ││
│  └──┬───┘ └──┬───┘ └──┬───┘│
└─────┼────────┼────────┼─────┘
      │        │        │
      └────────┼────────┘
               ▼
┌─────────────────────────────┐
│ Consolidation Kernel        │
│ " ".join(all_partials)      │
│ → single final LLM call     │
│ → target word count applied │
└─────────────────────────────┘
```

### 📏 **Length Configuration**

| Setting | Target Words | Audio Duration | Token Budget |
|---------|-------------|----------------|--------------|
| Short | 300–400 | 3–5 min | 600 |
| Medium | 500–700 | 5–7 min | 900 |
| Long | 1000–1200 | 10–12 min | 1,500 |
| Detailed | 1,500–2,000 | 15–20 min | 2,500 |

---

## 🏗️ **Project Structure**

```
kannada-english-translator/
├── backend/
│   ├── main.py                  # FastAPI entry point
│   ├── routes.py                # API endpoints (3 POST routes)
│   ├── orchestrator.py          # Pipeline orchestration + caching
│   ├── services/
│   │   ├── summarizer.py        # MapReduce summarization engine
│   │   ├── translator.py        # English → Kannada translation
│   │   ├── tts.py               # Kannada text → MP3 audio
│   │   ├── title_generator.py   # Title-based summary generation
│   │   └── quality_evaluator.py # LLM-as-a-Judge evaluation
│   ├── models/
│   │   └── schema.py            # Pydantic data models
│   ├── audio/                   # Generated MP3 files
│   ├── cache/                   # MD5-hashed response cache
│   ├── requirements.txt         # Python dependencies
│   ├── generate_report.py       # PDF technical report generator
│   └── .env                     # API keys (DeepSeek)
│
├── app/
│   ├── lib/
│   │   ├── main.dart            # App entry point (Riverpod ProviderScope)
│   │   ├── screens/
│   │   │   ├── main_navigation_screen.dart  # 4-tab scaffold
│   │   │   ├── discover_screen.dart         # Browsable book carousels
│   │   │   ├── library_screen.dart          # Camera OCR scanner
│   │   │   ├── reader_screen.dart           # Input + summary + quality
│   │   │   └── profile_screen.dart          # Settings & reset
│   │   ├── providers/
│   │   │   ├── summary_provider.dart        # StateNotifier (idle→generating→done→rating)
│   │   │   ├── audio_provider.dart          # AudioPlayer + StreamProviders
│   │   │   └── navigation_provider.dart     # Tab index state
│   │   ├── services/
│   │   │   └── api_service.dart             # Dio HTTP client
│   │   ├── models/
│   │   │   ├── book_model.dart              # BookModel with copyWith
│   │   │   └── summary_model.dart           # SummaryModel (fromJson)
│   │   ├── widgets/
│   │   │   ├── audio_player_bar.dart        # Mini + expanded player
│   │   │   └── book_carousel.dart           # Horizontal scrollable cards
│   │   ├── core/
│   │   │   ├── theme/
│   │   │   │   └── app_theme.dart           # Material 3 dark theme
│   │   │   └── constants/
│   │   │       └── api_constants.dart       # Endpoints + length configs
│   │   └── data/
│   │       └── mock_books.dart              # 5 sample book entries
│   ├── android/
│   ├── ios/
│   ├── pubspec.yaml            # Flutter dependencies
│   └── analysis_options.yaml   # Dart linter rules
│
├── .gitignore
└── README.md
```

---

## 🚀 **Quick Start**

### 📋 **Prerequisites**
- Python 3.11+
- Flutter 3.11+ / Dart 3.11+
- DeepSeek API key (get at [platform.deepseek.com](https://platform.deepseek.com))
- Android device/emulator (API 21+)

### ⚡ **Backend Setup**

```bash
# 1. Navigate to backend
cd backend

# 2. Install Python dependencies
pip install -r requirements.txt

# 3. Create .env file
echo "DEEPSEEK_API_KEY=your_key_here" > .env

# 4. Start the server
uvicorn routes:app --reload --host 0.0.0.0 --port 8000
```

### ⚡ **Flutter App Setup**

```bash
# 1. Navigate to app directory
cd app

# 2. Get Flutter dependencies
flutter pub get

# 3. Run on device/emulator
flutter run
```

### 🔧 **Configuration**

**Backend `.env`:**
```env
DEEPSEEK_API_KEY=sk-your-deepseek-api-key
```

**App API endpoint** (`app/lib/core/constants/api_constants.dart`):
```dart
static const String baseUrl = 'http://10.0.2.2:8000';  // Emulator
// static const String baseUrl = 'http://192.168.x.x:8000';  // Physical device
```

---

## 💡 **Use Cases**

### 🎯 **For Kannada Readers**
```
📖 "I want to understand 'Atomic Habits' in Kannada"
   → Type title → Get 15min audio summary in ಕನ್ನಡ

📸 "I see a book at the store — what's it about?"
   → Scan cover → Read/listen to summary instantly

📄 "I have a PDF of a 90-page business book"
   → Paste text → Get parallel-processed Kannada summary
```

### 🎯 **For Developers**
```
🔌 "I want to integrate book summarization into my app"
   → Use the FastAPI POST endpoints

🧪 "I need to evaluate summary quality at scale"
   → Use /rate-summary endpoint with LLM-as-a-Judge

📊 "I want to understand the processing pipeline"
   → Read the orchestrator.py architecture
```

---

## 🛣️ **Roadmap**

### ✅ **Current (v1.0.0)**
- ✅ Dual-pathway summarization (title + raw text)
- ✅ Kannada translation via DeepSeek
- ✅ Kannada TTS via gTTS
- ✅ Parallel MapReduce for large documents
- ✅ Camera OCR scanner (ML Kit)
- ✅ Quality evaluation (LLM-as-a-Judge)
- ✅ MD5 response caching
- ✅ Audio player with speed controls
- ✅ Material 3 dark theme

### 🚧 **Next (v1.1)**
- 📱 iOS support
- 🌐 Multi-language translation (Hindi, Tamil, Telugu)
- 💾 Offline summary downloads
- 📚 Personal library / favorites
- 🔗 Share summaries via deep links

### 🌟 **Future (v2.0)**
- 🤖 Custom fine-tuned summarization model
- 🎙️ Voice query input
- 📊 User analytics and usage tracking
- 🔄 OTA model updates
- ☁️ Cloud sync across devices

---

## 📄 **License**

This project is licensed under the **MIT License**.

---

<div align="center">

### 🚀 _Transform English Knowledge into Kannada Audio_

**[⭐ Star this project](https://github.com/Satvik-Shyam/Kannada-english-translator)**

---

_Made with ❤️ for Kannada readers everywhere | © 2026_

**Key Features:** Kannada Summarization • Audio Narration • Camera OCR • MapReduce Pipeline • LLM-as-a-Judge

[![GitHub stars](https://img.shields.io/github/stars/Satvik-Shyam/Kannada-english-translator?style=social)](https://github.com/Satvik-Shyam/Kannada-english-translator)

</div>

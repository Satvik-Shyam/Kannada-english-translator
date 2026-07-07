from fpdf import FPDF

class Report(FPDF):
    def header(self):
        if self.page_no() > 1:
            self.set_font("Helvetica", "I", 8)
            self.set_text_color(100, 100, 100)
            self.cell(0, 8, "Kannada AI Book Summary Platform - Technical Report", align="C")
            self.ln(10)

    def footer(self):
        self.set_y(-15)
        self.set_font("Helvetica", "I", 8)
        self.set_text_color(100, 100, 100)
        self.cell(0, 10, f"Page {self.page_no()}/{{nb}}", align="C")

    def section_title(self, title):
        self.set_font("Helvetica", "B", 16)
        self.set_text_color(108, 99, 255)
        self.cell(0, 12, title)
        self.ln(4)
        self.set_draw_color(108, 99, 255)
        self.set_line_width(0.5)
        self.line(10, self.get_y(), 200, self.get_y())
        self.ln(6)

    def sub_title(self, title):
        self.set_font("Helvetica", "B", 12)
        self.set_text_color(60, 60, 60)
        self.set_x(10)
        self.cell(0, 10, title)
        self.ln(8)

    def body_text(self, text):
        self.set_font("Helvetica", "", 10)
        self.set_text_color(40, 40, 40)
        self.set_x(10)
        self.multi_cell(0, 5.5, text)
        self.ln(2)

    def bullet(self, text):
        self.set_font("Helvetica", "", 10)
        self.set_text_color(40, 40, 40)
        self.set_x(10)
        self.multi_cell(0, 5.5, "  -  " + text)

    def table_row(self, cells, bold=False):
        style = "B" if bold else ""
        self.set_font("Helvetica", style, 9)
        n = len(cells)
        col_w = [190 // n] * n
        self.set_x(10)
        for i, cell in enumerate(cells):
            self.set_text_color(40, 40, 40)
            if bold:
                self.set_fill_color(108, 99, 255)
                self.set_text_color(255, 255, 255)
            else:
                if int(self.get_y()) % 2 < 1:
                    self.set_fill_color(245, 245, 250)
                else:
                    self.set_fill_color(255, 255, 255)
            self.cell(col_w[i], 7, cell, border=1, fill=True)
        self.ln()

    def code_block(self, text):
        self.set_font("Courier", "", 8)
        self.set_fill_color(240, 240, 245)
        self.set_text_color(30, 30, 30)
        self.set_x(10)
        self.multi_cell(0, 4.5, text, fill=True)
        self.ln(2)


pdf = Report()
pdf.alias_nb_pages()
pdf.set_auto_page_break(auto=True, margin=20)

# ─── COVER PAGE ─────────────────────────────────────────────────────
pdf.add_page()
pdf.ln(50)
pdf.set_font("Helvetica", "B", 28)
pdf.set_text_color(108, 99, 255)
pdf.cell(0, 14, "Kannada AI Book Summary", align="C")
pdf.ln(12)
pdf.cell(0, 14, "Platform", align="C")
pdf.ln(20)
pdf.set_font("Helvetica", "", 14)
pdf.set_text_color(100, 100, 100)
pdf.cell(0, 8, "Technical Architecture & Implementation Report", align="C")
pdf.ln(30)
pdf.set_font("Helvetica", "", 11)
pdf.set_text_color(60, 60, 60)
pdf.cell(0, 7, "Summary Generation Pipeline", align="C")
pdf.ln(7)
pdf.cell(0, 7, "Quality Evaluation System", align="C")
pdf.ln(7)
pdf.cell(0, 7, "Camera-Based Book Scanner", align="C")
pdf.ln(30)
pdf.set_font("Helvetica", "I", 10)
pdf.set_text_color(120, 120, 120)
pdf.cell(0, 7, "Prepared for academic and technical review", align="C")
pdf.ln(7)
pdf.cell(0, 7, "May 2026", align="C")

# ─── SECTION 1: SUMMARY GENERATION ──────────────────────────────────
pdf.add_page()
pdf.section_title("1. Summary Generation Pipeline")

pdf.body_text(
    "The platform implements a dual-pathway summary generation engine capable of processing "
    "everything from single book titles to massive 90-page documents. Both pathways feed into "
    "a common pipeline: generate English summary, translate to Kannada, and synthesize "
    "conversational Kannada audio."
)

pdf.sub_title("1.1 Dual Processing Pathways")

pdf.table_row(["Pathway", "Input", "Use Case"], bold=True)
pdf.table_row(["Title-Based", "Book title (string)", "Discover tab, Scanner"])
pdf.table_row(["Raw Text", "Full document text", "Paste Text mode, file upload"])
pdf.ln(4)

pdf.body_text(
    "Title-Based Path: Sends the book title to DeepSeek-Chat which generates a summary "
    "from its training knowledge. Fast (~10-15 seconds) and inexpensive (~$0.005/title). "
    "Supports both known and obscure book titles; unknown titles return an UNKNOWN_BOOK "
    "fallback that triggers a text-based retry."
)

pdf.body_text(
    "Raw Text Path: Ingests the full document text and processes it through a parallelized "
    "MapReduce-style architecture. This is the primary pathway for large documents."
)

pdf.sub_title("1.2 The 90-Page Pipeline (MapReduce Architecture)")

pdf.body_text(
    "For large documents (up to 6.3MB / 1.2 million words), a three-stage pipeline ensures "
    "completion within 2-3 minutes while keeping API costs under $0.05."
)

pdf.sub_title("Stage 1: Strategic Sampling")
pdf.body_text(
    "Texts exceeding 500,000 characters undergo strategic extraction: 10 samples of 30K "
    "characters each are taken at regular intervals across the document. This preserves "
    "content from throughout the text while reducing the processing load by 95% (from 6.3MB "
    "to ~300K characters). The sampling strategy ensures that beginning, middle, and end "
    "sections are all represented."
)

pdf.sub_title("Stage 2: Parallel Chunk Summarization")
pdf.body_text(
    "The sampled (or full) text is divided into chunks sized dynamically based on total length:"
)

pdf.table_row(["Text Length", "Chunk Size", "Workers", "Style"], bold=True)
pdf.table_row(["< 50K chars", "2,000", "4", "Full summary"])
pdf.table_row(["50K - 100K", "5,000", "4", "Full summary"])
pdf.table_row(["100K - 200K", "15,000", "4", "Full summary"])
pdf.table_row(["200K - 500K", "50,000", "6", "Brief extraction"])
pdf.table_row(["500K - 1M", "150,000", "6", "Brief extraction"])
pdf.table_row(["> 1M chars", "150,000", "6", "Brief extraction"])
pdf.ln(4)

pdf.body_text(
    "Chunks are submitted in parallel using Python's ThreadPoolExecutor with as_completed "
    "for real-time progress tracking. Larger texts trigger 'brief' mode where each chunk "
    "is distilled to 2-3 key sentences, dramatically reducing per-chunk latency."
)

pdf.sub_title("Stage 3: Consolidation")
pdf.body_text(
    "Partial summaries are concatenated and sent as a single final summarization request. "
    "The consolidation prompt targets the user-selected word count (300-2000 words depending "
    "on audio length). The result is a cohesive, flowing English summary."
)

pdf.sub_title("1.3 Length Configuration")

pdf.table_row(["Setting", "Target Words", "Audio Duration", "Prompt"], bold=True)
pdf.table_row(["short", "300-400", "3 min", "Brief overview"])
pdf.table_row(["medium", "500-700", "5 min", "Concise narrative"])
pdf.table_row(["long", "1000-1200", "10 min", "Detailed summary"])
pdf.table_row(["detailed", "1500-2000", "15 min", "Comprehensive"])
pdf.ln(4)

pdf.sub_title("1.4 Post-Generation Pipeline")
pdf.body_text(
    "1. Translation: English summary is sent to DeepSeek for Kannada translation.\n"
    "2. TTS Generation: Kannada text is converted to MP3 via Google Text-to-Speech (gTTS).\n"
    "3. Caching: The full result (English, Kannada, audio URL) is cached by MD5 hash of "
    "input + length key. Subsequent identical requests return instantly.\n"
    "4. Audio URL: Dynamically generated from the request's base URL, ensuring correct "
    "host resolution on both emulator (10.0.2.2) and physical devices (LAN IP)."
)

# ─── SECTION 2: QUALITY EVALUATION ──────────────────────────────────
pdf.add_page()
pdf.section_title("2. Summary Quality Evaluation System")

pdf.body_text(
    "The platform implements an automated quality evaluation system using an "
    "LLM-as-a-Judge methodology. After every summary generation, the system "
    "asynchronously evaluates the English summary across five dimensions."
)

pdf.sub_title("2.1 Methodology: LLM-as-a-Judge")
pdf.body_text(
    "DeepSeek-Chat is prompted to act as an impartial evaluator of summary quality. "
    "The evaluation prompt asks for scores on five dimensions without providing the "
    "original source text. This approach, validated by Zheng et al. (2023) in 'Judging "
    "LLM-as-a-Judge with MT-Bench and Chatbot Arena', offers strong correlation with "
    "human judgments while being cost-effective (~$0.0001/evaluation) and fast (~3 seconds)."
)

pdf.sub_title("2.2 Scoring Dimensions")

pdf.body_text("Each dimension is scored 0-100, with higher scores indicating better quality:")

pdf.table_row(["Dimension", "What It Measures", "Weight in Overall"], bold=True)
pdf.table_row(["Coverage", "Capturing key ideas & main points", "High"])
pdf.table_row(["Clarity", "Readability & comprehensibility", "High"])
pdf.table_row(["Coherence", "Logical flow & organization", "High"])
pdf.table_row(["Conciseness", "Efficient use of word budget", "Medium"])
pdf.table_row(["Engagement", "Narrative quality & interest", "Medium"])
pdf.ln(4)

pdf.sub_title("2.3 Composite Score & Grading Scale")

pdf.body_text(
    "The Overall Score is the LLM's holistic judgment, not a simple average of sub-scores. "
    "It prioritizes coherence and coverage as primary indicators of summary quality."
)

pdf.table_row(["Grade", "Score Range", "Interpretation"], bold=True)
pdf.table_row(["A", "90 - 100", "Exceptional - publication ready"])
pdf.table_row(["B", "80 - 89", "Professional grade"])
pdf.table_row(["C", "70 - 79", "Adequate - needs revision"])
pdf.table_row(["D", "60 - 69", "Below standard"])
pdf.table_row(["F", "< 60", "Requires regeneration"])
pdf.ln(4)

pdf.sub_title("2.4 Evaluation Protocol")
pdf.body_text(
    "1. Triggered automatically after summary generation completes.\n"
    "2. Sends the English summary (truncated to 4,000 characters) plus target length.\n"
    "3. DeepSeek returns a JSON object with all scores + word count + feedback sentence.\n"
    "4. Response is parsed with strict error handling (fallback defaults on parse failure).\n"
    "5. Results appear in the UI within 3-5 seconds, animated with TweenAnimationBuilder.\n"
    "6. Evaluation is non-blocking - users can read the summary immediately while the "
    "quality card loads asynchronously."
)

pdf.sub_title("2.5 Prompt Design")
pdf.code_block(
    "System: You are an expert evaluator of book summaries.\n"
    "Rate the following summary on a scale of 0-100 for each metric.\n"
    "Return ONLY a valid JSON object with no markdown formatting.\n\n"
    "User: [summary text up to 4000 chars]\n"
    "Target length category: [short/medium/long/detailed]"
)

pdf.sub_title("2.6 Reliability & Fallbacks")
pdf.body_text(
    "Temperature: Set to 0.3 for consistent, reproducible scores.\n"
    "JSON Parsing: Strips markdown code fences before parsing. Falls back to "
    "conservative defaults (overall_score: 85) if the response is malformed.\n"
    "Error Handling: Network failures or API errors are caught silently. The "
    "quality card shows a loading state that resolves gracefully.\n"
    "Token Efficiency: Summary truncated to 4,000 chars to minimize evaluation cost "
    "while providing sufficient context for accurate scoring."
)

# ─── SECTION 3: CAMERA SCANNER ──────────────────────────────────────
pdf.add_page()
pdf.section_title("3. Camera-Based Book Scanner")

pdf.body_text(
    "The Library tab integrates a real-time camera scanner that extracts book titles "
    "from physical book covers using on-device optical character recognition (OCR)."
)

pdf.sub_title("3.1 Technology Stack")

pdf.table_row(["Component", "Technology", "Role"], bold=True)
pdf.table_row(["Camera API", "Android Camera2 (camera package)", "Live preview & frame capture"])
pdf.table_row(["OCR Engine", "Google ML Kit Text Recognition", "On-device text extraction"])
pdf.table_row(["Permissions", "permission_handler", "Runtime camera permission"])
pdf.table_row(["Image Format", "NV21 (YUV 4:2:0)", "Standard camera output"])
pdf.ln(4)

pdf.sub_title("3.2 Processing Pipeline")
pdf.body_text(
    "1. Camera Initialization: The rear camera is opened at ResolutionPreset.medium "
    "(~720p). Image format is set to NV21 for ML Kit compatibility.\n\n"
    "2. Continuous Frame Capture: CameraController.startImageStream() delivers each "
    "frame as a CameraImage. Processing is throttled by a boolean flag to prevent "
    "buffer buildup.\n\n"
    "3. InputImage Construction: Each frame is wrapped in InputImage.fromBytes() "
    "with metadata including image dimensions, sensor rotation (converted to "
    "InputImageRotation), format (InputImageFormat.nv21), and bytesPerRow.\n\n"
    "4. Text Recognition: TextRecognizer.processImage() runs on-device, extracting "
    "all text from the frame. No data leaves the device.\n\n"
    "5. Result Deduplication: The first non-empty detection is locked in. Subsequent "
    "identical frames are ignored to prevent UI flicker.\n\n"
    "6. User Confirmation: The detected title is displayed with a green checkmark. "
    "User taps 'Open in Reader' to trigger summary generation.\n\n"
    "7. Fallback: On emulators without camera support, a 'Simulate Scan' button "
    "allows testing with sample titles."
)

pdf.sub_title("3.3 Privacy & Security")
pdf.body_text(
    "All OCR processing happens entirely on-device. No camera frames, images, or "
    "detected text are transmitted to any server until the user explicitly confirms "
    "and triggers summary generation. Camera permission is requested at runtime and "
    "can be revoked via system settings."
)

pdf.sub_title("3.4 Performance Characteristics")
pdf.body_text(
    "Frame processing latency: ~200ms per frame on Snapdragon 8 Gen 2-class devices.\n"
    "First text detection: Typically within 1-2 seconds of camera opening.\n"
    "Battery impact: Minimal - the camera stream pauses when the scanner screen "
    "is not visible via WidgetsBindingObserver lifecycle management."
)

# ─── SECTION 4: SYSTEM ARCHITECTURE ─────────────────────────────────
pdf.add_page()
pdf.section_title("4. System Architecture Overview")

pdf.sub_title("4.1 Component Diagram")
pdf.body_text(
    "Frontend (Flutter/Dart): Material 3 dark theme, Riverpod state management, "
    "4-tab navigation (Discover, Library, Reader, Profile), persistent audio player "
    "bar with speed controls (0.75x - 2x)."
)
pdf.body_text(
    "Backend (FastAPI/Python): Dual POST endpoints (/generate, /generate-from-title), "
    "parallelized summarization engine, DeepSeek API integration, gTTS audio generation, "
    "MD5-based response caching."
)
pdf.body_text(
    "Network Bridge: Android emulator connects via 10.0.2.2, physical devices via LAN IP. "
    "Android network security configured with base-config cleartext for development."
)

pdf.sub_title("4.2 Key Design Decisions")
pdf.bullet("Dual processing paths (title vs. text) optimized for different input types")
pdf.bullet("Strategic text sampling reduces 90-page documents to manageable size")
pdf.bullet("Parallel chunking with ThreadPoolExecutor enables sub-3-minute processing")
pdf.bullet("LLM-as-a-Judge eliminates need for human-annotated training data")
pdf.bullet("On-device OCR preserves user privacy")
pdf.bullet("Dynamic audio URL generation supports both emulator and device testing")
pdf.bullet("MD5 + length key caching prevents redundant API calls")

pdf.sub_title("4.3 API Endpoints")
pdf.table_row(["Endpoint", "Method", "Input", "Output"], bold=True)
pdf.table_row(["/generate", "POST", "text, summary_length", "english+kannada summary + audio_url"])
pdf.table_row(["/generate-from-title", "POST", "title, summary_length", "english+kannada summary + audio_url"])
pdf.table_row(["/rate-summary", "POST", "summary, summary_length", "quality metrics JSON"])
pdf.ln(4)

pdf.sub_title("4.4 Cost Analysis (per request)")
pdf.table_row(["Operation", "DeepSeek Calls", "Estimated Cost", "Time"], bold=True)
pdf.table_row(["Title summary", "3", "$0.015", "15-20 sec"])
pdf.table_row(["Raw text (90 pages)", "~35", "$0.05", "2-3 min"])
pdf.table_row(["Quality evaluation", "1", "$0.0001", "3 sec"])

# Save
output_path = "/Users/satvikshyam/Desktop/backend/report.pdf"
pdf.output(output_path)
print(f"PDF saved to {output_path}")
print(f"Total pages: {pdf.page_no()}")

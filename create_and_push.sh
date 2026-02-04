#!/usr/bin/env bash
set -euo pipefail

REPO_SSH="git@github.com:211944dev/ultimate-homework-helper.git"
# If you prefer HTTPS, uncomment and set below:
# REPO_HTTPS="https://github.com/211944dev/ultimate-homework-helper.git"
DIR="ultimate-homework-helper"

if [ -d "$DIR" ]; then
  echo "Directory '$DIR' already exists. Remove it or choose another location."
  exit 1
fi

mkdir "$DIR"
cd "$DIR"

# Create files and folders
mkdir -p pages api pages/api components styles

cat > package.json <<'EOF'
{
  "name": "ultimate-homework-helper",
  "version": "0.1.0",
  "private": true,
  "scripts": {
    "dev": "next dev",
    "build": "next build",
    "start": "next start",
    "lint": "next lint"
  },
  "dependencies": {
    "next": "13.4.12",
    "react": "18.2.0",
    "react-dom": "18.2.0",
    "axios": "^1.4.0",
    "tesseract.js": "^4.1.1"
  },
  "devDependencies": {
    "autoprefixer": "^10.4.14",
    "postcss": "^8.4.24",
    "tailwindcss": "^3.4.7"
  }
}
EOF

cat > next.config.js <<'EOF'
/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: true,
  api: {
    bodyParser: {
      sizeLimit: "4mb"
    }
  }
};

module.exports = nextConfig;
EOF

cat > tailwind.config.js <<'EOF'
module.exports = {
  content: [
    "./pages/**/*.{js,jsx}",
    "./components/**/*.{js,jsx}"
  ],
  theme: {
    extend: {}
  },
  plugins: []
};
EOF

cat > postcss.config.js <<'EOF'
module.exports = {
  plugins: {
    tailwindcss: {},
    autoprefixer: {}
  }
};
EOF

cat > styles/globals.css <<'EOF'
@tailwind base;
@tailwind components;
@tailwind utilities;

html, body, #__next {
  height: 100%;
}

body {
  @apply bg-gray-50 text-gray-900;
}
EOF

cat > pages/_app.js <<'EOF'
import "../styles/globals.css";

export default function App({ Component, pageProps }) {
  return <Component {...pageProps} />;
}
EOF

cat > pages/index.js <<'EOF'
import { useState } from "react";
import CameraCapture from "../components/CameraCapture";
import QuestionForm from "../components/QuestionForm";
import AnswerCard from "../components/AnswerCard";
import Link from "next/link";

export default function Home() {
  const [answer, setAnswer] = useState(null);
  const [loading, setLoading] = useState(false);

  return (
    <div className="min-h-screen flex flex-col">
      <header className="bg-white shadow">
        <div className="max-w-4xl mx-auto px-4 py-6 flex items-center justify-between">
          <h1 className="text-2xl font-semibold">Homework Helper</h1>
          <nav className="flex gap-4">
            <Link href="/study" className="text-sm text-indigo-600">Study Mode</Link>
          </nav>
        </div>
      </header>

      <main className="max-w-4xl mx-auto p-6 flex-1">
        <section className="bg-white rounded-lg shadow p-6 mb-6">
          <h2 className="text-xl font-medium mb-2">Ask anything — choose subject and mode</h2>
          <p className="text-sm text-gray-500 mb-4">Type your question or capture a photo of a problem.</p>

          <QuestionForm
            onAnswer={(a) => setAnswer(a)}
            onLoading={setLoading}
          />

          <div className="mt-6">
            <h3 className="text-lg mb-2">Camera / Photo (OCR)</h3>
            <CameraCapture onText={(text) => {
              setAnswer(null);
              (async () => {
                setLoading(true);
                try {
                  const res = await fetch("/api/ask", {
                    method: "POST",
                    headers: { "Content-Type": "application/json" },
                    body: JSON.stringify({ question: text, subject: "General", studyMode: false })
                  });
                  const data = await res.json();
                  setAnswer(data);
                } catch (e) {
                  setAnswer({ error: e.message });
                } finally {
                  setLoading(false);
                }
              })();
            }} />
          </div>
        </section>

        <section className="bg-white rounded-lg shadow p-6">
          <h2 className="text-xl font-medium mb-4">Answer</h2>
          <AnswerCard answer={answer} loading={loading} />
        </section>
      </main>

      <footer className="bg-white border-t">
        <div className="max-w-4xl mx-auto p-4 text-sm text-gray-500">
          Built with a clean UI — extend subjects, integrate auth & DB, or swap AI provider.
        </div>
      </footer>
    </div>
  );
}
EOF

cat > components/QuestionForm.js <<'EOF'
import { useState } from "react";

export default function QuestionForm({ onAnswer, onLoading }) {
  const [question, setQuestion] = useState("");
  const [subject, setSubject] = useState("Math");
  const [studyMode, setStudyMode] = useState(false);

  const handleAsk = async (e) => {
    e?.preventDefault();
    if (!question.trim()) return;
    onLoading(true);
    try {
      const res = await fetch("/api/ask", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ question, subject, studyMode })
      });
      const data = await res.json();
      onAnswer(data);
    } catch (err) {
      onAnswer({ error: err.message });
    } finally {
      onLoading(false);
    }
  };

  return (
    <form onSubmit={handleAsk} className="space-y-4">
      <div className="flex gap-3">
        <select className="border rounded px-3 py-2" value={subject} onChange={e => setSubject(e.target.value)}>
          <option>Math</option>
          <option>Physics</option>
          <option>Chemistry</option>
          <option>Biology</option>
          <option>English</option>
          <option>History</option>
          <option>Computer Science</option>
          <option>Other</option>
        </select>
        <label className="flex items-center gap-2 text-sm">
          <input type="checkbox" checked={studyMode} onChange={e => setStudyMode(e.target.checked)} />
          Study mode
        </label>
      </div>

      <textarea
        value={question}
        onChange={(e) => setQuestion(e.target.value)}
        placeholder="Type the problem or question here..."
        className="w-full border rounded p-3 min-h-[120px]"
      />

      <div className="flex items-center gap-3">
        <button type="submit" className="bg-indigo-600 text-white px-4 py-2 rounded">Ask AI</button>
        <button type="button" onClick={() => { setQuestion(""); }} className="text-sm text-gray-600">Clear</button>
      </div>
    </form>
  );
}
EOF

cat > components/CameraCapture.js <<'EOF'
import { useRef, useState } from "react";
import Tesseract from "tesseract.js";

export default function CameraCapture({ onText }) {
  const videoRef = useRef();
  const canvasRef = useRef();
  const [streaming, setStreaming] = useState(false);
  const [ocrLoading, setOcrLoading] = useState(false);
  const [detectedText, setDetectedText] = useState("");

  const startCamera = async () => {
    if (streaming) return;
    const stream = await navigator.mediaDevices.getUserMedia({ video: { facingMode: "environment" } });
    videoRef.current.srcObject = stream;
    videoRef.current.play();
    setStreaming(true);
  };

  const stopCamera = () => {
    if (!videoRef.current?.srcObject) return;
    const tracks = videoRef.current.srcObject.getTracks();
    tracks.forEach(t => t.stop());
    videoRef.current.srcObject = null;
    setStreaming(false);
  };

  const captureAndOCR = async () => {
    if (!videoRef.current) return;
    const video = videoRef.current;
    const canvas = canvasRef.current;
    canvas.width = video.videoWidth;
    canvas.height = video.videoHeight;
    const ctx = canvas.getContext("2d");
    ctx.drawImage(video, 0, 0, canvas.width, canvas.height);
    setOcrLoading(true);
    const dataUrl = canvas.toDataURL("image/png");
    try {
      const { data: { text } } = await Tesseract.recognize(dataUrl, "eng", { logger: m => { /* optional logs */ } });
      setDetectedText(text);
      if (onText) onText(text);
    } catch (err) {
      console.error("OCR error", err);
      setDetectedText("OCR failed: " + (err.message || err));
    } finally {
      setOcrLoading(false);
    }
  };

  const uploadFileAndOCR = async (file) => {
    const reader = new FileReader();
    reader.onload = async () => {
      setOcrLoading(true);
      try {
        const { data: { text } } = await Tesseract.recognize(reader.result, "eng");
        setDetectedText(text);
        if (onText) onText(text);
      } catch (err) {
        setDetectedText("OCR failed: " + (err.message || err));
      } finally {
        setOcrLoading(false);
      }
    };
    reader.readAsDataURL(file);
  };

  return (
    <div className="space-y-3">
      <div className="flex gap-3">
        <button onClick={startCamera} className="px-3 py-2 bg-green-500 text-white rounded">Open Camera</button>
        <button onClick={captureAndOCR} className="px-3 py-2 bg-indigo-600 text-white rounded" disabled={!streaming || ocrLoading}>Capture & OCR</button>
        <button onClick={stopCamera} className="px-3 py-2 bg-gray-200 rounded" disabled={!streaming}>Stop</button>
        <label className="px-3 py-2 bg-white border rounded cursor-pointer">
          Upload Image
          <input type="file" accept="image/*" onChange={(e) => uploadFileAndOCR(e.target.files[0])} className="hidden" />
        </label>
      </div>

      <div className="grid grid-cols-2 gap-4">
        <div className="bg-black rounded">
          <video ref={videoRef} className="w-full h-56 object-cover rounded" />
        </div>
        <div className="bg-white border rounded p-2">
          <h4 className="text-sm font-medium">Detected Text</h4>
          <div className="mt-2 text-sm text-gray-700 min-h-[7rem] whitespace-pre-wrap">{ocrLoading ? "Processing..." : (detectedText || "No text yet")}</div>
        </div>
        <canvas ref={canvasRef} className="hidden" />
      </div>
    </div>
  );
}
EOF

cat > components/AnswerCard.js <<'EOF'
export default function AnswerCard({ answer, loading }) {
  if (loading) return <div className="p-4">Loading answer…</div>;
  if (!answer) return <div className="p-4 text-sm text-gray-500">No answer yet — ask a question above.</div>;
  if (answer.error) return <div className="p-4 text-red-600">Error: {answer.error}</div>;

  return (
    <div className="prose max-w-none">
      <div dangerouslySetInnerHTML={{ __html: answer.html || escapeHtml(answer.text || JSON.stringify(answer)) }} />
    </div>
  );
}

function escapeHtml(s) {
  if (!s) return "";
  return s.replace(/\n/g, "<br/>");
}
EOF

cat > pages/study.js <<'EOF'
import { useEffect, useState } from "react";
import Flashcards from "../components/Flashcards";
import Link from "next/link";

export default function Study() {
  return (
    <div className="min-h-screen">
      <header className="bg-white shadow">
        <div className="max-w-4xl mx-auto px-4 py-6 flex items-center justify-between">
          <h1 className="text-2xl font-semibold">Study Mode</h1>
          <Link href="/" className="text-sm text-indigo-600">Home</Link>
        </div>
      </header>

      <main className="max-w-4xl mx-auto p-6">
        <section className="bg-white rounded-lg shadow p-6">
          <h2 className="text-xl mb-3">Flashcards</h2>
          <p className="text-sm text-gray-500 mb-4">Create flashcards or import from questions. Simple spaced repetition (Leitner boxes).</p>
          <Flashcards />
        </section>
      </main>
    </div>
  );
}
EOF

cat > components/Flashcards.js <<'EOF'
import { useEffect, useState } from "react";

const STORAGE_KEY = "uhh:flashcards:v1";

function loadCards() {
  try {
    return JSON.parse(localStorage.getItem(STORAGE_KEY) || "[]");
  } catch {
    return [];
  }
}

function saveCards(cards) {
  localStorage.setItem(STORAGE_KEY, JSON.stringify(cards));
}

export default function Flashcards() {
  const [cards, setCards] = useState([]);
  const [filter, setFilter] = useState("");

  useEffect(() => {
    setCards(loadCards());
  }, []);

  useEffect(() => {
    saveCards(cards);
  }, [cards]);

  const addCard = (q, a) => {
    setCards(prev => [{ id: Date.now(), q, a, box: 0, last: null }, ...prev]);
  };

  const removeCard = (id) => {
    setCards(prev => prev.filter(c => c.id !== id));
  };

  const markResult = (id, correct) => {
    setCards(prev => prev.map(c => {
      if (c.id !== id) return c;
      const nextBox = correct ? Math.min(4, c.box + 1) : Math.max(0, c.box - 1);
      return { ...c, box: nextBox, last: Date.now() };
    }));
  };

  const dueCards = cards.filter(c => true).filter(c => (c.q + c.a).toLowerCase().includes(filter.toLowerCase()));

  return (
    <div className="space-y-4">
      <AddCard onAdd={addCard} />

      <div>
        <input placeholder="Filter cards..." value={filter} onChange={(e)=>setFilter(e.target.value)} className="border rounded px-3 py-2 w-full mb-3" />
        <div className="grid md:grid-cols-2 gap-4">
          {dueCards.map(card => (
            <div key={card.id} className="bg-white border p-4 rounded">
              <div className="flex justify-between items-start">
                <div>
                  <div className="font-semibold">{card.q}</div>
                  <div className="text-sm text-gray-600 mt-2">{card.a}</div>
                </div>
                <div className="text-sm text-gray-500 text-right">
                  <div>Box {card.box}</div>
                  <div className="mt-2 flex flex-col gap-2">
                    <button onClick={() => markResult(card.id, true)} className="text-sm bg-green-500 text-white px-2 py-1 rounded">Correct</button>
                    <button onClick={() => markResult(card.id, false)} className="text-sm bg-red-100 text-red-600 px-2 py-1 rounded">Incorrect</button>
                    <button onClick={() => removeCard(card.id)} className="text-sm text-gray-500 mt-2">Delete</button>
                  </div>
                </div>
              </div>
            </div>
          ))}
          {dueCards.length === 0 && <div className="text-sm text-gray-500">No cards yet. Add some above.</div>}
        </div>
      </div>
    </div>
  );
}

function AddCard({ onAdd }) {
  const [q, setQ] = useState("");
  const [a, setA] = useState("");
  return (
    <form onSubmit={(e)=>{ e.preventDefault(); if (!q||!a) return; onAdd(q,a); setQ(""); setA(""); }}>
      <div className="grid md:grid-cols-2 gap-2">
        <input value={q} onChange={e=>setQ(e.target.value)} placeholder="Question (front)" className="border rounded px-3 py-2" />
        <input value={a} onChange={e=>setA(e.target.value)} placeholder="Answer (back)" className="border rounded px-3 py-2" />
      </div>
      <div className="mt-2">
        <button type="submit" className="bg-indigo-600 text-white px-3 py-2 rounded">Add Card</button>
      </div>
    </form>
  );
}
EOF

cat > pages/api/ask.js <<'EOF'
// Minimal API route that forwards a question to OpenAI Chat Completions.
// Set OPENAI_API_KEY in your environment.
// For production, sanitize inputs, add rate-limiting, caching, and user/auth logic.

export default async function handler(req, res) {
  if (req.method !== "POST") return res.status(405).end();
  const { question, subject = "General", studyMode = false } = req.body || {};

  if (!question || !question.trim()) {
    return res.status(400).json({ error: "Question is required" });
  }

  const prompt = buildPrompt(question, subject, studyMode);

  try {
    const openaiKey = process.env.OPENAI_API_KEY;
    if (!openaiKey) {
      return res.status(500).json({ error: "OpenAI API key not configured in server env (OPENAI_API_KEY)" });
    }

    const resp = await fetch("https://api.openai.com/v1/chat/completions", {
      method: "POST",
      headers: {
        "Authorization": `Bearer ${openaiKey}`,
        "Content-Type": "application/json"
      },
      body: JSON.stringify({
        model: "gpt-4",
        messages: [
          { role: "system", content: "You are a helpful homework assistant. Provide clear step-by-step explanations and optionally give a short summary at the end." },
          { role: "user", content: prompt }
        ],
        max_tokens: 800,
        temperature: 0.2
      })
    });

    const data = await resp.json();
    if (!resp.ok) {
      console.error("OpenAI error", data);
      return res.status(500).json({ error: data.error?.message || "AI provider error" });
    }

    const text = data.choices?.[0]?.message?.content || "";
    const html = text.replace(/\n/g, "<br/>");
    res.status(200).json({ text, html });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: err.message || "Server error" });
  }
}

function buildPrompt(question, subject, studyMode) {
  const prefix = `Subject: ${subject}\nStudyMode: ${studyMode ? "Yes (use simpler steps and summary + a short practice question)" : "No"}\n\n`;
  return prefix + question;
}
EOF

cat > .env.example <<'EOF'
# copy to .env.local and fill
OPENAI_API_KEY=sk-...
EOF

cat > README.md <<'EOF'
# Ultimate Homework Helper (starter)

Features:
- Ask questions across subjects
- Camera/photo capture with OCR (Tesseract.js)
- Study mode with flashcards & simple spaced repetition
- Clean UI with Next.js + Tailwind

Quick start:
1. Copy files into a Next.js project
2. npm install
3. Create `.env.local` from `.env.example` and set `OPENAI_API_KEY`
4. npm run dev
5. Open http://localhost:3000

Notes:
- OCR is client-side via Tesseract.js; for heavy usage consider server-side OCR or a paid OCR API.
- Flashcards saved to localStorage. Add DB/Prisma if you need user accounts and persistent sync.
- The API uses OpenAI Chat Completions; swap the provider or add caching/rate-limit as needed.
EOF

cat > .gitignore <<'EOF'
node_modules
.next
.env.local
.DS_Store
npm-debug.log
EOF

# Install minimal dependencies
echo "Installing npm packages (this may take a moment)..."
npm install

# Initialize git, commit, push
git init
git add .
git commit -m "Initial scaffold: Ultimate Homework Helper"

git branch -M main

# Set remote (SSH by default). If you use HTTPS, change to REPO_HTTPS above and uncomment.
git remote add origin "$REPO_SSH" || true

echo "Pushing to remote repository..."
git push -u origin main

echo "Done. Project created and pushed to repository."
EOF

# GigGuard AI — Autonomous Gig Scope & Milestone Guard Agent
> Agen AI Otonom dengan *Human-in-the-Loop* (HITL) berbasis *Contract-as-Data* untuk Mitigasi *Scope Creep*, Otomasi SOW, dan *Milestone-Based Payment Protection* bagi *Freelancer* Digital Indonesia.

## 1. Key Features
- **Brief-to-SOW Decomposer (`decompose_brief_to_wbs`):** Mengubah *brief* chat klien menjadi struktur SOW (*In-Scope*, *Out-of-Scope*, batas revisi, dan termin) dengan kalkulasi biaya deterministik mengacu pada *Rate Card*.
- **HITL Gate 1 (Persetujuan SOW):** Agen berhenti (`PAUSED_FOR_HITL`) agar *freelancer* meninjau atau mengedit klausul dan nominal sebelum kontrak, *Payment Link*, `.ics`, dan email dikirim.
- **Autonomous Scope-Drift Auditor (`audit_scope_drift`):** Mengaudit permintaan revisi baru klien terhadap klausul SOW aktif (`contract_clauses`) dan sisa kuota revisi di database (`IN_SCOPE`, `AMBIGUOUS`, atau `OUT_OF_SCOPE`).
- **HITL Gate 2 (Keputusan Scope Creep):** Menampilkan *Clause Diff Viewer* dan 3 opsi kendali manusia (*Change Order* Berbayar, Kompensasi Gratis/*Goodwill*, atau Tolak Sopan Berbasis Klausul).
- **Client Magic-Link Portal (`/portal/:token`):** Klien menyetujui SOW secara digital, mengunduh PDF & `.ics`, membayar termin/addendum via Midtrans Sandbox, dan mengajukan revisi tanpa perlu membuat akun.
- **Live Agent Execution Trace:** Panel audit real-time yang menampilkan alur kerja agen (`DECOMPOSE` → `TOOL_CALL` → `HITL_PAUSE` → `HITL_RESUME`).

## 2. Tech Stack
- **Frontend:** Next.js 14 (TypeScript), Tailwind CSS, Shadcn/UI
- **Backend Core (Orchestrator & API Gateway):** Node.js, Express.js, PostgreSQL (Supabase)
- **AI Agent Service:** Python / Node.js Microservice + Google Gemini API (*Structured Output* & *State Graph*)
- **External Integrations:** PDFKit/Puppeteer (PDF SOW/CO/Invoice/Kuitansi), Midtrans Sandbox (*Payment Link* & *Webhook*), `ics` (Kalender), Resend/SMTP (Email Transaksional)

## 3. System Prerequisites
- Node.js 20+ & `npm`
- Python 3.11+ (jika *AI Service* dijalankan terpisah berbasis Python)
- Akun PostgreSQL / Supabase
- API Key Google Gemini, Akun Sandbox Midtrans, dan layanan Resend/SMTP

## 4. Environment Variables
Salin file `backend/.env.example` menjadi `backend/.env` dan lengkapi seluruh kredensial layanan yang tercantum.

## 5. Getting Started
### Menjalankan Backend & Frontend Sekaligus (1 Terminal dari Root)
```bash
npm run install:all
npm run dev
```

### Menjalankan Secara Terpisah (Opsional)
- **Backend Core (Express.js — Port 8000):** `npm run dev:be`
- **Frontend (Next.js — Port 3000):** `npm run dev:fe`

## 6. Usage Example
1. Klik **"Coba Live Demo (1-Klik)"** pada halaman utama untuk membuat sesi demo terisolasi.
2. Pilih proyek *Draft* lalu jalankan agen **Brief-to-SOW**, tinjau draf di **HITL Gate 1**, dan setujui penerbitan SOW.
3. Buka **Simulasi Portal Klien** (`/portal/:token`) untuk menyetujui SOW dan mencoba pengajuan revisi baru di luar kesepakatan.
4. Kembali ke *workspace* freelancer untuk melihat hasil audit *Scope-Drift* dan menentukan keputusan di **HITL Gate 2**.

## 7. Demo Credentials
- Akses instan tersedia melalui tombol **1-Click Demo Login** tanpa registrasi manual.
- Gunakan tombol **Reset Data Demo** di *dashboard* untuk mengembalikan data sesi ke kondisi awal pengujian.

## 8. License & Acknowledgments
- Lisensi: MIT License.
- Seluruh data proyek, klien, dan pembayaran dalam aplikasi ini menggunakan **data sintetis/fiktif** untuk keperluan kompetisi *Tech League 2026 — GDGoC IPB*.
- Deklarasi AI: Pengembangan kode dan dokumentasi dibantu oleh alat bantu AI (Gemini & GitHub Copilot) di bawah pengawasan dan validasi penuh tim pengembang.
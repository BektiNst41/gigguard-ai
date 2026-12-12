# Kontrak JSON API — GigGuard AI
Base URL: `http://localhost:8000/api`

---

## 1. Demo Session & Auth
### `POST /demo/start`
Membuat sesi demo terisolasi dengan 2 proyek *seed* (1 proyek `ACTIVE` siap uji *Scope-Drift*, 1 proyek `DRAFT` siap uji *Brief-to-SOW*).
- **Response `200 OK`:**
```json
{
  "demo_session_id": "sess_9f8e7d6c5b4a",
  "user": {
    "id": "usr-raka-01",
    "email": "raka.demo@gigguard.id",
    "full_name": "Raka Pratama",
    "role_title": "Freelance Full-Stack Web Developer & UI Designer",
    "brand_name": "Raka Studio Digital"
  }
}
```

### `POST /demo/reset`
Mengembalikan seluruh data sesi demo aktif ke kondisi awal.
- **Request Body:** `{ "demo_session_id": "sess_9f8e7d6c5b4a" }`
- **Response `200 OK`:** `{ "status": "success", "message": "Data sesi demo berhasil di-reset." }`

---

## 2. Rate Card & Proyek
### `GET /rate-card` | `POST /rate-card` | `PUT /rate-card/:id` | `DELETE /rate-card/:id`
- **Sample Item (`GET /rate-card`):**
```json
{
  "data": [
    {
      "id": "rc-01",
      "category": "WEB_DEV",
      "service_name": "Halaman Website Statis Responsif",
      "unit_type": "PAGE",
      "unit_price_idr": 1250000,
      "default_hours": 10,
      "description": "Desain UI & slicing HTML/CSS/Next.js responsif"
    },
    {
      "id": "rc-02",
      "category": "WEB_DEV",
      "service_name": "Modul Katalog & Integrasi Ongkir/Payment",
      "unit_type": "DELIVERABLE",
      "unit_price_idr": 2500000,
      "default_hours": 20,
      "description": "Fitur keranjang, hitung ongkir otomatis, & checkout"
    }
  ]
}
```

### `POST /projects` | `GET /projects` | `GET /projects/:id`
- **Request `POST /projects`:**
```json
{
  "title": "Website Company Profile & Menu Kopi",
  "client_name": "Nadia Kusuma",
  "client_email": "nadia.demo@kulinernusantara.id",
  "client_company": "Kopi Nusantara Sintetis",
  "raw_brief_text": "Halo Mas Raka, mau bikin web company profile 4 halaman (Home, Tentang, Menu, Kontak), maksimal revisi 2x, deadline 14 hari."
}
```

---

## 3. Agent Workflows & HITL Control
### `POST /projects/:id/agents/brief-to-sow`
Menjalankan Graf 1 (`BRIEF_TO_SOW`) hingga berhenti di **HITL Gate 1** (`GATE_1_SOW_APPROVAL`).
- **Response `200 OK`:**
```json
{
  "agent_run_id": "run-101",
  "status": "PAUSED_FOR_HITL",
  "approval_task": {
    "id": "apr-101",
    "gate_type": "GATE_1_SOW_APPROVAL",
    "status": "PENDING",
    "proposed_payload": {
      "total_value_idr": 5000000,
      "max_revisions": 2,
      "clauses": [
        { "clause_code": "SC-01", "clause_type": "IN_SCOPE", "title": "4 Halaman Statis", "description": "Home, Tentang, Menu, Kontak", "subtotal_idr": 5000000 },
        { "clause_code": "SC-02", "clause_type": "OUT_OF_SCOPE", "title": "Pengecualian Fitur Dinamis", "description": "Tidak termasuk sistem keranjang belanja, hitung ongkir, atau CMS admin", "subtotal_idr": 0 },
        { "clause_code": "REV-01", "clause_type": "REVISION_RULE", "title": "Batas Revisi", "description": "Maksimal 2 kali revisi minor tata letak/teks", "subtotal_idr": 0 }
      ],
      "milestones": [
        { "sequence_no": 1, "title": "DP & Wireframe", "due_date": "2026-12-20", "percentage": 50, "amount_idr": 2500000 },
        { "sequence_no": 2, "title": "Serah Terima Final", "due_date": "2026-12-27", "percentage": 50, "amount_idr": 2500000 }
      ]
    }
  }
}
```

### `POST /projects/:id/change-requests`
Menerima permintaan revisi (dari tempelan WA atau Portal Klien) dan memicu Graf 2 (`SCOPE_DRIFT_AUDIT`) hingga berhenti di **HITL Gate 2**.
- **Request Body:**
```json
{
  "source": "WHATSAPP_PASTE",
  "raw_message": "Mas Raka, sekalian tambahin halaman katalog produk dan integrasi cek ongkir otomatis ya."
}
```
- **Response `200 OK`:**
```json
{
  "change_request_id": "cr-201",
  "agent_run_id": "run-201",
  "status": "PAUSED_FOR_HITL",
  "scope_audit": {
    "verdict": "OUT_OF_SCOPE",
    "confidence_score": 0.965,
    "matched_clause_codes": ["SC-01", "SC-02"],
    "reasoning_summary": "Permintaan katalog produk dinamis dan integrasi ongkir melanggar batasan klausul SC-01 dan SC-02.",
    "diff_payload": {
      "agreed_scope": "4 halaman statis (Home, Tentang, Menu, Kontak)",
      "requested_addition": "Halaman katalog produk + integrasi cek ongkir otomatis"
    },
    "recommended_fee_idr": 2500000,
    "recommended_extra_days": 4
  },
  "approval_task_id": "apr-201"
}
```

### `GET /approvals` & `POST /approvals/:id/decide`
Mengambil antrean persetujuan dan mengeksekusi keputusan manusia untuk me-*resume* agen.
- **Request Body (`POST /approvals/:id/decide` — Contoh Gate 2):**
```json
{
  "status": "APPROVED",
  "human_decision": "SEND_CHANGE_ORDER",
  "final_payload": {
    "final_fee_idr": 2500000,
    "extra_days": 4
  },
  "decision_note": "Penambahan modul katalog & ongkir sesuai rate card."
}
```
*(Nilai `human_decision` untuk Gate 2: `"SEND_CHANGE_ORDER"` | `"WAIVE_GOODWILL"` | `"REJECT_POLITELY"`)*

### `GET /agent-runs/:runId/logs`
Mengambil log langkah eksekusi agen untuk panel *Live Agent Execution Trace*.

---

## 4. Pembayaran & Portal Klien (Tanpa Login)
### `POST /webhooks/payment` & `POST /invoices/:id/sync`
Memperbarui status tagihan menjadi `PAID`, menerbitkan `RECEIPT_PDF`, dan memutasi klausul kontrak baru jika `invoice_type === "CHANGE_ORDER"`.

### `GET /portal/:token`
Mengambil ringkasan proyek, klausul SOW, kuota revisi, daftar *milestone*, dokumen PDF/`.ics`, dan *Payment Link* bagi klien tanpa login.

### `POST /portal/:token/accept-sow`
- **Request Body:** `{ "accepted_by": "Nadia Kusuma" }`

### `POST /portal/:token/change-requests`
- **Request Body:** `{ "raw_message": "Tolong tambahkan fitur tracking kurir ya." }`
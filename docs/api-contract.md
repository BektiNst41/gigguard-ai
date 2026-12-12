# Kontrak JSON API — GigGuard AI
Base URL: `http://localhost:8000/api`
Mekanisme Live Log Agen: **HTTP Polling setiap 1,5–2 detik** ke `GET /api/agent-runs/:runId/logs` (berhenti otomatis jika `status` bukan `RUNNING`).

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
- **Request Body:** `{ "demo_session_id": "sess_9f8e7d6c5b4a" }`
- **Response `200 OK`:** `{ "status": "success", "message": "Data sesi demo berhasil di-reset." }`

---

## 2. Rate Card & Proyek
### `GET /rate-card` | `POST /rate-card` | `PUT /rate-card/:id` | `DELETE /rate-card/:id`
- **Sample Response (`GET /rate-card`):**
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
    }
  ]
}
```

### `POST /projects` | `GET /projects`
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

### `GET /projects/:id` *(Endpoint Kritis 1 — Workspace Proyek)*
```json
{
  "project": {
    "id": "proj-001",
    "title": "Website Company Profile & Menu Kopi",
    "client_name": "Nadia Kusuma",
    "client_email": "nadia.demo@kulinernusantara.id",
    "client_company": "Kopi Nusantara Sintetis",
    "raw_brief_text": "Halo Mas Raka, mau bikin web company profile 4 halaman...",
    "status": "ACTIVE",
    "total_value_idr": 5000000,
    "max_revisions": 2,
    "used_revisions": 1,
    "client_portal_token": "tok_nadia_98a7b6c5",
    "sow_accepted_at": "2026-12-15T10:30:00Z",
    "sow_accepted_by": "Nadia Kusuma",
    "created_at": "2026-12-14T08:00:00Z"
  },
  "clauses": [
    {
      "id": "cl-01",
      "clause_code": "SC-01",
      "clause_type": "IN_SCOPE",
      "title": "4 Halaman Website Statis",
      "description": "Home, Tentang Kami, Menu Kopi, dan Kontak",
      "quantity": 4,
      "subtotal_idr": 5000000,
      "source_type": "INITIAL_SOW",
      "is_active": true,
      "version": 1
    }
  ],
  "milestones": [
    {
      "id": "ms-01",
      "sequence_no": 1,
      "title": "DP & Wireframe",
      "deliverable_desc": "Desain UI Figma 4 halaman",
      "due_date": "2026-12-20",
      "percentage": 50.0,
      "amount_idr": 2500000,
      "status": "PAID",
      "deliverable_url": "[https://figma.com/file/demo-kopi](https://figma.com/file/demo-kopi)",
      "approved_at": "2026-12-19T14:00:00Z"
    }
  ],
  "change_requests": [
    {
      "id": "cr-201",
      "source": "WHATSAPP_PASTE",
      "raw_message": "Mas Raka, sekalian tambahin halaman katalog & cek ongkir ya.",
      "status": "AWAITING_HITL",
      "created_at": "2026-12-21T09:15:00Z",
      "scope_audit": {
        "id": "sa-201",
        "verdict": "OUT_OF_SCOPE",
        "confidence_score": 0.965,
        "matched_clause_codes": ["SC-01", "SC-02"],
        "reasoning_summary": "Fitur katalog dinamis & ongkir di luar kesepakatan 4 halaman statis.",
        "diff_payload": {
          "agreed_scope": "4 halaman statis (Home, Tentang, Menu, Kontak)",
          "requested_addition": "Halaman katalog produk + integrasi cek ongkir otomatis"
        },
        "recommended_fee_idr": 2500000,
        "recommended_extra_days": 4,
        "human_decision": null,
        "final_fee_idr": null
      }
    }
  ],
  "invoices": [
    {
      "id": "inv-01",
      "milestone_id": "ms-01",
      "change_request_id": null,
      "invoice_number": "INV-202612-001",
      "invoice_type": "DEPOSIT",
      "amount_idr": 2500000,
      "status": "PAID",
      "due_date": "2026-12-17",
      "pg_provider": "MIDTRANS_SANDBOX",
      "payment_link_url": "[https://app.sandbox.midtrans.com/payment-links/demo-001](https://app.sandbox.midtrans.com/payment-links/demo-001)",
      "paid_at": "2026-12-15T11:00:00Z"
    }
  ],
  "documents": [
    {
      "id": "doc-01",
      "doc_type": "SOW_PDF",
      "version": 1,
      "file_name": "SOW_Website_Kopi_Nusantara_v1.pdf",
      "storage_url": "http://localhost:8000/storage/SOW_Website_Kopi_Nusantara_v1.pdf",
      "created_at": "2026-12-15T09:00:00Z"
    }
  ],
  "active_agent_run": {
    "id": "run-201",
    "workflow_type": "SCOPE_DRIFT_AUDIT",
    "status": "PAUSED_FOR_HITL"
  }
}
```

---

## 3. Agent Workflows & HITL Control
### `POST /projects/:id/agents/brief-to-sow`
Menjalankan Graf 1 (`BRIEF_TO_SOW`) hingga berhenti di **HITL Gate 1** (`GATE_1_SOW_APPROVAL`).

### `POST /projects/:id/change-requests`
Menerima permintaan revisi (`WHATSAPP_PASTE` atau `CLIENT_PORTAL`) dan memicu Graf 2 (`SCOPE_DRIFT_AUDIT`) hingga berhenti di **HITL Gate 2**.

### `GET /agent-runs/:runId/logs` *(Endpoint Kritis 2 — Live Execution Trace)*
```json
{
  "agent_run_id": "run-201",
  "project_id": "proj-001",
  "workflow_type": "SCOPE_DRIFT_AUDIT",
  "status": "PAUSED_FOR_HITL",
  "error_message": null,
  "started_at": "2026-12-21T09:15:01Z",
  "completed_at": null,
  "logs": [
    {
      "id": "log-01",
      "step_order": 1,
      "step_type": "TOOL_CALL",
      "tool_name": "fetch_active_clauses_and_quota",
      "input_payload": { "project_id": "proj-001" },
      "output_payload": { "active_clauses_count": 3, "remaining_revisions": 1 },
      "status": "SUCCESS",
      "latency_ms": 42,
      "created_at": "2026-12-21T09:15:01Z"
    },
    {
      "id": "log-02",
      "step_order": 2,
      "step_type": "DECOMPOSE",
      "tool_name": "audit_scope_drift",
      "input_payload": { "raw_message": "Mas Raka, sekalian tambahin halaman katalog..." },
      "output_payload": { "verdict": "OUT_OF_SCOPE", "confidence_score": 0.965 },
      "status": "SUCCESS",
      "latency_ms": 1340,
      "created_at": "2026-12-21T09:15:03Z"
    },
    {
      "id": "log-03",
      "step_order": 3,
      "step_type": "HITL_PAUSE",
      "tool_name": "gate_2_scope_drift",
      "input_payload": { "recommended_fee_idr": 2500000, "recommended_extra_days": 4 },
      "output_payload": { "approval_task_id": "apr-201" },
      "status": "SUCCESS",
      "latency_ms": 15,
      "created_at": "2026-12-21T09:15:03Z"
    }
  ]
}
```

### `GET /approvals` *(Endpoint Kritis 3 — Antrean Persetujuan HITL)*
Mendukung filter opsional `?project_id=proj-001&status=PENDING`.
```json
{
  "data": [
    {
      "id": "apr-201",
      "agent_run_id": "run-201",
      "project_id": "proj-001",
      "project_title": "Website Company Profile & Menu Kopi",
      "client_name": "Nadia Kusuma",
      "gate_type": "GATE_2_SCOPE_DRIFT",
      "status": "PENDING",
      "proposed_payload": {
        "change_request_id": "cr-201",
        "verdict": "OUT_OF_SCOPE",
        "confidence_score": 0.965,
        "matched_clause_codes": ["SC-01", "SC-02"],
        "reasoning_summary": "Fitur katalog dinamis & ongkir di luar kesepakatan 4 halaman statis.",
        "diff_payload": {
          "agreed_scope": "4 halaman statis (Home, Tentang, Menu, Kontak)",
          "requested_addition": "Halaman katalog produk + integrasi cek ongkir otomatis"
        },
        "recommended_fee_idr": 2500000,
        "recommended_extra_days": 4
      },
      "final_payload": null,
      "decision_note": null,
      "decided_at": null,
      "created_at": "2026-12-21T09:15:03Z"
    }
  ]
}
```

### `POST /approvals/:id/decide`
- **Request Body (Contoh Gate 2):**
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

---

## 4. Pembayaran & Portal Klien (Tanpa Login)
### `POST /webhooks/payment` & `POST /invoices/:id/sync`
Memperbarui status tagihan menjadi `PAID`, menerbitkan `RECEIPT_PDF`, dan memutasi klausul kontrak baru jika `invoice_type === "CHANGE_ORDER"`.

### `GET /portal/:token` *(Endpoint Kritis 4 — Portal Klien Magic Link)*
```json
{
  "freelancer": {
    "full_name": "Raka Pratama",
    "brand_name": "Raka Studio Digital"
  },
  "project": {
    "id": "proj-001",
    "title": "Website Company Profile & Menu Kopi",
    "client_name": "Nadia Kusuma",
    "client_company": "Kopi Nusantara Sintetis",
    "status": "ACTIVE",
    "total_value_idr": 5000000,
    "max_revisions": 2,
    "used_revisions": 1,
    "sow_accepted_at": "2026-12-15T10:30:00Z",
    "sow_accepted_by": "Nadia Kusuma"
  },
  "clauses": [
    {
      "clause_code": "SC-01",
      "clause_type": "IN_SCOPE",
      "title": "4 Halaman Website Statis",
      "description": "Home, Tentang Kami, Menu Kopi, dan Kontak",
      "subtotal_idr": 5000000,
      "source_type": "INITIAL_SOW"
    }
  ],
  "milestones": [
    {
      "id": "ms-01",
      "sequence_no": 1,
      "title": "DP & Wireframe",
      "deliverable_desc": "Desain UI Figma 4 halaman",
      "due_date": "2026-12-20",
      "percentage": 50.0,
      "amount_idr": 2500000,
      "status": "PAID",
      "deliverable_url": "[https://figma.com/file/demo-kopi](https://figma.com/file/demo-kopi)",
      "approved_at": "2026-12-19T14:00:00Z"
    }
  ],
  "invoices": [
    {
      "id": "inv-01",
      "invoice_number": "INV-202612-001",
      "invoice_type": "DEPOSIT",
      "amount_idr": 2500000,
      "status": "PAID",
      "due_date": "2026-12-17",
      "payment_link_url": "[https://app.sandbox.midtrans.com/payment-links/demo-001](https://app.sandbox.midtrans.com/payment-links/demo-001)",
      "paid_at": "2026-12-15T11:00:00Z"
    }
  ],
  "documents": [
    {
      "id": "doc-01",
      "doc_type": "SOW_PDF",
      "file_name": "SOW_Website_Kopi_Nusantara_v1.pdf",
      "storage_url": "http://localhost:8000/storage/SOW_Website_Kopi_Nusantara_v1.pdf"
    }
  ],
  "change_requests": [
    {
      "id": "cr-201",
      "raw_message": "Mas Raka, sekalian tambahin halaman katalog & cek ongkir ya.",
      "status": "AWAITING_HITL",
      "created_at": "2026-12-21T09:15:00Z"
    }
  ]
}
```

### `POST /portal/:token/accept-sow`
- **Request Body:** `{ "accepted_by": "Nadia Kusuma" }`

### `POST /portal/:token/change-requests`
- **Request Body:** `{ "raw_message": "Tolong tambahkan fitur tracking kurir ya." }`
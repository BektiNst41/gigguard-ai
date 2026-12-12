CREATE EXTENSION IF NOT EXISTS "pgcrypto";

CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email TEXT UNIQUE NOT NULL,
  full_name TEXT NOT NULL,
  role_title TEXT NOT NULL,
  brand_name TEXT,
  is_demo BOOLEAN DEFAULT FALSE,
  demo_session_id TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE rate_card_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  category TEXT NOT NULL,
  service_name TEXT NOT NULL,
  unit_type TEXT CHECK (unit_type IN ('HOUR','PAGE','DELIVERABLE','REVISION')) NOT NULL,
  unit_price_idr BIGINT NOT NULL CHECK (unit_price_idr >= 0),
  default_hours NUMERIC(6,2) DEFAULT 1,
  description TEXT
);

CREATE TABLE projects (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  client_name TEXT NOT NULL,
  client_email TEXT NOT NULL,
  client_company TEXT,
  raw_brief_text TEXT NOT NULL,
  status TEXT CHECK (status IN ('DRAFT','AWAITING_CLIENT','ACTIVE','COMPLETED','CANCELLED')) DEFAULT 'DRAFT',
  total_value_idr BIGINT DEFAULT 0,
  max_revisions INT DEFAULT 2,
  used_revisions INT DEFAULT 0,
  client_portal_token TEXT UNIQUE NOT NULL,
  sow_accepted_at TIMESTAMPTZ,
  sow_accepted_by TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE contract_clauses (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id UUID REFERENCES projects(id) ON DELETE CASCADE,
  clause_code TEXT NOT NULL,
  clause_type TEXT CHECK (clause_type IN ('IN_SCOPE','OUT_OF_SCOPE','REVISION_RULE','PAYMENT_TERM')) NOT NULL,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  rate_card_item_id UUID REFERENCES rate_card_items(id),
  quantity NUMERIC(8,2) DEFAULT 1,
  subtotal_idr BIGINT DEFAULT 0,
  source_type TEXT CHECK (source_type IN ('INITIAL_SOW','CHANGE_ORDER')) DEFAULT 'INITIAL_SOW',
  is_active BOOLEAN DEFAULT TRUE,
  version INT DEFAULT 1
);

CREATE TABLE milestones (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id UUID REFERENCES projects(id) ON DELETE CASCADE,
  sequence_no INT NOT NULL,
  title TEXT NOT NULL,
  deliverable_desc TEXT,
  due_date DATE NOT NULL,
  percentage NUMERIC(5,2) NOT NULL,
  amount_idr BIGINT NOT NULL,
  status TEXT CHECK (status IN ('PENDING','IN_PROGRESS','SUBMITTED','APPROVED','PAID')) DEFAULT 'PENDING',
  deliverable_url TEXT,
  approved_at TIMESTAMPTZ
);

CREATE TABLE change_requests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id UUID REFERENCES projects(id) ON DELETE CASCADE,
  source TEXT CHECK (source IN ('CLIENT_PORTAL','WHATSAPP_PASTE')) NOT NULL,
  raw_message TEXT NOT NULL,
  status TEXT CHECK (status IN (
    'PENDING_AUDIT','IN_SCOPE_ACCEPTED','AWAITING_HITL',
    'CHANGE_ORDER_SENT','GOODWILL_WAIVED','REJECTED','PAID_AND_ADDED'
  )) DEFAULT 'PENDING_AUDIT',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE agent_runs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id UUID REFERENCES projects(id) ON DELETE CASCADE,
  user_id UUID REFERENCES users(id),
  workflow_type TEXT CHECK (workflow_type IN ('BRIEF_TO_SOW','SCOPE_DRIFT_AUDIT','PAYMENT_REMINDER')) NOT NULL,
  trigger_entity_id UUID,
  status TEXT CHECK (status IN ('RUNNING','PAUSED_FOR_HITL','COMPLETED','FAILED','CANCELLED')) DEFAULT 'RUNNING',
  checkpoint_state JSONB DEFAULT '{}'::jsonb,
  error_message TEXT,
  started_at TIMESTAMPTZ DEFAULT NOW(),
  completed_at TIMESTAMPTZ
);

CREATE TABLE scope_audits (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  change_request_id UUID UNIQUE REFERENCES change_requests(id) ON DELETE CASCADE,
  agent_run_id UUID REFERENCES agent_runs(id),
  verdict TEXT CHECK (verdict IN ('IN_SCOPE','AMBIGUOUS','OUT_OF_SCOPE')) NOT NULL,
  confidence_score NUMERIC(4,3) NOT NULL,
  matched_clause_codes JSONB DEFAULT '[]'::jsonb,
  reasoning_summary TEXT NOT NULL,
  diff_payload JSONB NOT NULL,
  recommended_items JSONB DEFAULT '[]'::jsonb,
  recommended_fee_idr BIGINT DEFAULT 0,
  recommended_extra_days INT DEFAULT 0,
  human_decision TEXT CHECK (human_decision IN ('SEND_CHANGE_ORDER','WAIVE_GOODWILL','REJECT_POLITELY')),
  final_fee_idr BIGINT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE invoices (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id UUID REFERENCES projects(id) ON DELETE CASCADE,
  milestone_id UUID REFERENCES milestones(id),
  change_request_id UUID REFERENCES change_requests(id),
  invoice_number TEXT UNIQUE NOT NULL,
  invoice_type TEXT CHECK (invoice_type IN ('DEPOSIT','MILESTONE','CHANGE_ORDER')) NOT NULL,
  amount_idr BIGINT NOT NULL,
  status TEXT CHECK (status IN ('DRAFT','SENT','PAID','OVERDUE','CANCELLED')) DEFAULT 'DRAFT',
  due_date DATE NOT NULL,
  pg_provider TEXT DEFAULT 'MIDTRANS_SANDBOX',
  pg_external_id TEXT UNIQUE,
  payment_link_url TEXT,
  paid_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE documents (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id UUID REFERENCES projects(id) ON DELETE CASCADE,
  related_entity_id UUID,
  doc_type TEXT CHECK (doc_type IN ('SOW_PDF','CHANGE_ORDER_PDF','INVOICE_PDF','RECEIPT_PDF','MILESTONE_ICS')) NOT NULL,
  version INT DEFAULT 1,
  file_name TEXT NOT NULL,
  storage_url TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE agent_tool_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  agent_run_id UUID REFERENCES agent_runs(id) ON DELETE CASCADE,
  step_order INT NOT NULL,
  step_type TEXT CHECK (step_type IN ('DECOMPOSE','TOOL_CALL','TOOL_RESULT','HITL_PAUSE','HITL_RESUME')) NOT NULL,
  tool_name TEXT NOT NULL,
  input_payload JSONB DEFAULT '{}'::jsonb,
  output_payload JSONB DEFAULT '{}'::jsonb,
  status TEXT CHECK (status IN ('SUCCESS','ERROR')) DEFAULT 'SUCCESS',
  latency_ms INT DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE approval_tasks (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  agent_run_id UUID REFERENCES agent_runs(id) ON DELETE CASCADE,
  project_id UUID REFERENCES projects(id) ON DELETE CASCADE,
  gate_type TEXT CHECK (gate_type IN ('GATE_1_SOW_APPROVAL','GATE_2_SCOPE_DRIFT','GATE_3_REMINDER')) NOT NULL,
  status TEXT CHECK (status IN ('PENDING','APPROVED','EDITED_AND_APPROVED','REJECTED')) DEFAULT 'PENDING',
  proposed_payload JSONB NOT NULL,
  final_payload JSONB,
  decision_note TEXT,
  decided_by UUID REFERENCES users(id),
  decided_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW()
);
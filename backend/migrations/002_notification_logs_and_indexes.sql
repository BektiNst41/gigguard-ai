-- Tabel ke-13: Audit Log Notifikasi Email
CREATE TABLE IF NOT EXISTS notification_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  channel TEXT DEFAULT 'EMAIL',
  recipient TEXT NOT NULL,
  subject TEXT NOT NULL,
  provider_msg_id TEXT,
  status TEXT CHECK (status IN ('SENT','FAILED')) NOT NULL,
  sent_at TIMESTAMPTZ DEFAULT NOW()
);

-- 6 Indeks Performa
CREATE INDEX IF NOT EXISTS idx_projects_user ON projects(user_id);
CREATE INDEX IF NOT EXISTS idx_clauses_project_active ON contract_clauses(project_id, is_active);
CREATE INDEX IF NOT EXISTS idx_agent_logs_run_order ON agent_tool_logs(agent_run_id, step_order);
CREATE INDEX IF NOT EXISTS idx_approvals_project_status ON approval_tasks(project_id, status);
CREATE INDEX IF NOT EXISTS idx_invoices_project ON invoices(project_id);
CREATE INDEX IF NOT EXISTS idx_users_demo_cleanup ON users(is_demo, created_at);
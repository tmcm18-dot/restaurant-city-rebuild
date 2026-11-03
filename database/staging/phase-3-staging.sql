-- Restaurant City Rebuild — Phase 3 raw import staging.
-- Raw rows are retained verbatim as JSONB before canonical promotion.
CREATE SCHEMA IF NOT EXISTS rc2;

CREATE TABLE IF NOT EXISTS rc2.import_batches (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  batch_key TEXT NOT NULL UNIQUE,
  started_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  completed_at TIMESTAMPTZ,
  batch_status TEXT NOT NULL DEFAULT 'loading'
    CHECK (batch_status IN ('loading','completed','failed','validated')),
  importer_version TEXT NOT NULL,
  source_commit TEXT,
  expected_files INTEGER NOT NULL DEFAULT 0 CHECK (expected_files >= 0),
  imported_files INTEGER NOT NULL DEFAULT 0 CHECK (imported_files >= 0),
  imported_rows BIGINT NOT NULL DEFAULT 0 CHECK (imported_rows >= 0),
  error_count BIGINT NOT NULL DEFAULT 0 CHECK (error_count >= 0),
  manifest JSONB NOT NULL DEFAULT '{}'::jsonb,
  notes TEXT
);

CREATE TABLE IF NOT EXISTS rc2.import_sources (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  batch_id BIGINT NOT NULL REFERENCES rc2.import_batches(id) ON DELETE CASCADE,
  source_path TEXT NOT NULL,
  source_sha256 CHAR(64) NOT NULL,
  source_bytes BIGINT NOT NULL CHECK (source_bytes >= 0),
  row_count BIGINT NOT NULL DEFAULT 0 CHECK (row_count >= 0),
  header JSONB NOT NULL,
  source_encoding TEXT NOT NULL DEFAULT 'utf-8',
  import_status TEXT NOT NULL DEFAULT 'loaded'
    CHECK (import_status IN ('loaded','warning','failed')),
  UNIQUE(batch_id, source_path)
);

CREATE TABLE IF NOT EXISTS rc2.import_rows (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  batch_id BIGINT NOT NULL REFERENCES rc2.import_batches(id) ON DELETE CASCADE,
  import_source_id BIGINT NOT NULL REFERENCES rc2.import_sources(id) ON DELETE CASCADE,
  source_path TEXT NOT NULL,
  source_row_number BIGINT NOT NULL CHECK (source_row_number >= 2),
  row_sha256 CHAR(64) NOT NULL,
  raw_data JSONB NOT NULL,
  validation_status TEXT NOT NULL DEFAULT 'staged'
    CHECK (validation_status IN ('staged','valid','warning','rejected','promoted')),
  validation_messages JSONB NOT NULL DEFAULT '[]'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(batch_id, source_path, source_row_number),
  UNIQUE(batch_id, source_path, row_sha256, source_row_number)
);

CREATE INDEX IF NOT EXISTS idx_import_rows_source
  ON rc2.import_rows(batch_id, source_path, source_row_number);
CREATE INDEX IF NOT EXISTS idx_import_rows_validation
  ON rc2.import_rows(batch_id, validation_status);

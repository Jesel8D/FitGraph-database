-- PostgreSQL 16. Ejecutar solo en una base nueva destinada a FitGraph 3.
BEGIN;
CREATE TABLE usuarios (
  id uuid PRIMARY KEY,
  alias text NOT NULL CHECK (length(btrim(alias)) BETWEEN 1 AND 80),
  id_usuario_grafo text UNIQUE CHECK (id_usuario_grafo IS NULL OR length(btrim(id_usuario_grafo)) > 0),
  activo boolean NOT NULL DEFAULT true,
  creado_en timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE sesiones_realizadas (
  id uuid PRIMARY KEY,
  usuario_id uuid NOT NULL REFERENCES usuarios(id) ON DELETE RESTRICT,
  id_sesion_planificada_grafo text CHECK (id_sesion_planificada_grafo IS NULL OR length(btrim(id_sesion_planificada_grafo)) > 0),
  realizada_en timestamptz NOT NULL,
  estado text NOT NULL DEFAULT 'pendiente' CHECK (estado IN ('pendiente','completada','error','anulada')),
  creado_en timestamptz NOT NULL DEFAULT now(),
  actualizado_en timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX sesiones_usuario_fecha_idx ON sesiones_realizadas (usuario_id, realizada_en DESC);
CREATE INDEX sesiones_estado_idx ON sesiones_realizadas (estado) WHERE estado IN ('pendiente','error');
-- Outbox inicial para coordinación futura; el servicio todavía no existe.
CREATE TABLE operaciones_persistencia (
  id uuid PRIMARY KEY,
  sesion_id uuid NOT NULL REFERENCES sesiones_realizadas(id) ON DELETE RESTRICT,
  clave_idempotencia text NOT NULL UNIQUE CHECK (length(btrim(clave_idempotencia)) BETWEEN 1 AND 200),
  tipo text NOT NULL CHECK (tipo IN ('crear_bitacora','actualizar_bitacora','anular_bitacora')),
  hash_solicitud text NOT NULL CHECK (hash_solicitud ~ '^[0-9a-f]{64}$'),
  payload jsonb NOT NULL CHECK (jsonb_typeof(payload) = 'object'),
  estado text NOT NULL DEFAULT 'pendiente' CHECK (estado IN ('pendiente','completada','error')),
  intentos integer NOT NULL DEFAULT 0 CHECK (intentos >= 0),
  error_codigo text,
  creado_en timestamptz NOT NULL DEFAULT now(),
  actualizado_en timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX operaciones_sesion_idx ON operaciones_persistencia (sesion_id);
CREATE INDEX operaciones_pendientes_idx ON operaciones_persistencia (creado_en) WHERE estado IN ('pendiente','error');
COMMIT;

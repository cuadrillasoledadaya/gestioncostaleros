-- ==============================================================================
-- MIGRACIÓN 03: AÑADIR COLUMNA EMAIL
-- Fecha: 12-02-2026
-- ==============================================================================

ALTER TABLE public.costaleros 
ADD COLUMN IF NOT EXISTS email TEXT;

-- Comentario para documentación
COMMENT ON COLUMN public.costaleros.email IS 'Email de contacto del costalero';

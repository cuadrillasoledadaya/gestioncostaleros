-- ==============================================================================
-- MIGRACIÓN 02: AÑADIR COLUMNA AÑO DE INGRESO
-- Fecha: 12-02-2026
-- ==============================================================================

ALTER TABLE public.costaleros 
ADD COLUMN IF NOT EXISTS ano_ingreso INTEGER;

-- Comentario para documentación
COMMENT ON COLUMN public.costaleros.ano_ingreso IS 'Año en que el costalero ingresó en la cuadrilla';

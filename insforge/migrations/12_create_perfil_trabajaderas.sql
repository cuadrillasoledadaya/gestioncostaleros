-- ==============================================================================
-- MIGRACIÓN 12: PERFIL DE TRABAJADERAS (DATOS PALIO)
-- Fecha: 12-02-2026
-- Descripción: Crea la tabla para almacenar las alturas ideales por trabajadera.
-- ==============================================================================

-- 1. Crear tabla perfil_trabajaderas
CREATE TABLE IF NOT EXISTS public.perfil_trabajaderas (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    temporada_id UUID NOT NULL,
    trabajadera INTEGER NOT NULL,
    altura_cm NUMERIC NOT NULL,
    created_at TIMESTAMPTZ DEFAULT now(),

    CONSTRAINT perfil_trabajaderas_temporada_id_fkey FOREIGN KEY (temporada_id) REFERENCES public.temporadas(id) ON DELETE CASCADE,
    CONSTRAINT perfil_trabajaderas_unique_trabajadera UNIQUE (temporada_id, trabajadera)
);

-- 2. Habilitar RLS
ALTER TABLE public.perfil_trabajaderas ENABLE ROW LEVEL SECURITY;

-- 3. Políticas de Seguridad (Modo Dios Simplificado)
DROP POLICY IF EXISTS "perfil_trabajaderas_god_mode" ON public.perfil_trabajaderas;

CREATE POLICY "perfil_trabajaderas_final" ON public.perfil_trabajaderas
FOR ALL TO authenticated USING (true) 
WITH CHECK (
    -- Opción A: Es el Superadmin directamente (Email)
    EXISTS (SELECT 1 FROM auth.users WHERE id = auth.uid() AND email = 'proyectoszipi@gmail.com')
    OR
    -- Opción B: Tiene rol de admin en la tabla costaleros
    EXISTS (SELECT 1 FROM public.costaleros WHERE user_id = auth.uid() AND rol IN ('superadmin', 'capataz', 'auxiliar'))
);

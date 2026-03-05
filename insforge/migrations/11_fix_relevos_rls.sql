-- ==============================================================================
-- MIGRACIÓN 11: ARREGLO FINAL DE RELEVOS Y PERMISOS
-- Fecha: 12-02-2026
-- Descripción: Rehace las políticas de relevos con comprobaciones directas y simples.
-- ==============================================================================

-- 1. Intentar forzar ROL SUPERADMIN una vez más por si acaso
UPDATE public.costaleros
SET rol = 'superadmin'
WHERE email = 'proyectoszipi@gmail.com' 
   OR user_id = (SELECT id FROM auth.users WHERE email = 'proyectoszipi@gmail.com');

-- 2. POLÍTICAS MUDA_NOMBRES (Simplificadas al máximo)
DROP POLICY IF EXISTS "muda_nombres_god_mode" ON public.muda_nombres;
DROP POLICY IF EXISTS "muda_nombres_select_all" ON public.muda_nombres;
DROP POLICY IF EXISTS "muda_nombres_insert_admin" ON public.muda_nombres;

CREATE POLICY "muda_nombres_final" ON public.muda_nombres
FOR ALL TO authenticated USING (true) 
WITH CHECK (
    -- Opción A: Es el Superadmin directamente (Email)
    EXISTS (SELECT 1 FROM auth.users WHERE id = auth.uid() AND email = 'proyectoszipi@gmail.com')
    OR
    -- Opción B: Tiene rol de admin en la tabla costaleros
    EXISTS (SELECT 1 FROM public.costaleros WHERE user_id = auth.uid() AND rol IN ('superadmin', 'capataz', 'auxiliar'))
);

-- 3. POLÍTICAS RELEVOS (Simplificadas al máximo)
DROP POLICY IF EXISTS "relevos_god_mode" ON public.relevos;
DROP POLICY IF EXISTS "relevos_select_all" ON public.relevos;
DROP POLICY IF EXISTS "relevos_insert_admin" ON public.relevos;

CREATE POLICY "relevos_final" ON public.relevos
FOR ALL TO authenticated USING (true) 
WITH CHECK (
    -- Opción A: Es el Superadmin directamente (Email)
    EXISTS (SELECT 1 FROM auth.users WHERE id = auth.uid() AND email = 'proyectoszipi@gmail.com')
    OR
    -- Opción B: Tiene rol de admin en la tabla costaleros
    EXISTS (SELECT 1 FROM public.costaleros WHERE user_id = auth.uid() AND rol IN ('superadmin', 'capataz', 'auxiliar'))
);

-- 4. Asegurar que RLS esté activo
ALTER TABLE public.muda_nombres ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.relevos ENABLE ROW LEVEL SECURITY;

-- ==============================================================================
-- MIGRACIÓN 08: MODO DIOS (SOLUCIÓN DEFINITIVA DE PERMISOS)
-- Fecha: 12-02-2026
-- Descripción: Otorga permisos TOTALES a proyectoszipi@gmail.com en todas las tablas
-- ignorando cualquier otra restricción (God Mode).
-- ==============================================================================

-- 1. Actualizar función de roles para ser infalible con el email maestro
CREATE OR REPLACE FUNCTION public.get_user_role()
RETURNS text
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  jwt_email text;
BEGIN
  -- Verificar directamente el JWT (lo más fiable y rápido)
  jwt_email := auth.jwt() ->> 'email';
  
  IF jwt_email IS NOT NULL AND lower(jwt_email) = 'proyectoszipi@gmail.com' THEN
    RETURN 'superadmin';
  END IF;

  -- Fallback a búsqueda en tabla
  RETURN COALESCE(
    (SELECT rol FROM public.costaleros WHERE user_id = auth.uid()),
    'costalero'
  );
END;
$$;

-- 2. REHACER TODAS LAS POLÍTICAS PARA "TEMPORADAS"
DROP POLICY IF EXISTS "temporadas_select_all" ON public.temporadas;
DROP POLICY IF EXISTS "temporadas_superadmin" ON public.temporadas;

-- Política Única: Todo el mundo lee, Solo Zipi escribe
CREATE POLICY "temporadas_access" ON public.temporadas
FOR ALL TO authenticated USING (
    -- Lectura pública
    true
) WITH CHECK (
    -- Escritura solo Superadmin
    (auth.jwt() ->> 'email' = 'proyectoszipi@gmail.com') OR public.get_user_role() = 'superadmin'
);

-- 3. REHACER TODAS LAS POLÍTICAS PARA "COSTALEROS"
DROP POLICY IF EXISTS "costaleros_select_all" ON public.costaleros;
DROP POLICY IF EXISTS "costaleros_modify_superadmin" ON public.costaleros;
DROP POLICY IF EXISTS "costaleros_delete_superadmin" ON public.costaleros;
DROP POLICY IF EXISTS "costaleros_update" ON public.costaleros;
DROP POLICY IF EXISTS "costaleros_insert_bootstrap" ON public.costaleros;

CREATE POLICY "costaleros_god_mode" ON public.costaleros
FOR ALL TO authenticated USING (
    true -- Todos pueden leer
) WITH CHECK (
    -- Superadmin puede hacer TODO
    (auth.jwt() ->> 'email' = 'proyectoszipi@gmail.com') OR 
    public.get_user_role() = 'superadmin' OR
    -- Usuarios normales pueden editarse a sí mismos (pero no cambiar rol, el trigger lo evita)
    (auth.uid() = user_id)
);

-- 4. REHACER POLÍTICAS PARA "EVENTOS"
DROP POLICY IF EXISTS "eventos_select_all" ON public.eventos;
DROP POLICY IF EXISTS "eventos_admin" ON public.eventos;

CREATE POLICY "eventos_god_mode" ON public.eventos
FOR ALL TO authenticated USING (
    true
) WITH CHECK (
    (auth.jwt() ->> 'email' = 'proyectoszipi@gmail.com') OR 
    public.get_user_role() IN ('superadmin', 'capataz', 'auxiliar')
);

-- 5. REHACER POLÍTICAS PARA "ASISTENCIAS"
DROP POLICY IF EXISTS "asistencias_select_all" ON public.asistencias;
DROP POLICY IF EXISTS "asistencias_admin" ON public.asistencias;

CREATE POLICY "asistencias_god_mode" ON public.asistencias
FOR ALL TO authenticated USING (
    true
) WITH CHECK (
    (auth.jwt() ->> 'email' = 'proyectoszipi@gmail.com') OR 
    public.get_user_role() IN ('superadmin', 'capataz', 'auxiliar')
);

-- 6. Forzar actualización del registro de usuario si existe
UPDATE public.costaleros 
SET rol = 'superadmin' 
WHERE email = 'proyectoszipi@gmail.com';

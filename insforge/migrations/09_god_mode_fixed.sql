-- ==============================================================================
-- MIGRACIÓN 09: MODO DIOS CORREGIDO (SIN auth.jwt)
-- Fecha: 12-02-2026
-- Descripción: Otorga permisos TOTALES a proyectoszipi@gmail.com
-- usando consulta directa a auth.users en lugar de auth.jwt().
-- ==============================================================================

-- 1. FUNCIÓN SEGURA PARA DETECTAR AL JEFE
CREATE OR REPLACE FUNCTION public.is_boss()
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  current_email text;
BEGIN
  -- Buscamos el email directamente en la tabla de usuarios
  SELECT email INTO current_email FROM auth.users WHERE id = auth.uid();
  
  -- Si es el jefe, TRUE
  IF current_email IS NOT NULL AND lower(current_email) = 'proyectoszipi@gmail.com' THEN
    RETURN true;
  END IF;

  RETURN false;
END;
$$;

-- 2. FUNCIÓN DE ROL QUE USA LA NUEVA LÓGICA
CREATE OR REPLACE FUNCTION public.get_user_role()
RETURNS text
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  -- Si es el jefe, es superadmin SIEMPRE
  IF public.is_boss() THEN
    RETURN 'superadmin';
  END IF;

  -- Si no, buscar en la tabla costaleros
  RETURN COALESCE(
    (SELECT rol FROM public.costaleros WHERE user_id = auth.uid()),
    'costalero'
  );
END;
$$;

-- 3. REHACER TODAS LAS POLÍTICAS USANDO is_boss()

-- TEMPORADAS: Solo el jefe escribe, todos leen
DROP POLICY IF EXISTS "temporadas_access" ON public.temporadas;
DROP POLICY IF EXISTS "temporadas_god_mode" ON public.temporadas;

CREATE POLICY "temporadas_god_mode" ON public.temporadas
FOR ALL TO authenticated USING (true) 
WITH CHECK (
    public.is_boss() OR public.get_user_role() = 'superadmin'
);

-- COSTALEROS: El jefe hace todo
DROP POLICY IF EXISTS "costaleros_god_mode" ON public.costaleros;
DROP POLICY IF EXISTS "costaleros_insert_bootstrap" ON public.costaleros;

CREATE POLICY "costaleros_god_mode" ON public.costaleros
FOR ALL TO authenticated USING (true) 
WITH CHECK (
    public.is_boss() OR 
    public.get_user_role() = 'superadmin' OR
    (auth.uid() = user_id AND public.get_user_role() != 'superadmin') -- Auto-dición limitada
);

-- EVENTOS
DROP POLICY IF EXISTS "eventos_god_mode" ON public.eventos;
CREATE POLICY "eventos_god_mode" ON public.eventos
FOR ALL TO authenticated USING (true) 
WITH CHECK (
    public.is_boss() OR 
    public.get_user_role() IN ('superadmin', 'capataz', 'auxiliar')
);

-- ASISTENCIAS
DROP POLICY IF EXISTS "asistencias_god_mode" ON public.asistencias;
CREATE POLICY "asistencias_god_mode" ON public.asistencias
FOR ALL TO authenticated USING (true) 
WITH CHECK (
    public.is_boss() OR 
    public.get_user_role() IN ('superadmin', 'capataz', 'auxiliar')
);

-- REPERTORIOS
DROP POLICY IF EXISTS "repertorios_god_mode" ON public.repertorios;
CREATE POLICY "repertorios_god_mode" ON public.repertorios
FOR ALL TO authenticated USING (true) 
WITH CHECK (
    public.is_boss() OR 
    public.get_user_role() IN ('superadmin', 'capataz', 'auxiliar')
);

-- NOTIFICACIONES
DROP POLICY IF EXISTS "notificaciones_god_mode" ON public.notificaciones;
CREATE POLICY "notificaciones_god_mode" ON public.notificaciones
FOR ALL TO authenticated USING (true) 
WITH CHECK (
    public.is_boss() OR 
    public.get_user_role() IN ('superadmin', 'capataz', 'auxiliar')
);

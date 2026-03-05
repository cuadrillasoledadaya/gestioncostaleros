-- ==============================================================================
-- MIGRACIÓN 04: MEJORAR DETECCIÓN DE SUPERADMIN (BOOTSTRAP)
-- Fecha: 12-02-2026
-- ==============================================================================

-- Reemplazamos la función get_user_role para leer directamente de auth.users
-- Esto soluciona problemas si auth.jwt() no trae el email o el usuario aún no tiene registro en costaleros.

CREATE OR REPLACE FUNCTION public.get_user_role()
RETURNS text
LANGUAGE plpgsql
SECURITY DEFINER -- Permite leer tablas del sistema como auth.users
AS $$
DECLARE
  user_email text;
  db_role text;
BEGIN
  -- 1. Intentar obtener email del JWT (rápido)
  user_email := auth.jwt() ->> 'email';

  -- 2. Si falla, obtener directamente de auth.users (seguro)
  IF user_email IS NULL THEN
    SELECT email INTO user_email FROM auth.users WHERE id = auth.uid();
  END IF;

  -- 3. Verificar si es el Superadmin Hardcoded
  IF user_email IS NOT NULL AND lower(user_email) = 'proyectoszipi@gmail.com' THEN
    RETURN 'superadmin';
  END IF;

  -- 4. Buscar rol en tabla costaleros
  SELECT rol INTO db_role FROM public.costaleros WHERE user_id = auth.uid();
  
  RETURN COALESCE(db_role, 'costalero');
END;
$$;

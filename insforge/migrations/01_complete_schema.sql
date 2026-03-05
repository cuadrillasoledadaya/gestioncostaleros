-- ==============================================================================
-- MIGRACIÓN COMPLETA: SUPABASE → INSFORGE
-- Fecha: 12-02-2026
-- Proyecto: Gestión Costaleros - iCuadrilla
-- ==============================================================================

-- ==============================================================================
-- 1. CREAR TABLAS
-- ==============================================================================

-- Tabla: temporadas
CREATE TABLE IF NOT EXISTS public.temporadas (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    nombre TEXT NOT NULL,
    activa BOOLEAN DEFAULT false,
    created_at TIMESTAMPTZ DEFAULT now()
);

-- Tabla: costaleros
CREATE TABLE IF NOT EXISTS public.costaleros (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    nombre TEXT NOT NULL,
    apellidos TEXT NOT NULL,
    apodo TEXT,
    trabajadera INTEGER,
    puesto TEXT,
    altura NUMERIC,
    suplemento NUMERIC,
    qr_code TEXT,
    rol TEXT DEFAULT 'costalero',
    user_id UUID,
    email TEXT,
    ano_ingreso INTEGER,
    created_at TIMESTAMPTZ DEFAULT now(),
    CONSTRAINT costaleros_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id)
);

-- Tabla: eventos
CREATE TABLE IF NOT EXISTS public.eventos (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    titulo TEXT NOT NULL,
    tipo TEXT,
    fecha_inicio TIMESTAMPTZ NOT NULL,
    fecha_fin TIMESTAMPTZ,
    ubicacion TEXT,
    estado TEXT DEFAULT 'pendiente',
    descripcion TEXT,
    temporada_id UUID,
    created_at TIMESTAMPTZ DEFAULT now(),
    CONSTRAINT eventos_temporada_id_fkey FOREIGN KEY (temporada_id) REFERENCES public.temporadas(id)
);

-- Tabla: asistencias (tabla de relación N:N)
CREATE TABLE IF NOT EXISTS public.asistencias (
    costalero_id UUID NOT NULL,
    evento_id UUID NOT NULL,
    estado TEXT DEFAULT 'ausente',
    PRIMARY KEY (costalero_id, evento_id),
    CONSTRAINT asistencias_costalero_id_fkey FOREIGN KEY (costalero_id) REFERENCES public.costaleros(id) ON DELETE CASCADE,
    CONSTRAINT asistencias_evento_id_fkey FOREIGN KEY (evento_id) REFERENCES public.eventos(id) ON DELETE CASCADE
);

-- Tabla: notificaciones
CREATE TABLE IF NOT EXISTS public.notificaciones (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    costalero_id UUID,
    titulo TEXT,
    mensaje TEXT,
    leido BOOLEAN DEFAULT false,
    created_at TIMESTAMPTZ DEFAULT now(),
    CONSTRAINT notificaciones_costalero_id_fkey FOREIGN KEY (costalero_id) REFERENCES public.costaleros(id) ON DELETE CASCADE
);

-- Tabla: repertorios
CREATE TABLE IF NOT EXISTS public.repertorios (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    evento_id UUID,
    marcha TEXT,
    autor TEXT,
    orden INTEGER,
    created_at TIMESTAMPTZ DEFAULT now(),
    CONSTRAINT repertorios_evento_id_fkey FOREIGN KEY (evento_id) REFERENCES public.eventos(id) ON DELETE CASCADE
);

-- ==============================================================================
-- 2. HABILITAR RLS
-- ==============================================================================

ALTER TABLE public.costaleros ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.eventos ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.asistencias ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notificaciones ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.repertorios ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.temporadas ENABLE ROW LEVEL SECURITY;

-- ==============================================================================
-- 3. FUNCIÓN HELPER: Detecta SUPERADMIN por email
-- ==============================================================================

CREATE OR REPLACE FUNCTION public.get_user_role()
RETURNS text
LANGUAGE sql
SECURITY DEFINER
AS $$
  SELECT 
    CASE 
      -- 🚨 IMPORTANTE: Email del superadmin
      WHEN auth.jwt() ->> 'email' = 'proyectoszipi@gmail.com' THEN 'superadmin'
      ELSE COALESCE(
        (SELECT rol FROM public.costaleros WHERE user_id = auth.uid()),
        'costalero'
      )
    END;
$$;

-- ==============================================================================
-- 4. POLÍTICAS RLS: TEMPORADAS (EXCLUSIVO SUPERADMIN)
-- ==============================================================================

DROP POLICY IF EXISTS "temporadas_select_all" ON public.temporadas;
DROP POLICY IF EXISTS "temporadas_superadmin" ON public.temporadas;

CREATE POLICY "temporadas_select_all" ON public.temporadas
FOR SELECT TO authenticated USING (true);

CREATE POLICY "temporadas_superadmin" ON public.temporadas
FOR ALL TO authenticated USING (
  public.get_user_role() = 'superadmin'
);

-- ==============================================================================
-- 5. POLÍTICAS RLS: COSTALEROS
-- ==============================================================================

DROP POLICY IF EXISTS "costaleros_select_all" ON public.costaleros;
DROP POLICY IF EXISTS "costaleros_modify_superadmin" ON public.costaleros;
DROP POLICY IF EXISTS "costaleros_delete_superadmin" ON public.costaleros;
DROP POLICY IF EXISTS "costaleros_update" ON public.costaleros;

-- Lectura: Todos
CREATE POLICY "costaleros_select_all" ON public.costaleros
FOR SELECT TO authenticated USING (true);

-- Insert: Solo SUPERADMIN
CREATE POLICY "costaleros_modify_superadmin" ON public.costaleros
FOR INSERT TO authenticated WITH CHECK (
  public.get_user_role() = 'superadmin'
);

-- Delete: Solo SUPERADMIN
CREATE POLICY "costaleros_delete_superadmin" ON public.costaleros
FOR DELETE TO authenticated USING (
  public.get_user_role() = 'superadmin'
);

-- Update: Superadmin, Capataz/Auxiliar, o propio usuario
CREATE POLICY "costaleros_update" ON public.costaleros
FOR UPDATE TO authenticated USING (
  public.get_user_role() = 'superadmin' 
  OR public.get_user_role() IN ('capataz', 'auxiliar')
  OR auth.uid() = user_id
);

-- ==============================================================================
-- 6. TRIGGER: Protege cambios de rol (solo superadmin)
-- ==============================================================================

CREATE OR REPLACE FUNCTION public.prevent_role_change_non_superadmin()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.rol IS DISTINCT FROM OLD.rol THEN
    IF public.get_user_role() != 'superadmin' THEN
      RAISE EXCEPTION 'Solo el Superadmin puede cambiar roles.';
    END IF;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_protect_roles ON public.costaleros;
CREATE TRIGGER trg_protect_roles
BEFORE UPDATE ON public.costaleros
FOR EACH ROW
EXECUTE FUNCTION public.prevent_role_change_non_superadmin();

-- ==============================================================================
-- 7. POLÍTICAS RLS: EVENTOS
-- ==============================================================================

DROP POLICY IF EXISTS "eventos_select_all" ON public.eventos;
DROP POLICY IF EXISTS "eventos_admin" ON public.eventos;

CREATE POLICY "eventos_select_all" ON public.eventos
FOR SELECT TO authenticated USING (true);

CREATE POLICY "eventos_admin" ON public.eventos
FOR ALL TO authenticated USING (
  public.get_user_role() IN ('superadmin', 'capataz', 'auxiliar')
);

-- ==============================================================================
-- 8. POLÍTICAS RLS: ASISTENCIAS
-- ==============================================================================

DROP POLICY IF EXISTS "asistencias_select_all" ON public.asistencias;
DROP POLICY IF EXISTS "asistencias_admin" ON public.asistencias;

CREATE POLICY "asistencias_select_all" ON public.asistencias
FOR SELECT TO authenticated USING (true);

CREATE POLICY "asistencias_admin" ON public.asistencias
FOR ALL TO authenticated USING (
  public.get_user_role() IN ('superadmin', 'capataz', 'auxiliar')
);

-- ==============================================================================
-- 9. POLÍTICAS RLS: REPERTORIOS
-- ==============================================================================

DROP POLICY IF EXISTS "repertorios_select_all" ON public.repertorios;
DROP POLICY IF EXISTS "repertorios_admin" ON public.repertorios;

CREATE POLICY "repertorios_select_all" ON public.repertorios
FOR SELECT TO authenticated USING (true);

CREATE POLICY "repertorios_admin" ON public.repertorios
FOR ALL TO authenticated USING (
  public.get_user_role() IN ('superadmin', 'capataz', 'auxiliar')
);

-- ==============================================================================
-- 10. POLÍTICAS RLS: NOTIFICACIONES
-- ==============================================================================

DROP POLICY IF EXISTS "notificaciones_select_own" ON public.notificaciones;
DROP POLICY IF EXISTS "notificaciones_insert_all" ON public.notificaciones;

CREATE POLICY "notificaciones_select_own" ON public.notificaciones
FOR SELECT TO authenticated USING (
  costalero_id IN (SELECT id FROM public.costaleros WHERE user_id = auth.uid())
  OR public.get_user_role() IN ('superadmin', 'capataz', 'auxiliar')
);

CREATE POLICY "notificaciones_insert_all" ON public.notificaciones
FOR INSERT TO authenticated WITH CHECK (true);

-- ==============================================================================
-- FIN DE LA MIGRACIÓN
-- ==============================================================================

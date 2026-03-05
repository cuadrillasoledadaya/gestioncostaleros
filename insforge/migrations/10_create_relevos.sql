-- ==============================================================================
-- MIGRACIÓN 10: SISTEMA DE RELEVOS (MUDAS)
-- Fecha: 12-02-2026
-- Descripción: Crea las tablas para gestionar los relevos (mudas) y asignaciones.
-- ==============================================================================

-- 1. Tabla: muda_nombres (Nombres de los relevos, ej: "Salida", "Campana")
CREATE TABLE IF NOT EXISTS public.muda_nombres (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    evento_id UUID NOT NULL,
    nombre TEXT NOT NULL,
    orden INTEGER DEFAULT 1,
    created_at TIMESTAMPTZ DEFAULT now(),
    CONSTRAINT muda_nombres_evento_id_fkey FOREIGN KEY (evento_id) REFERENCES public.eventos(id) ON DELETE CASCADE
);

-- 2. Tabla: relevos (Asignaciones de costaleros a huecos)
CREATE TABLE IF NOT EXISTS public.relevos (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    evento_id UUID NOT NULL,
    muda_id UUID NOT NULL,
    costalero_id UUID,          -- Puede ser NULL si queremos ocupar el hueco sin asignar (o borrar)
    trabajadera INTEGER NOT NULL,
    posicion INTEGER NOT NULL,
    suplemento NUMERIC,
    created_at TIMESTAMPTZ DEFAULT now(),
    
    CONSTRAINT relevos_evento_id_fkey FOREIGN KEY (evento_id) REFERENCES public.eventos(id) ON DELETE CASCADE,
    CONSTRAINT relevos_muda_id_fkey FOREIGN KEY (muda_id) REFERENCES public.muda_nombres(id) ON DELETE CASCADE,
    CONSTRAINT relevos_costalero_id_fkey FOREIGN KEY (costalero_id) REFERENCES public.costaleros(id) ON DELETE SET NULL,
    
    -- Restricción ÚNICA para el "upsert" del frontend (Evita duplicados en el mismo hueco)
    CONSTRAINT relevos_hueco_unico UNIQUE (evento_id, muda_id, trabajadera, posicion)
);

-- 3. HABILITAR RLS
ALTER TABLE public.muda_nombres ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.relevos ENABLE ROW LEVEL SECURITY;

-- 4. POLÍTICAS "MODO DIOS" (Iguales a las anteriores)

-- Políticas para muda_nombres
CREATE POLICY "muda_nombres_god_mode" ON public.muda_nombres
FOR ALL TO authenticated USING (
    true -- Todos leen
) WITH CHECK (
    -- Solo admins escriben
    public.is_boss() OR 
    public.get_user_role() IN ('superadmin', 'capataz', 'auxiliar')
);

-- Políticas para relevos
CREATE POLICY "relevos_god_mode" ON public.relevos
FOR ALL TO authenticated USING (
    true -- Todos leen
) WITH CHECK (
    -- Solo admins escriben
    public.is_boss() OR 
    public.get_user_role() IN ('superadmin', 'capataz', 'auxiliar')
);

-- ==============================================================================
-- MIGRACIÓN 05: POLÍTICA DE BOOTSTRAP (PRIMER USUARIO)
-- Fecha: 12-02-2026
-- ==============================================================================

-- Eliminamos la política anterior que puede estar fallando
DROP POLICY IF EXISTS "costaleros_modify_superadmin" ON public.costaleros;

-- Creamos una política más permisiva para el primer registro
CREATE POLICY "costaleros_insert_bootstrap" ON public.costaleros
FOR INSERT TO authenticated WITH CHECK (
    -- 1. Permitir si la tabla está VACÍA (Primer registro = Superadmin)
    (NOT EXISTS (SELECT 1 FROM public.costaleros LIMIT 1))
    
    OR
    
    -- 2. Permitir si la función detecta superadmin (para casos posteriores)
    public.get_user_role() = 'superadmin'
);

-- Comentario:
-- Esta política permite que EL PRIMER usuario se registre sin restricciones.
-- Una vez que exista al menos un costalero, volverá a requerir ser superadmin.
-- Como tú eres el primero, esto te dejará pasar.

-- ==============================================================================
-- MIGRACIÓN 07: CONCEDER ROL SUPERADMIN POR EMAIL
-- Fecha: 12-02-2026
-- Descripción: Fuerza el rol 'superadmin' para el usuario específico.
-- ==============================================================================

UPDATE public.costaleros
SET rol = 'superadmin'
WHERE email = 'proyectoszipi@gmail.com' 
   OR user_id = (SELECT id FROM auth.users WHERE email = 'proyectoszipi@gmail.com');

-- Verificación (opcional)
-- SELECT * FROM public.costaleros WHERE rol = 'superadmin';

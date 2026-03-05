-- ==============================================================================
-- MIGRACIÓN 06: POBLAR COSTALEROS DE PRUEBA
-- Fecha: 12-02-2026
-- Descripción: Inserta 9 costaleros dummy sin email/usuario asociado.
-- ==============================================================================

INSERT INTO public.costaleros (nombre, apellidos, apodo, trabajadera, puesto, altura, suplemento, ano_ingreso, email) VALUES
('Manuel', 'García López', 'Lolo', 1, 'Patero Izq', 1.72, NULL, 2015, NULL),
('Antonio', 'Rodríguez Pérez', 'Toni', 1, 'Fijador Der', 1.73, 0.5, 2018, NULL),
('José', 'Martínez Sánchez', 'Joselito', 2, 'Costero Izq', 1.75, NULL, 2020, NULL),
('Francisco', 'Hernández Ruiz', 'Kiko', 2, 'Corriente', 1.74, NULL, 2019, NULL),
('David', 'González Díaz', 'Davilillo', 3, 'Corriente', 1.76, 1.0, 2021, NULL),
('Juan', 'Pérez García', 'Juanito', 4, 'Fijador Izq', 1.78, NULL, 2016, NULL),
('Javier', 'Sánchez Martínez', 'Javi', 5, 'Costero Der', 1.80, NULL, 2022, NULL),
('Carlos', 'Romero Muñoz', 'Charlie', 6, 'Patero Der', 1.82, 0.5, 2017, NULL),
('Miguel', 'Alvarez Torres', 'Mike', 7, 'Corriente', 1.85, NULL, 2023, NULL);

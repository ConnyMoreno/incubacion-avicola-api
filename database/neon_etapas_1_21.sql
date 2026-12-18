-- Ejecutar una sola vez en Neon Console (PostgreSQL).
-- Actualiza los intervalos que ya existen e inserta los que falten.
BEGIN;

WITH etapas(descripcion, dia_inicio, dia_fin, temperatura_min, temperatura_max,
            humedad_min, humedad_max) AS (
    VALUES
        ('Desarrollo inicial', 1, 6, 36.2, 38.2, 55, 60),
        ('Desarrollo embrionario', 7, 12, 36.2, 38.2, 50, 60),
        ('Desarrollo avanzado', 13, 17, 36.2, 38.2, 50, 60),
        ('Preparación para el nacimiento', 18, 19, 36.2, 38.2, 80, 85),
        ('Eclosión', 20, 21, 36.2, 38.2, 80, 85)
)
UPDATE public.parametros_por_dia AS p
SET descripcion = e.descripcion,
    temperatura_min = e.temperatura_min,
    temperatura_max = e.temperatura_max,
    humedad_min = e.humedad_min,
    humedad_max = e.humedad_max
FROM etapas AS e
WHERE p.dia_inicio = e.dia_inicio AND p.dia_fin = e.dia_fin;

INSERT INTO public.parametros_por_dia
    (descripcion, dia_inicio, dia_fin, temperatura_min, temperatura_max,
     humedad_min, humedad_max)
SELECT e.descripcion, e.dia_inicio, e.dia_fin, e.temperatura_min,
       e.temperatura_max, e.humedad_min, e.humedad_max
FROM (VALUES
    ('Desarrollo inicial', 1, 6, 36.2, 38.2, 55, 60),
    ('Desarrollo embrionario', 7, 12, 36.2, 38.2, 50, 60),
    ('Desarrollo avanzado', 13, 17, 36.2, 38.2, 50, 60),
    ('Preparación para el nacimiento', 18, 19, 36.2, 38.2, 80, 85),
    ('Eclosión', 20, 21, 36.2, 38.2, 80, 85)
) AS e(descripcion, dia_inicio, dia_fin, temperatura_min, temperatura_max,
       humedad_min, humedad_max)
WHERE NOT EXISTS (
    SELECT 1 FROM public.parametros_por_dia AS p
    WHERE p.dia_inicio = e.dia_inicio AND p.dia_fin = e.dia_fin
);

UPDATE public.configuracion_alertas
SET alertas_activas = TRUE,
    notificacion_app = TRUE,
    fecha_actualizacion = CURRENT_TIMESTAMP
WHERE id_incubadora = 1;

INSERT INTO public.configuracion_alertas
    (id_incubadora, alertas_activas, notificacion_app, alerta_sonora, fecha_actualizacion)
SELECT 1, TRUE, TRUE, FALSE, CURRENT_TIMESTAMP
WHERE NOT EXISTS (
    SELECT 1 FROM public.configuracion_alertas WHERE id_incubadora = 1
);

COMMIT;

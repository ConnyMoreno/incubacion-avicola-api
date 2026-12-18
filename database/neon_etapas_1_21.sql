-- Normaliza las etapas existentes en Neon a rangos consecutivos de los días 1–21.
-- Usa las filas 3 y 4 del esquema existente y agrega las tres filas intermedias
-- que faltan. No elimina datos de la tabla.
BEGIN;

-- Reubica primero las filas heredadas para evitar duplicados de intervalos.
UPDATE public.parametros_por_dia
SET dia_inicio = 16, dia_fin = 17
WHERE id_parametro = 3;

UPDATE public.parametros_por_dia
SET dia_inicio = 21, dia_fin = 21
WHERE id_parametro = 4;

INSERT INTO public.parametros_por_dia
    (descripcion, dia_inicio, dia_fin, temperatura_min, temperatura_max,
     humedad_min, humedad_max)
SELECT etapa.descripcion, etapa.dia_inicio, etapa.dia_fin,
       36.2, 38.2, etapa.humedad_min, etapa.humedad_max
FROM (VALUES
    ('Desarrollo avanzado (días 13 al 15)', 13, 15, 50, 60),
    ('Preparación para el nacimiento (días 18 al 19)', 18, 19, 80, 85),
    ('Eclosión inicial (día 20)', 20, 20, 80, 85)
) AS etapa(descripcion, dia_inicio, dia_fin, humedad_min, humedad_max)
WHERE NOT EXISTS (
    SELECT 1 FROM public.parametros_por_dia AS actual
    WHERE actual.dia_inicio = etapa.dia_inicio
      AND actual.dia_fin = etapa.dia_fin
);

WITH etapas(descripcion, dia_inicio, dia_fin, humedad_min, humedad_max) AS (
    VALUES
        ('Desarrollo inicial (días 1 al 6)', 1, 6, 55, 60),
        ('Desarrollo embrionario (días 7 al 12)', 7, 12, 50, 60),
        ('Desarrollo avanzado (días 13 al 15)', 13, 15, 50, 60),
        ('Desarrollo final (días 16 al 17)', 16, 17, 50, 60),
        ('Preparación para el nacimiento (días 18 al 19)', 18, 19, 80, 85),
        ('Eclosión inicial (día 20)', 20, 20, 80, 85),
        ('Eclosión final (día 21)', 21, 21, 80, 85)
)
UPDATE public.parametros_por_dia AS actual
SET descripcion = etapa.descripcion,
    temperatura_min = 36.2,
    temperatura_max = 38.2,
    humedad_min = etapa.humedad_min,
    humedad_max = etapa.humedad_max
FROM etapas AS etapa
WHERE actual.dia_inicio = etapa.dia_inicio
  AND actual.dia_fin = etapa.dia_fin;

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

-- Verifica que los siete intervalos cubran el día 1 al 21 sin cruces.
SELECT id_parametro, dia_inicio, dia_fin, temperatura_min, temperatura_max,
       humedad_min, humedad_max, descripcion
FROM public.parametros_por_dia
ORDER BY dia_inicio;

SELECT id_incubadora, alertas_activas, notificacion_app, alerta_sonora
FROM public.configuracion_alertas
WHERE id_incubadora = 1;

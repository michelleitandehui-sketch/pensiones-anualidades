-- ============================================================
-- Datos de prueba: 7 afiliados (6 jubilados y 1 activo), 3 planes,
-- 14 aportaciones, 6 anualidades y 12 pagos de pensión (mayo y
-- junio de 2026). Los mismos datos están en ./data/ en formato CSV.
-- Las pensiones se calcularon en Python con i = 4%:
-- pension_anual = saldo_acumulado / factor_add, donde factor_add es
-- ä_x (vitalicia) o ä_{x:20} (temporal a 20 años).
-- Ver verificacion/resultados.md
-- Ejecución: mysql -u root -p PENSIONES_DB < sql/02_datos.sql
-- ============================================================
USE PENSIONES_DB;

INSERT INTO AFILIADOS (afiliado_id, nombre_completo, fecha_nacimiento, fecha_ingreso, salario_mensual, saldo_fondo, estado) VALUES
    (1, 'Elena Patricia Gómez Ruiz', '1961-03-15', '1995-01-01', 28000.0, 1850000.0, 'JUBILADO'),
    (2, 'Miguel Ángel Torres León', '1956-07-20', '1990-06-01', 35000.0, 2400000.0, 'JUBILADO'),
    (3, 'Rosa María Delgado Cruz', '1963-11-10', '2000-02-01', 22000.0, 1200000.0, 'JUBILADO'),
    (4, 'José Luis Herrera Ortiz', '1959-02-28', '1992-04-01', 30000.0, 1600000.0, 'JUBILADO'),
    (5, 'Ana Sofía Castillo Vega', '1960-09-05', '2005-08-01', 18000.0, 950000.0, 'JUBILADO'),
    (6, 'Carlos Daniel Fuentes Mora', '1958-12-12', '1998-10-01', 26000.0, 1450000.0, 'JUBILADO'),
    (7, 'Laura Isabel Sánchez Prado', '1975-06-18', '2010-03-01', 24000.0, 420000.0, 'ACTIVO');

INSERT INTO PLANES_PENSION (plan_id, nombre_plan, edad_jubilacion, tasa_aportacion, tipo_renta, tasa_interes) VALUES
    (1, 'PLAN_BASICO_65', 65, 0.08, 'VITALICIA', 0.04),
    (2, 'PLAN_INTERMEDIO_60', 60, 0.1, 'TEMPORAL_20', 0.04),
    (3, 'PLAN_PREMIUM_65', 65, 0.12, 'VITALICIA', 0.04);

INSERT INTO APORTACIONES (aportacion_id, afiliado_id, fecha_aportacion, monto, tipo_aportacion) VALUES
    (1, 1, '2018-06-01', 650000.0, 'ORDINARIA'),
    (2, 1, '2023-06-01', 700000.0, 'ORDINARIA'),
    (3, 2, '2015-06-01', 900000.0, 'ORDINARIA'),
    (4, 2, '2019-06-01', 850000.0, 'VOLUNTARIA'),
    (5, 3, '2018-11-01', 450000.0, 'ORDINARIA'),
    (6, 3, '2022-11-01', 400000.0, 'ORDINARIA'),
    (7, 4, '2015-03-01', 600000.0, 'ORDINARIA'),
    (8, 4, '2018-03-01', 550000.0, 'VOLUNTARIA'),
    (9, 5, '2020-09-01', 350000.0, 'ORDINARIA'),
    (10, 5, '2024-09-01', 300000.0, 'ORDINARIA'),
    (11, 6, '2019-01-01', 550000.0, 'ORDINARIA'),
    (12, 6, '2023-01-01', 500000.0, 'VOLUNTARIA'),
    (13, 7, '2020-03-01', 150000.0, 'ORDINARIA'),
    (14, 7, '2024-03-01', 180000.0, 'ORDINARIA');

INSERT INTO ANUALIDADES (anualidad_id, afiliado_id, plan_id, edad_jubilacion, fecha_inicio, saldo_acumulado, factor_add, pension_anual, pension_mensual, tipo_renta) VALUES
    (1, 1, 1, 65, '2026-03-01', 1850000.0, 12.7323, 145299.36, 12108.28, 'VITALICIA'),
    (2, 2, 3, 65, '2021-07-01', 2400000.0, 12.7323, 188496.47, 15708.04, 'VITALICIA'),
    (3, 3, 2, 60, '2023-11-01', 1200000.0, 12.3014, 97550.2, 8129.18, 'TEMPORAL_20'),
    (4, 4, 2, 60, '2019-03-01', 1600000.0, 12.3014, 130066.94, 10838.91, 'TEMPORAL_20'),
    (5, 5, 1, 65, '2025-09-01', 950000.0, 12.7323, 74613.18, 6217.77, 'VITALICIA'),
    (6, 6, 3, 65, '2024-01-01', 1450000.0, 12.7323, 113883.28, 9490.27, 'VITALICIA');

INSERT INTO PAGOS_PENSION (pago_id, anualidad_id, fecha_pago, monto_pagado, estatus) VALUES
    (1, 1, '2026-05-01', 12108.28, 'PAGADO'),
    (2, 1, '2026-06-01', 12108.28, 'PAGADO'),
    (3, 2, '2026-05-01', 15708.04, 'PAGADO'),
    (4, 2, '2026-06-01', 15708.04, 'PAGADO'),
    (5, 3, '2026-05-01', 8129.18, 'PAGADO'),
    (6, 3, '2026-06-01', 8129.18, 'PAGADO'),
    (7, 4, '2026-05-01', 10838.91, 'PAGADO'),
    (8, 4, '2026-06-01', 10838.91, 'PAGADO'),
    (9, 5, '2026-05-01', 6217.77, 'PAGADO'),
    (10, 5, '2026-06-01', 6217.77, 'PAGADO'),
    (11, 6, '2026-05-01', 9490.27, 'PAGADO'),
    (12, 6, '2026-06-01', 9490.27, 'PAGADO');

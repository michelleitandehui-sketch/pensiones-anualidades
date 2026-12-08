-- ============================================================
-- 15 consultas de análisis — PENSIONES_DB
-- Ejecución: mysql -u root -p PENSIONES_DB < sql/03_consultas.sql
-- Los resultados esperados están en verificacion/resultados.md
-- ============================================================
USE PENSIONES_DB;

-- Consulta 1: Afiliados jubilados ordenados por edad (edad al 2026-06-30)
SELECT afiliado_id, nombre_completo,
    TIMESTAMPDIFF(YEAR, fecha_nacimiento, '2026-06-30') AS edad_actual,
    salario_mensual, saldo_fondo
FROM AFILIADOS
WHERE estado = 'JUBILADO'
ORDER BY edad_actual DESC;

-- Consulta 2: Saldo total y pensionados por plan
SELECT pl.nombre_plan AS Plan, COUNT(an.anualidad_id) AS Num_Pensionados,
    SUM(an.saldo_acumulado) AS Saldo_Total,
    SUM(an.pension_anual) AS Pension_Anual_Total
FROM PLANES_PENSION pl
LEFT JOIN ANUALIDADES an ON pl.plan_id = an.plan_id
GROUP BY pl.plan_id, pl.nombre_plan
ORDER BY Saldo_Total DESC;

-- Consulta 3: Aportaciones por afiliado vs. saldo (rendimiento acumulado)
SELECT a.nombre_completo AS Afiliado,
    SUM(ap.monto) AS Aportaciones_Totales,
    a.saldo_fondo AS Saldo_Fondo,
    ROUND(a.saldo_fondo - SUM(ap.monto), 2) AS Rendimiento_Acumulado
FROM AFILIADOS a
JOIN APORTACIONES ap ON a.afiliado_id = ap.afiliado_id
GROUP BY a.afiliado_id, a.nombre_completo, a.saldo_fondo
ORDER BY Rendimiento_Acumulado DESC;

-- Consulta 4: Pensión mensual por afiliado y plan
SELECT a.nombre_completo AS Afiliado, pl.nombre_plan AS Plan,
    an.edad_jubilacion AS Edad_Jubilacion, an.saldo_acumulado AS Saldo,
    an.factor_add AS Factor_Add, an.pension_mensual AS Pension_Mensual
FROM ANUALIDADES an
JOIN AFILIADOS a ON an.afiliado_id = a.afiliado_id
JOIN PLANES_PENSION pl ON an.plan_id = pl.plan_id
ORDER BY Pension_Mensual DESC;

-- Consulta 5: Pagos de pensión en mayo y junio de 2026 por afiliado
SELECT a.nombre_completo AS Afiliado, COUNT(pg.pago_id) AS Num_Pagos,
    SUM(pg.monto_pagado) AS Total_Pagado_May_Jun
FROM PAGOS_PENSION pg
JOIN ANUALIDADES an ON pg.anualidad_id = an.anualidad_id
JOIN AFILIADOS a ON an.afiliado_id = a.afiliado_id
GROUP BY a.afiliado_id, a.nombre_completo
ORDER BY Total_Pagado_May_Jun DESC;

-- Consulta 6: Afiliados con saldo de fondo mayor a $1,500,000
SELECT afiliado_id, nombre_completo, saldo_fondo, estado
FROM AFILIADOS
WHERE saldo_fondo > 1500000
ORDER BY saldo_fondo DESC;

-- Consulta 7: Tasa de reemplazo (pensión anual / salario anual)
SELECT a.nombre_completo AS Afiliado,
    an.pension_anual AS Pension_Anual,
    ROUND(a.salario_mensual * 12, 2) AS Salario_Anual,
    ROUND((an.pension_anual / (a.salario_mensual * 12)) * 100, 2) AS Tasa_Reemplazo_Pct
FROM ANUALIDADES an
JOIN AFILIADOS a ON an.afiliado_id = a.afiliado_id
ORDER BY Tasa_Reemplazo_Pct DESC;

-- Consulta 8: Pensión promedio por plan
SELECT pl.nombre_plan AS Plan, COUNT(*) AS Num_Pensionados,
    ROUND(AVG(an.pension_mensual), 2) AS Pension_Mensual_Promedio,
    ROUND(AVG(an.pension_anual), 2) AS Pension_Anual_Promedio
FROM ANUALIDADES an
JOIN PLANES_PENSION pl ON an.plan_id = pl.plan_id
GROUP BY pl.plan_id, pl.nombre_plan
ORDER BY Pension_Mensual_Promedio DESC;

-- Consulta 9: Aportaciones por tipo (ordinaria vs. voluntaria)
SELECT tipo_aportacion AS Tipo, COUNT(*) AS Num_Aportaciones,
    SUM(monto) AS Monto_Total, ROUND(AVG(monto), 2) AS Monto_Promedio
FROM APORTACIONES
GROUP BY tipo_aportacion
ORDER BY Monto_Total DESC;

-- Consulta 10: Top 3 de pensiones mensuales más altas
SELECT a.nombre_completo AS Afiliado, pl.nombre_plan AS Plan,
    an.pension_mensual AS Pension_Mensual
FROM ANUALIDADES an
JOIN AFILIADOS a ON an.afiliado_id = a.afiliado_id
JOIN PLANES_PENSION pl ON an.plan_id = pl.plan_id
ORDER BY an.pension_mensual DESC
LIMIT 3;

-- Consulta 11: Pagos de pensión por mes
SELECT DATE_FORMAT(fecha_pago, '%Y-%m') AS Mes, COUNT(*) AS Num_Pagos,
    SUM(monto_pagado) AS Total_Pagado
FROM PAGOS_PENSION
GROUP BY DATE_FORMAT(fecha_pago, '%Y-%m')
ORDER BY Mes ASC;

-- Consulta 12: Afiliados activos sin anualidad todavía
SELECT a.afiliado_id, a.nombre_completo AS Afiliado, a.saldo_fondo AS Saldo_Fondo
FROM AFILIADOS a
WHERE a.afiliado_id NOT IN (SELECT afiliado_id FROM ANUALIDADES);

-- Consulta 13: Jubilados antes de 2024 y desde 2024
SELECT CASE
    WHEN fecha_inicio < '2024-01-01' THEN 'Antes de 2024'
    ELSE 'Desde 2024'
  END AS Grupo,
  COUNT(*) AS Num_Pensionados, SUM(pension_anual) AS Pension_Anual_Total
FROM ANUALIDADES
GROUP BY Grupo
ORDER BY Grupo;

-- Consulta 14: Saldo restante después de los pagos de mayo y junio de 2026
SELECT a.nombre_completo AS Afiliado, an.saldo_acumulado AS Saldo_Inicial,
    COALESCE(SUM(pg.monto_pagado), 0) AS Pagado_May_Jun,
    ROUND(an.saldo_acumulado - COALESCE(SUM(pg.monto_pagado), 0), 2) AS Saldo_Restante
FROM ANUALIDADES an
JOIN AFILIADOS a ON an.afiliado_id = a.afiliado_id
LEFT JOIN PAGOS_PENSION pg ON an.anualidad_id = pg.anualidad_id
GROUP BY a.afiliado_id, a.nombre_completo, an.saldo_acumulado
ORDER BY Saldo_Restante DESC;

-- Consulta 15: Resumen general de todo el sistema
SELECT
    (SELECT COUNT(*) FROM AFILIADOS) AS Total_Afiliados,
    (SELECT COUNT(*) FROM AFILIADOS WHERE estado = 'JUBILADO') AS Jubilados,
    (SELECT COUNT(*) FROM ANUALIDADES) AS Anualidades_Activas,
    (SELECT ROUND(SUM(saldo_fondo), 2) FROM AFILIADOS) AS Saldo_Total_Fondo,
    (SELECT ROUND(SUM(pension_anual), 2) FROM ANUALIDADES) AS Pension_Anual_Total,
    (SELECT ROUND(SUM(monto_pagado), 2) FROM PAGOS_PENSION) AS Pagos_May_Jun_2026;

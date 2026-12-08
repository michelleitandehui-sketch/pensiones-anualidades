-- ============================================================
-- Índices, vistas y procedimientos — PENSIONES_DB
-- Ejecución: mysql -u root -p PENSIONES_DB < sql/04_vistas_procedimientos.sql
-- ============================================================
USE PENSIONES_DB;

-- Índices para acelerar búsquedas frecuentes
CREATE INDEX idx_aportaciones_afiliado ON APORTACIONES(afiliado_id, fecha_aportacion);
CREATE INDEX idx_anualidades_plan ON ANUALIDADES(plan_id, fecha_inicio);
CREATE INDEX idx_pagos_fecha ON PAGOS_PENSION(anualidad_id, fecha_pago);

-- Vista 1: Resumen de pensiones por afiliado
CREATE OR REPLACE VIEW VW_RESUMEN_PENSIONES AS
SELECT a.afiliado_id, a.nombre_completo AS afiliado, pl.nombre_plan,
    an.edad_jubilacion, an.saldo_acumulado, an.factor_add,
    an.pension_anual, an.pension_mensual,
    ROUND((an.pension_anual / (a.salario_mensual * 12)) * 100, 2) AS tasa_reemplazo_pct
FROM ANUALIDADES an
JOIN AFILIADOS a ON an.afiliado_id = a.afiliado_id
JOIN PLANES_PENSION pl ON an.plan_id = pl.plan_id;

-- Vista 2: Aportaciones acumuladas por afiliado
CREATE OR REPLACE VIEW VW_APORTACIONES_POR_AFILIADO AS
SELECT a.afiliado_id, a.nombre_completo AS afiliado,
    SUM(ap.monto) AS aportaciones_totales, a.saldo_fondo,
    ROUND(a.saldo_fondo - SUM(ap.monto), 2) AS rendimiento_acumulado
FROM AFILIADOS a
JOIN APORTACIONES ap ON a.afiliado_id = ap.afiliado_id
GROUP BY a.afiliado_id, a.nombre_completo, a.saldo_fondo;

-- Consultas rápidas usando las vistas:
-- SELECT * FROM VW_RESUMEN_PENSIONES ORDER BY pension_mensual DESC;
-- SELECT * FROM VW_APORTACIONES_POR_AFILIADO ORDER BY rendimiento_acumulado DESC;

DELIMITER //

-- Procedimiento 1: Registrar una aportación y actualizar el saldo del fondo
CREATE PROCEDURE SP_RegistrarAportacion(
    IN p_afiliado_id INT, IN p_fecha DATE, IN p_monto DECIMAL(15,2), IN p_tipo VARCHAR(20)
)
BEGIN
    DECLARE v_existe INT;
    DECLARE v_error_msg VARCHAR(255);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        GET DIAGNOSTICS CONDITION 1 v_error_msg = MESSAGE_TEXT;
        SELECT CONCAT('ERROR (ROLLBACK ejecutado): ', v_error_msg) AS Resultado;
    END;
    START TRANSACTION;
    SELECT COUNT(*) INTO v_existe FROM AFILIADOS WHERE afiliado_id = p_afiliado_id;
    IF v_existe = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El afiliado indicado no existe';
    END IF;
    IF p_monto <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El monto de la aportación debe ser mayor que cero';
    END IF;
    INSERT INTO APORTACIONES (afiliado_id, fecha_aportacion, monto, tipo_aportacion)
    VALUES (p_afiliado_id, p_fecha, p_monto, p_tipo);
    UPDATE AFILIADOS SET saldo_fondo = saldo_fondo + p_monto WHERE afiliado_id = p_afiliado_id;
    COMMIT;
    SELECT CONCAT('ÉXITO (COMMIT): Aportación de $', p_monto, ' registrada.') AS Resultado;
END //

-- Procedimiento 2: Pagar la pensión mensual de una anualidad
CREATE PROCEDURE SP_PagarPensionMensual(
    IN p_anualidad_id INT, IN p_fecha DATE
)
BEGIN
    DECLARE v_pension DECIMAL(12,2);
    DECLARE v_error_msg VARCHAR(255);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        GET DIAGNOSTICS CONDITION 1 v_error_msg = MESSAGE_TEXT;
        SELECT CONCAT('ERROR (ROLLBACK): ', v_error_msg) AS Resultado;
    END;
    START TRANSACTION;
    SELECT pension_mensual INTO v_pension FROM ANUALIDADES WHERE anualidad_id = p_anualidad_id;
    IF v_pension IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La anualidad indicada no existe';
    END IF;
    INSERT INTO PAGOS_PENSION (anualidad_id, fecha_pago, monto_pagado, estatus)
    VALUES (p_anualidad_id, p_fecha, v_pension, 'PAGADO');
    COMMIT;
    SELECT CONCAT('ÉXITO (COMMIT): Pensión de $', v_pension, ' pagada.') AS Resultado;
END //

DELIMITER ;

-- Ejemplos de uso:
-- CALL SP_RegistrarAportacion(7, '2026-07-01', 50000.00, 'VOLUNTARIA');
-- CALL SP_RegistrarAportacion(7, '2026-07-01', -1000.00, 'ORDINARIA'); -- Falla y hace ROLLBACK
-- CALL SP_PagarPensionMensual(1, '2026-07-01');

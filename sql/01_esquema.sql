-- ============================================================
-- Sistema de Gestión de Pensiones y Anualidades
-- Base de datos: PENSIONES_DB  |  MySQL 8.0
-- Autora: Michelle Itandehui Fuentes Zavala
-- UMSNH, 5.º semestre, Sección 1
-- Tasa de interés: i = 4% (v = 0.961538)
-- Tabla de mortalidad: la misma que en seguros-vida:
-- qx = 0.0008 * exp(0.085*(x-30)), q100 = 1, l30 = 100,000.
-- Ejecución: mysql -u root -p < sql/01_esquema.sql
-- ============================================================
CREATE DATABASE IF NOT EXISTS PENSIONES_DB
    CHARACTER SET utf8mb4 COLLATE utf8mb4_spanish_ci;
USE PENSIONES_DB;

-- Tabla 1: Afiliados
CREATE TABLE AFILIADOS (
    afiliado_id INT AUTO_INCREMENT PRIMARY KEY,
    nombre_completo VARCHAR(120) NOT NULL,
    fecha_nacimiento DATE NOT NULL,
    fecha_ingreso DATE NOT NULL,
    salario_mensual DECIMAL(12,2) NOT NULL CHECK (salario_mensual > 0),
    saldo_fondo DECIMAL(15,2) NOT NULL CHECK (saldo_fondo >= 0),
    estado ENUM('ACTIVO', 'JUBILADO') DEFAULT 'ACTIVO'
);

-- Tabla 2: Planes de pensión
CREATE TABLE PLANES_PENSION (
    plan_id INT AUTO_INCREMENT PRIMARY KEY,
    nombre_plan VARCHAR(60) NOT NULL UNIQUE,
    edad_jubilacion INT NOT NULL CHECK (edad_jubilacion BETWEEN 55 AND 70),
    tasa_aportacion DECIMAL(4,2) NOT NULL CHECK (tasa_aportacion BETWEEN 0 AND 0.30),
    tipo_renta ENUM('VITALICIA', 'TEMPORAL_20') NOT NULL,
    tasa_interes DECIMAL(4,2) NOT NULL CHECK (tasa_interes BETWEEN 0 AND 0.20)
);

-- Tabla 3: Aportaciones
CREATE TABLE APORTACIONES (
    aportacion_id INT AUTO_INCREMENT PRIMARY KEY,
    afiliado_id INT NOT NULL,
    fecha_aportacion DATE NOT NULL,
    monto DECIMAL(15,2) NOT NULL CHECK (monto > 0),
    tipo_aportacion ENUM('ORDINARIA', 'VOLUNTARIA') NOT NULL DEFAULT 'ORDINARIA',
    FOREIGN KEY (afiliado_id) REFERENCES AFILIADOS(afiliado_id) ON DELETE CASCADE
);

-- Tabla 4: Anualidades (pensión calculada al jubilarse)
CREATE TABLE ANUALIDADES (
    anualidad_id INT AUTO_INCREMENT PRIMARY KEY,
    afiliado_id INT NOT NULL,
    plan_id INT NOT NULL,
    edad_jubilacion INT NOT NULL CHECK (edad_jubilacion BETWEEN 55 AND 70),
    fecha_inicio DATE NOT NULL,
    saldo_acumulado DECIMAL(15,2) NOT NULL CHECK (saldo_acumulado > 0),
    factor_add DECIMAL(8,4) NOT NULL,
    pension_anual DECIMAL(12,2) NOT NULL CHECK (pension_anual > 0),
    pension_mensual DECIMAL(12,2) NOT NULL CHECK (pension_mensual > 0),
    tipo_renta ENUM('VITALICIA', 'TEMPORAL_20') NOT NULL,
    FOREIGN KEY (afiliado_id) REFERENCES AFILIADOS(afiliado_id) ON DELETE RESTRICT,
    FOREIGN KEY (plan_id) REFERENCES PLANES_PENSION(plan_id) ON DELETE RESTRICT,
    UNIQUE KEY uq_afiliado_anualidad (afiliado_id)
);

-- Tabla 5: Pagos de pensión
CREATE TABLE PAGOS_PENSION (
    pago_id INT AUTO_INCREMENT PRIMARY KEY,
    anualidad_id INT NOT NULL,
    fecha_pago DATE NOT NULL,
    monto_pagado DECIMAL(12,2) NOT NULL CHECK (monto_pagado > 0),
    estatus ENUM('PAGADO', 'PENDIENTE', 'RECHAZADO') DEFAULT 'PAGADO',
    FOREIGN KEY (anualidad_id) REFERENCES ANUALIDADES(anualidad_id) ON DELETE CASCADE
);

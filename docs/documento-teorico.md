# Documento teórico y metodológico — Sistema de Gestión de Pensiones y Anualidades

**Autora:** Michelle Itandehui Fuentes Zavala, matrícula 1825847D
**Universidad:** Universidad Michoacana de San Nicolás de Hidalgo (UMSNH), Escuela de Estudios Superiores Interdisciplinarios, 5.º semestre, Sección 1
**Materia:** Administración y manejo de Bases de Datos
**Base de datos:** `PENSIONES_DB` (MySQL 8.0)

## 1. Por qué: problemática y contexto

Cuando una persona se jubila, deja de recibir su salario y empieza a vivir de lo que ahorró. La pregunta que decide si ese plan funciona es muy simple: ¿cuánto le toca al mes, y por cuánto tiempo le va a alcanzar? Si la pensión se calcula mal, el fondo se acaba antes de que la persona muera, o la pensión es tan baja que no le alcanza para vivir.

El problema es que esa mensualidad no se puede poner "a ojo": depende de cuánto ahorró, de cuántos años vivirá en promedio y de la tasa de interés. Por eso este proyecto une la base de datos con el cálculo actuarial de anualidades: el saldo acumulado se convierte en una renta usando el factor `ä_x` de la misma tabla de mortalidad del proyecto de seguros de vida.

## 2. Para qué: objetivo e impacto

**Objetivo general:** Diseñar e implementar en MySQL una base de datos normalizada para un fondo de pensiones, que registre aportaciones, calcule la pensión mensual de cada jubilado y controle los pagos.

**Objetivos específicos:**
1. Registrar afiliados, planes, aportaciones, anualidades y pagos sin duplicar información.
2. Calcular la pensión anual y mensual de cada jubilado con `pensión = saldo / ä_x`.
3. Medir el rendimiento acumulado del fondo (saldo − aportaciones) y la tasa de reemplazo (pensión anual / salario anual).
4. Controlar los pagos mensuales con transacciones, para que un pago no se registre dos veces ni por un monto incorrecto.

**Impacto:** el fondo sabe cuánto debe pagar al mes (en los datos de prueba, $62,492.45 MXN al mes entre los 6 jubilados), cuánto fondo queda después de pagar y qué afiliados tienen la pensión más baja respecto a su salario. La tasa de reemplazo va de 34.54% a 44.88%, un rango que se puede comparar con cualquier plan real.

## 3. Cómo: fundamento teórico

### 3.1 Anualidades
Una anualidad es una serie de pagos mientras la persona viva. Su valor presente actuarial con pagos anticipados es `ä_x`, y se calcula por recursión con la misma tabla de mortalidad del proyecto de seguros de vida (`q_x = 0.0008 · exp(0.085·(x−30))`, `q_100 = 1`, `l_30 = 100,000`), pero con tasa de interés `i = 4%` (`v = 0.961538`), que es la tasa de largo plazo que se usa para pensiones en este proyecto.

`ä_x = 1 + v·p_x·ä_{x+1}`, con `ä_100 = 1`.

Resultados: `ä_60 = 14.3720`, `ä_65 = 12.7323`, `ä_70 = 11.0342` a 4%. Para la renta temporal a 20 años se usa `ä_{x:20} = Σ v^k · _k p_x`: `ä_{60:20} = 12.3014`.

### 3.2 Pensión mensual
Si el saldo acumulado al jubilarse es `S` y el factor es `ä_x`, la pensión anual es:

`pensión anual = S / ä_x` , `pensión mensual = pensión anual / 12`

Ejemplos verificados: saldo $2,400,000 a los 65 años: $2,400,000 / 12.7323 = **$188,496.47** al año (**$15,708.04** al mes). Saldo $1,200,000 a los 60 años, temporal a 20 años: $1,200,000 / 12.3014 = **$97,550.20** al año (**$8,129.18** al mes). La pensión mensual guardada en la tabla `ANUALIDADES` es exactamente `pensión anual / 12`, redondeada a centavos.

### 3.3 Tasa de reemplazo y rendimiento
- **Tasa de reemplazo** = pensión anual / salario anual. Mide qué porcentaje del salario mantiene el jubilado. En los datos: afiliado 1: 43.24%, afiliado 2: 44.88%, afiliado 3: 36.95%, afiliado 4: 36.13%, afiliado 5: 34.54%, afiliado 6: 36.50%.
- **Rendimiento acumulado** = saldo del fondo − aportaciones totales. En todos los afiliados es positivo: por ejemplo, Elena Patricia Gómez Ruiz aportó $1,350,000 y su saldo es $1,850,000 (rendimiento $500,000).

### 3.4 Normalización hasta 3FN
- **1FN:** cada columna guarda un solo dato y cada tabla tiene su propio ID.
- **2FN:** las aportaciones y los pagos viven en sus propias tablas por afiliado y por anualidad, no repetidos en el afiliado.
- **3FN:** los datos del plan (edad de jubilación, tasa de aportación, tipo de renta) viven únicamente en `PLANES_PENSION`; si cambia un plan, se corrige en un solo lugar. La anualidad tiene `UNIQUE` por afiliado: un afiliado no puede tener dos pensiones a la vez.

## 4. Metodología paso a paso

1. **Análisis:** se definieron las entidades (afiliado, plan, aportación, anualidad, pago) y las preguntas: ¿cuánto aportó?, ¿cuánto rindió?, ¿cuánto le toca al mes?, ¿cuánto queda?
2. **Factores actuariales:** se calcularon `ä_x` a `i = 4%` por recursión hacia atrás desde los 100 años y `ä_{60:20}` por suma directa, con la misma tabla de mortalidad del proyecto de seguros de vida. Todo se calculó en Python antes de escribir un solo dato.
3. **Diseño:** diagrama entidad-relación y normalización hasta 3FN; 5 tablas con `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE` y `CHECK`.
4. **Implementación:** `sql/01_esquema.sql` crea la base y las tablas.
5. **Datos:** `sql/02_datos.sql` (y `./data/*.csv`) carga 7 afiliados (6 jubilados y 1 activo), 3 planes, 14 aportaciones, 6 anualidades y 12 pagos (mayo y junio de 2026). Las aportaciones son anteriores a la jubilación de cada afiliado y suman menos que su saldo, así que el rendimiento siempre es positivo.
6. **Análisis:** `sql/03_consultas.sql` tiene 15 consultas: jubilados por edad, saldo por plan, aportaciones vs. saldo, pensión por afiliado, pagos de mayo y junio, saldos mayores a $1,500,000, tasa de reemplazo, pensión promedio por plan, aportaciones por tipo, top 3 de pensiones, pagos por mes, activos sin anualidad, jubilados antes/desde 2024, saldo restante y resumen general.
7. **Optimización:** índices en las columnas más buscadas y 2 vistas (`VW_RESUMEN_PENSIONES` y `VW_APORTACIONES_POR_AFILIADO`).
8. **Transacciones:** 2 procedimientos con `START TRANSACTION`, `COMMIT` y `ROLLBACK`: registrar una aportación (y actualizar el saldo) y pagar la pensión mensual (con el monto exacto de la anualidad). Si el monto es negativo o el afiliado no existe, se hace `ROLLBACK`.
9. **Verificación:** pensiones, rendimientos, tasas de reemplazo y consultas se recalcularon en Python a partir de los CSV; ver `verificacion/resultados.md`.

## 5. Análisis de resultados y conclusiones

- Saldo total del fondo: **$9,870,000 MXN** entre 7 afiliados; pensión anual total: **$749,909.43 MXN** entre 6 jubilados.
- La pensión mensual más alta es la de Miguel Ángel Torres León (**$15,708.04**) y la más baja la de Ana Sofía Castillo Vega (**$6,217.77**), por la diferencia de saldo y de salario.
- Las aportaciones ordinarias suman $5,230,000 y las voluntarias $1,900,000 en total.
- **Conclusión 1:** la pensión depende sobre todo del saldo acumulado: a igual edad, quien ahorró más cobra más, y el factor `ä_x` hace que jubilarse más tarde (con menor `ä_x`) suba la pensión mensual.
- **Conclusión 2:** la renta temporal a 20 años da una pensión mensual mayor que la vitalicia con el mismo saldo a los 60 años, porque el fondo solo tiene que durar 20 años, no toda la vida.
- **Conclusión 3:** guardar el factor `ä_x` en la tabla `ANUALIDADES` hace auditable cada pensión: cualquiera puede dividir el saldo entre el factor y llegar al mismo número.
- **Limitación honesta:** las pensiones de este proyecto se calculan con una tabla de mortalidad de prueba y sin considerar inflación, gastos de administración ni aportaciones futuras de la afiliada activa; en un plan real, la pensión se recalcula cada año.

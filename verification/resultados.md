# Verificación — Sistema de Gestión de Pensiones y Anualidades

Cómo se verificó: los factores `ä_x` y `ä_{x:20}` a `i = 4%`, las pensiones anuales y mensuales, los rendimientos y las tasas de reemplazo se calcularon en Python (misma tabla de mortalidad que en seguros de vida) antes de escribir los datos. Las 15 consultas se recalcularon a partir de los archivos `./data/*.csv`.

## Pensiones por afiliado

| Afiliado | Edad jub. | Tipo | Saldo | Factor ä | Pensión anual | Pensión mensual |
|---|---|---|---|---|---|---|
| 1 | 65 | VITALICIA | $1,850,000 | 12.7323 | $145,299.36 | $12,108.28 |
| 2 | 65 | VITALICIA | $2,400,000 | 12.7323 | $188,496.47 | $15,708.04 |
| 3 | 60 | TEMPORAL_20 | $1,200,000 | 12.3014 | $97,550.20 | $8,129.18 |
| 4 | 60 | TEMPORAL_20 | $1,600,000 | 12.3014 | $130,066.94 | $10,838.91 |
| 5 | 65 | VITALICIA | $950,000 | 12.7323 | $74,613.18 | $6,217.77 |
| 6 | 65 | VITALICIA | $1,450,000 | 12.7323 | $113,883.28 | $9,490.27 |

Pensión anual total: **$749,909.43 MXN**. Pensión mensual total (6 jubilados): **$62,492.45 MXN**.

## Aportaciones vs. saldo (rendimiento)

| Afiliado | Aportaciones | Saldo | Rendimiento |
|---|---|---|---|
| 1 | $1,350,000 | $1,850,000 | $500,000 |
| 2 | $1,750,000 | $2,400,000 | $650,000 |
| 3 | $850,000 | $1,200,000 | $350,000 |
| 4 | $1,150,000 | $1,600,000 | $450,000 |
| 5 | $650,000 | $950,000 | $300,000 |
| 6 | $1,050,000 | $1,450,000 | $400,000 |
| 7 | $330,000 | $420,000 | $90,000 |

## Tasas de reemplazo

afiliado 1: 43.24%, afiliado 2: 44.88%, afiliado 3: 36.95%, afiliado 4: 36.13%, afiliado 5: 34.54%, afiliado 6: 36.50%. La más alta es la de Miguel Ángel Torres León (44.88%) y la más baja la de Ana Sofía Castillo Vega (34.54%).

## Resultados de las 15 consultas (resumen)

1. **Jubilados por edad al 2026-06-30:** el mayor es Miguel Ángel Torres León (69 años) y la menor Rosa María Delgado Cruz (62 años).
2. **Saldo por plan:** PLAN_PREMIUM_65: 2 pensionados, saldo $3,850,000; PLAN_BASICO_65: 2 pensionados, saldo $2,800,000; PLAN_INTERMEDIO_60: 2 pensionados, saldo $2,800,000.
3. **Aportaciones vs. saldo:** el rendimiento mayor es el de Miguel Ángel Torres León ($650,000) y el menor el de Laura Isabel Sánchez Prado ($90,000).
4. **Pensión mensual por afiliado:** la mayor es $15,708.04 (Miguel Ángel Torres León) y la menor $6,217.77 (Ana Sofía Castillo Vega).
5. **Pagos mayo-junio 2026:** cada jubilado recibió 2 pagos; el total mayor es el de Miguel Ángel Torres León ($31,416.08) y el menor el de Ana Sofía Castillo Vega ($12,435.54).
6. **Saldo mayor a $1,500,000:** Elena Patricia Gómez Ruiz ($1,850,000), Miguel Ángel Torres León ($2,400,000) y José Luis Herrera Ortiz ($1,600,000).
7. **Tasa de reemplazo:** ver tabla de arriba.
8. **Pensión promedio por plan:** PLAN_PREMIUM_65 $12,599.16/mes; PLAN_BASICO_65 $9,163.03/mes; PLAN_INTERMEDIO_60 $9,484.05/mes.
9. **Aportaciones por tipo:** ORDINARIA 11 aportaciones, $5,230,000; VOLUNTARIA 3 aportaciones, $1,900,000.
10. **Top 3 pensiones mensuales:** Miguel Ángel Torres León $15,708.04, Elena Patricia Gómez Ruiz $12,108.28, José Luis Herrera Ortiz $10,838.91.
11. **Pagos por mes:** mayo de 2026: 6 pagos, $62,492.45; junio de 2026: 6 pagos, $62,492.45.
12. **Activos sin anualidad:** Laura Isabel Sánchez Prado (saldo $420,000).
13. **Jubilados antes de 2024:** 3 pensionados (Miguel Ángel Torres León, Rosa María Delgado Cruz, José Luis Herrera Ortiz); desde 2024: 3 pensionados (Elena Patricia Gómez Ruiz, Ana Sofía Castillo Vega, Carlos Daniel Fuentes Mora).
14. **Saldo restante tras mayo-junio:** el mayor es Miguel Ángel Torres León ($2,368,583.92) y el menor Ana Sofía Castillo Vega ($937,564.46).
15. **Resumen general:** 7 afiliados, 6 jubilados, 6 anualidades, saldo total $9,870,000, pensión anual total $749,909.43, pagos mayo-junio $124,984.90.

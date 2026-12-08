# Sistema de Gestión de Pensiones y Anualidades

Base de datos en **MySQL 8.0** (`PENSIONES_DB`) para un fondo de pensiones: afiliados, planes, aportaciones, anualidades y pagos de pensión. La pensión se calcula con la fórmula actuarial de la anualidad: `pensión anual = saldo acumulado / ä_x`, con tasa de interés `i = 4%` y la misma tabla de mortalidad del proyecto de seguros de vida.

> Autora: **Michelle Itandehui Fuentes Zavala** — UMSNH, 5.º semestre, Sección 1, Administración y manejo de Bases de Datos.
> Este es el proyecto 3 de mi portafolio. Los otros dos son [gestion-riesgos-financieros](https://github.com/michelleitandehui-sketch/gestion-riesgos-financieros) y [seguros-vida-reservas-actuariales](https://github.com/michelleitandehui-sketch/seguros-vida-reservas-actuariales).

## Qué resuelve

- **Ahorro:** cuánto ha aportado cada afiliado y cuánto ha rendido su fondo (saldo − aportaciones).
- **Pensión:** cuánto le toca al mes a cada jubilado según su saldo, su edad de jubilación y el tipo de renta (vitalicia o temporal a 20 años).
- **Pagos:** qué se pagó cada mes y cuánto fondo queda después de pagar.
- **Tasa de reemplazo:** qué porcentaje de su último salario representa su pensión anual.

## Estructura del repositorio

```text
pensiones-anualidades/
├── README.md
├── docs/
│   └── documento-teorico.md       # por qué, para qué y cómo (fórmulas y metodología)
├── sql/
│   ├── 01_esquema.sql             # creación de la base y las 5 tablas
│   ├── 02_datos.sql               # datos de prueba (7 afiliados, 3 planes, 14 aportaciones, 6 anualidades, 12 pagos)
│   ├── 03_consultas.sql           # 15 consultas de análisis
│   └── 04_vistas_procedimientos.sql  # índices, 2 vistas y 2 procedimientos con transacciones
├── data/
│   ├── afiliados.csv
│   ├── planes_pension.csv
│   ├── aportaciones.csv
│   ├── anualidades.csv
│   └── pagos_pension.csv
└── verificacion/
    └── resultados.md              # resultados esperados, ya verificados en Python
```

## Requisitos

- MySQL 8.0 (o MariaDB 10.6+) y un cliente MySQL.
- No se necesita ninguna librería extra. Todas las rutas son relativas (`./sql/...`, `./data/...`).

Cómo ejecutarlo, paso a paso

```bash
cd pensiones-anualidades
mysql -u root -p < sql/01_esquema.sql
mysql -u root -p PENSIONES_DB < sql/02_datos.sql
mysql -u root -p PENSIONES_DB < sql/04_vistas_procedimientos.sql
mysql -u root -p PENSIONES_DB < sql/03_consultas.sql
```

Para probar los procedimientos:

```sql
USE PENSIONES_DB;
CALL SP_RegistrarAportacion(7, '2026-07-01', 50000.00, 'VOLUNTARIA');
CALL SP_RegistrarAportacion(7, '2026-07-01', -1000.00, 'ORDINARIA'); -- falla y hace ROLLBACK
CALL SP_PagarPensionMensual(1, '2026-07-01');
```

## Resultados principales (verificados)

| Dato | Valor |
|---|---|
| Afiliados | 7 (6 jubilados y 1 activo) |
| Saldo total del fondo | $9,870,000 MXN |
| Pensión anual total (6 jubilados) | $749,909.43 MXN |
| Pagos de mayo y junio de 2026 | $124,984.90 MXN |
| Tasa de reemplazo | Entre 34.54% y 44.88% según el afiliado |

Ejemplos: con saldo de $2,400,000 y `ä_65 = 12.7323` a 4%, la pensión anual es **$188,496.47** ($15,708.04 al mes). Con saldo de $1,200,000 a los 60 años en renta temporal a 20 años (`ä_{60:20} = 12.3014`), la pensión anual es **$97,550.20** ($8,129.18 al mes). Todos los valores están en [`verification/resultados.md`](verificacion/resultados.md) y en `data/anualidades.csv`, con el factor usado para que se puedan replicar.

## Diseño (resumen)

5 tablas en 3FN: un afiliado pertenece a un plan, hace varias aportaciones, tiene una anualidad al jubilarse y recibe pagos mensuales. El documento teórico en [`docs/documento-teorico.md`](docs/documento-teorico.md) explica las anualidades, la tasa de reemplazo y la metodología paso a paso.
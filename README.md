# EcoBarrio Circular — Base de datos relacional

**Red comunitaria de reciclaje y valorización de residuos**

![MySQL](https://img.shields.io/badge/MySQL-8.4.13-4479A1?logo=mysql&logoColor=white)
![SQL](https://img.shields.io/badge/Lenguaje-SQL-334155)
![Motor](https://img.shields.io/badge/Motor-InnoDB-15803D)
![Versión](https://img.shields.io/badge/Versi%C3%B3n-V2-15803D)
![Proyecto](https://img.shields.io/badge/Proyecto-Acad%C3%A9mico-64748B)

Proyecto académico de diseño, implementación y validación de una base de datos relacional para una cooperativa socioambiental de la Región Metropolitana de Chile. La solución centraliza el registro de aportes de residuos, automatiza los incentivos mediante puntos verdes y facilita la trazabilidad de los procesos comunitarios y comerciales.

| Información académica | Detalle |
|---|---|
| Universidad | Universidad Gabriela Mistral (UGM) |
| Asignatura | Base de Datos — ICID2241 |
| Evaluación | Examen final, sexto semestre |
| Docente | Sebastián Cabezas |
| Integrantes | David Alejandro Pareles Cedeño y Stevenson Muscadin |
| Fecha | 4 de diciembre de 2026 |

## Contenido

- [Contexto y objetivos](#contexto-y-objetivos)
- [Funcionalidades](#funcionalidades)
- [Tecnologías y arquitectura](#tecnologías-y-arquitectura)
- [Modelo relacional](#modelo-relacional)
- [Automatizaciones y reglas de negocio](#automatizaciones-y-reglas-de-negocio)
- [Seguridad y roles](#seguridad-y-roles)
- [Estructura del repositorio](#estructura-del-repositorio)
- [Instalación y ejecución](#instalación-y-ejecución)
- [Consultas SQL](#consultas-sql)
- [Pruebas y evidencias](#pruebas-y-evidencias)
- [Resultados de demostración](#resultados-de-demostración)
- [Vinculación con el Medio](#vinculación-con-el-medio)
- [Alcance y proyecciones](#alcance-y-proyecciones)

## Contexto y objetivos

EcoBarrio Circular es una cooperativa socioambiental ficticia dedicada a recolectar, clasificar y valorizar residuos reciclables provenientes de vecinos, juntas de vecinos y pequeños comercios. Su operación comprende una sede central, centros zonales y puntos limpios barriales.

El caso de estudio plantea una gestión basada en cuadernos y planillas de cálculo aisladas, con dificultades para mantener la trazabilidad de los aportes, calcular correctamente los incentivos, controlar la jerarquía de centros y generar indicadores ambientales y comerciales.

**Objetivo general:** diseñar, implementar y validar una base de datos relacional que centralice la información de EcoBarrio Circular, garantice la integridad de sus registros y automatice sus principales reglas de negocio.

La propuesta busca:

- Representar la estructura jerárquica de los centros de acopio.
- Registrar los aportes de cada socio y los materiales entregados.
- Automatizar los puntos verdes, las alertas de auditoría y los canjes.
- Consolidar la información de ventas y campañas extraordinarias.
- Diferenciar los privilegios de acceso según las responsabilidades de los usuarios.
- Facilitar la obtención de información para la gestión y la rendición de cuentas.

## Funcionalidades

| Módulo | Funcionalidad implementada |
|---|---|
| Red de acopio | Jerarquía recursiva de tres niveles y validación de las relaciones padre-hijo. |
| Socios y entregas | Registro de socios, monitores, entregas y detalle de materiales por kilogramo. |
| Catálogo | Cinco categorías, seis materiales de demostración y especificaciones técnicas en JSON. |
| Puntos verdes | Cálculo automático de puntos según peso, tarifa del material y factor de campaña. |
| Auditoría | Una alerta por entrega cuando su peso acumulado supera estrictamente los 50 kg. |
| Canjes | Registro de recompensas, validación de saldo y stock, y descuentos automáticos. |
| Ventas | Despachos desde la sede central a plantas recicladoras y cálculo de montos mediante una vista. |
| Contingencia | Campañas extraordinarias, control de vigencia y bonificación de puntos. |
| Seguridad | Roles DCL diferenciados para administración y registro en terreno. |

## Tecnologías y arquitectura

| Tecnología | Uso |
|---|---|
| MySQL Server 8.4.13 | Motor utilizado en las pruebas finales. |
| MySQL Workbench 26.10.0.1 | Modelamiento EER, ejecución de consultas y validación. |
| SQL | DDL, DML, DCL, consultas avanzadas y lógica de triggers. |
| InnoDB | Integridad referencial y operaciones transaccionales. |
| JSON | Fichas técnicas flexibles de los materiales. |
| GitHub | Publicación del código, documentación y evidencias. |

La versión V2 contiene **15 tablas, 7 triggers, 1 vista, 2 roles y 7 consultas demostrativas** en un script consolidado de 540 líneas.

La solución está implementada en la capa de base de datos; no requiere una aplicación web para ejecutar las demostraciones.

### Jerarquía de acopio

```mermaid
flowchart TD
    SC["Sede central<br/>Planta de clasificación"]
    SC --> CZ1["Centro zonal Sur-Poniente"]
    SC --> CZ2["Centro zonal La Florida Cordillera"]
    CZ1 --> PL1["Punto limpio Villa Brasilia"]
    CZ1 --> PL2["Punto limpio Plaza San Joaquín"]
    CZ2 --> PL3["Punto limpio Parque Walker Martínez"]
```

La relación recursiva se implementa mediante `punto_acopio.id_acopio_padre`. Una CTE recursiva permite recorrer la estructura y reconstruir la ruta jerárquica de cada centro.

## Modelo relacional

El diseño separa las entidades de referencia, las operaciones y sus detalles, aplicando criterios de normalización hasta tercera forma normal (3FN), integridad referencial y restricciones de dominio. Los valores históricos de puntos y precios se conservan en los detalles; los montos de los despachos se calculan mediante una vista.

### Entidades por módulo

| Módulo | Tablas | Cantidad |
|---|---|---:|
| Organización territorial | `comuna`, `punto_acopio`, `monitor` | 3 |
| Socios y aportes | `socio`, `entrega_residuo`, `detalle_entrega`, `alerta_auditoria` | 4 |
| Catálogo de materiales | `categoria_material`, `material` | 2 |
| Contingencia | `campania_contingencia` | 1 |
| Recompensas | `producto_ecologico`, `canje_puntos` | 2 |
| Ventas industriales | `planta_recicladora`, `despacho_venta`, `detalle_despacho` | 3 |
| **Total** | | **15** |

### Relaciones principales

- Un socio puede registrar múltiples entregas; cada entrega pertenece a un socio.
- Una entrega puede contener varios detalles, cada uno asociado a un material. La combinación `(id_entrega, id_material)` es única.
- Cada entrega puede generar cero o una alerta de auditoría, mediante `UNIQUE (id_entrega)`.
- La campaña es opcional en el registro de una entrega.
- Un despacho puede contener varios materiales, con el peso y precio acordado de cada uno.
- Los canjes vinculan socios con productos ecológicos y registran los puntos utilizados.

**Modelo EER original:** [descargar diagrama de MySQL Workbench (PDF)](Evidencias_EcoBarrio_V2/12_Modelo_Workbench/Complementarias/Modelo_EER_Workbench_Original.pdf).

> El diagrama jerárquico anterior es una representación explicativa. El modelo EER original y el script SQL contienen el diseño relacional completo.

## Automatizaciones y reglas de negocio

### Triggers

| Trigger | Evento | Responsabilidad |
|---|---|---|
| `trg_validar_jerarquia` | BEFORE INSERT | Controla la estructura jerárquica y la sede central. |
| `trg_bloquear_cambio_jerarquia` | BEFORE UPDATE | Impide modificar el nivel y el padre de un centro existente. |
| `trg_validar_entrega` | BEFORE INSERT | Verifica punto limpio activo, monitor activo y vigencia de la campaña asociada. |
| `trg_calcular_puntos_y_alerta` | BEFORE INSERT | Calcula puntos, actualiza el saldo y genera la alerta acumulada. |
| `trg_procesar_canje` | BEFORE INSERT | Valida y descuenta stock y puntos; registra el costo histórico del canje. |
| `trg_validar_despacho_insert` | BEFORE INSERT | Exige que el despacho se origine en una sede central. |
| `trg_validar_despacho_update` | BEFORE UPDATE | Mantiene la misma restricción al modificar un despacho. |

### Puntos verdes y auditoría

El cálculo se realiza por cada detalle de entrega:

```text
Puntos generados = ROUND(peso_kg × puntos_por_kg × factor_bono_pts)
```

En ausencia de campaña, el factor es `1.00`. Cuando el peso acumulado de una entrega supera los 50 kg se registra una alerta. La restricción de unicidad evita duplicar alertas; el peso detectado conserva el valor del momento en que se superó el umbral.

Una alerta es un antecedente para revisión, no una confirmación automática de una irregularidad.

### Vista de ventas

`vw_total_despachos` calcula el monto total de cada orden a partir de sus detalles:

```text
Monto total = SUM(kilos_vendidos × precio_acordado_kg)
```

De este modo se evita almacenar redundantemente el total en la cabecera del despacho.

## Seguridad y roles

La seguridad se implementa directamente en MySQL mediante `CREATE ROLE`, `GRANT`, `CREATE USER` y `SET DEFAULT ROLE`.

| Operación | administrador_cooperativa | monitor_terreno |
|---|:---:|:---:|
| Consultar catálogos y registros de referencia autorizados | Sí | Sí |
| Insertar cabeceras y detalles de entregas | Sí | Sí |
| Actualizar directamente el saldo de un socio | Sí | No |
| Eliminar materiales | Sí | No |
| Gestionar canjes y ventas | Sí | No |
| Administrar la estructura de `ecobarrio_circular` | Sí | No |

El script crea las cuentas locales de demostración `admin_ebc@localhost` y `monitor_ebc@localhost`. El monitor puede activar las automatizaciones al insertar entregas sin poseer permiso directo para modificar saldos, porque los triggers operan bajo el contexto de su definidor.

> Las cuentas y contraseñas del script son exclusivamente de demostración local. No deben reutilizarse en entornos reales ni exponerse mediante un servidor accesible desde Internet.

## Estructura del repositorio

La siguiente estructura corresponde a la organización final propuesta para publicar el script, el informe y la carpeta de evidencias:

```text
ecobarrio-circular-bd/
├── README.md
├── ecobarrio_circular.sql
├── Informe_Final_EcoBarrio_Circular_Stevenson_Muscadin_David_Pareles.pdf
└── Evidencias_EcoBarrio_V2/
    ├── README.md
    ├── inventario.csv
    ├── 01_Instalacion/
    ├── 02_Puntos_y_Alertas/
    ├── 03_Jerarquia/
    ├── 04_Validacion_Entregas/
    ├── 05_Campanias/
    ├── 06_Canjes/
    ├── 07_Despachos/
    ├── 08_Seguridad_DCL/
    ├── 09_Optimizacion/
    ├── 10_Consistencia_Final/
    ├── 11_Consultas_SQL/
    ├── 12_Modelo_Workbench/
    └── 99_Registro_Complementario/
```

### Documentación y archivos

| Recurso | Descripción |
|---|---|
| [Script SQL](ecobarrio_circular.sql) | Implementación V2 consolidada, datos sintéticos, roles y consultas. |
| [Informe final (PDF)](Informe_Final_EcoBarrio_Circular_Stevenson_Muscadin_David_Pareles.pdf) | Análisis del caso, diseño, implementación, documentación técnica, VCM y anexos. |
| [Evidencias de validación](Evidencias_EcoBarrio_V2/README.md) | Guía de navegación de las capturas, organizada por módulo. |
| [Inventario de evidencias](Evidencias_EcoBarrio_V2/inventario.csv) | Trazabilidad de archivos, procedencia, descripción y SHA-256. |

## Instalación y ejecución

### Requisitos previos

- MySQL Server 8.4.13 (versión utilizada para la validación final).
- MySQL Workbench o cliente de línea de comandos `mysql`.
- Una conexión administrativa con privilegios suficientes para crear/eliminar la base de datos, administrar usuarios y roles y crear tablas, vistas y triggers.
- Git, si se desea clonar el repositorio; alternativamente, descargar el SQL desde GitHub.

> [!WARNING]
> El script inicia con `DROP DATABASE IF EXISTS ecobarrio_circular;` y también elimina y recrea los usuarios y roles de demostración. Ejecutarlo exclusivamente en una instancia aislada de pruebas. Realizar un respaldo si existen datos que se necesiten conservar. No ejecutar sobre un entorno de producción ni sobre cuentas compartidas que utilicen esos nombres.

### 1. Obtener el código

```bash
git clone https://github.com/stevenmus/ecobarrio-circular-bd.git
cd ecobarrio-circular-bd
```

### 2. Ejecutar la implementación

**Opción A — MySQL Workbench (recomendada)**

1. Iniciar MySQL Server y abrir una conexión administrativa.
2. Seleccionar `File > Open SQL Script` y abrir `ecobarrio_circular.sql`.
3. Ejecutar el script completo, sin limitar la ejecución a una sentencia seleccionada.
4. Revisar `Action Output` para identificar posibles errores.
5. Actualizar el panel de esquemas y seleccionar `ecobarrio_circular`.

**Opción B — Cliente MySQL**

Desde la raíz del repositorio y en una terminal con el cliente instalado:

```bash
mysql --default-character-set=utf8mb4 -u root -p < ecobarrio_circular.sql
```

Sustituir `root` por la cuenta administrativa correspondiente si es necesario. El cliente solicitará su contraseña de forma interactiva.

El archivo crea el esquema, las tablas, la vista y los triggers; carga los registros de demostración, configura los roles y ejecuta las siete consultas finales.

### 3. Verificar la instalación

```sql
USE ecobarrio_circular;

SELECT VERSION() AS version_mysql, DATABASE() AS base_datos;

SELECT
    (SELECT COUNT(*) FROM information_schema.tables
      WHERE table_schema = 'ecobarrio_circular'
        AND table_type = 'BASE TABLE') AS total_tablas,
    (SELECT COUNT(*) FROM information_schema.triggers
      WHERE trigger_schema = 'ecobarrio_circular') AS total_triggers,
    (SELECT COUNT(*) FROM information_schema.views
      WHERE table_schema = 'ecobarrio_circular') AS total_vistas;
```

Resultado esperado con la conexión administrativa:

| total_tablas | total_triggers | total_vistas |
|---:|---:|---:|
| 15 | 7 | 1 |

Para comprobar el acceso restringido, abrir una conexión independiente como `monitor_ebc` y verificar su identidad y rol activo:

```sql
SELECT CURRENT_USER() AS usuario, CURRENT_ROLE() AS rol_activo;
```

## Consultas SQL

Las siete consultas de demostración están incluidas al final de `ecobarrio_circular.sql` y se explican en el informe.

| ID | Consulta | Recursos SQL utilizados | Evidencia |
|---|---|---|---|
| Q01 | Jerarquía y trazabilidad de centros | `WITH RECURSIVE`, `UNION ALL`, `JOIN` | [Ver resultado](Evidencias_EcoBarrio_V2/11_Consultas_SQL/Q01_Jerarquia_Recursiva_Stevenson.png) |
| Q02 | Especificaciones técnicas de materiales | `JSON_EXTRACT`, `JSON_UNQUOTE` | [Ver resultado](Evidencias_EcoBarrio_V2/11_Consultas_SQL/Q02_Catalogo_JSON_Stevenson.png) |
| Q03 | Indicadores por punto limpio | `JOIN`, `COUNT`, `SUM`, `GROUP BY`, `HAVING` | [Ver resultado](Evidencias_EcoBarrio_V2/11_Consultas_SQL/Q03_Indicadores_Punto_Limpio_Stevenson.png) |
| Q04 | Saldo de puntos por socio | `SELECT`, `ORDER BY` | [Ver resultado](Evidencias_EcoBarrio_V2/11_Consultas_SQL/Q04_Saldos_Originales_Stevenson.png) |
| Q05 | Alertas de auditoría y socio asociado | `INNER JOIN` | [Ver resultado](Evidencias_EcoBarrio_V2/11_Consultas_SQL/Q05_Alerta_Original_Stevenson.png) |
| Q06 | Totales de despachos | `VIEW`, `SUM`, `LEFT JOIN` | [Ver resultado](Evidencias_EcoBarrio_V2/11_Consultas_SQL/Q06_Totales_Despachos_Stevenson.png) |
| Q07 | Peso y puntos por entrega | `SUM`, `GROUP BY` | [Ver resultado](Evidencias_EcoBarrio_V2/11_Consultas_SQL/Q07_Peso_Puntos_Entrega_Stevenson.png) |

Además, se ejecutaron consultas de comprobación de campañas, canjes, permisos, índices y consistencia final durante la validación técnica.

## Pruebas y evidencias

La versión V2 se validó mediante pruebas positivas, negativas y transaccionales, ejecutadas en MySQL Workbench. Los ocho bloques de validación acordados cuentan con evidencias satisfactorias dentro del alcance académico.

| Bloque | Resultado acreditado | Evidencia representativa |
|---|---|---|
| Instalación | 15 tablas, 7 triggers y 1 vista. | [Conteo de objetos](Evidencias_EcoBarrio_V2/01_Instalacion/E01_Conteo_Objetos_Stevenson.png) |
| Alerta acumulada | 55 kg: 650 puntos y una alerta; 65 kg: 700 puntos y una alerta. | [55 kg](Evidencias_EcoBarrio_V2/02_Puntos_y_Alertas/E02_Alerta_Acumulada_55kg_Stevenson.png) · [65 kg](Evidencias_EcoBarrio_V2/02_Puntos_y_Alertas/E03_Alerta_Unica_65kg_Stevenson.png) |
| Umbral exacto | 50 kg: 610 puntos y cero alertas. | [Umbral](Evidencias_EcoBarrio_V2/02_Puntos_y_Alertas/E04_Umbral_50kg_Sin_Alerta_Stevenson.png) |
| Validaciones negativas | Rechazo de operaciones inválidas mediante triggers y restricciones. | [Validaciones](Evidencias_EcoBarrio_V2/04_Validacion_Entregas/E05_Validaciones_Negativas_1644_Stevenson.png) · [Vigencia](Evidencias_EcoBarrio_V2/05_Campanias/E08_Campania_Fuera_Vigencia.png) |
| Canjes | Canje original: 64 puntos de saldo y 49 unidades de stock. Canje fallido sin cambios parciales antes del ROLLBACK. | [Canje](Evidencias_EcoBarrio_V2/06_Canjes/E10_Canje_Original_Stock.png) · [Atomicidad](Evidencias_EcoBarrio_V2/06_Canjes/E12_Canje_Sin_Cambios.png) |
| Seguridad DCL | Monitor autenticado: lectura e inserción permitidas, saldo de 64 a 214; UPDATE y DELETE denegados (1142). | [Identidad](Evidencias_EcoBarrio_V2/08_Seguridad_DCL/E13_Monitor_Identidad_y_Consulta.png) · [Trigger](Evidencias_EcoBarrio_V2/08_Seguridad_DCL/E15_Monitor_Trigger.png) · [UPDATE denegado](Evidencias_EcoBarrio_V2/08_Seguridad_DCL/E16A_Monitor_Update_Denegado.png) · [DELETE denegado](Evidencias_EcoBarrio_V2/08_Seguridad_DCL/E16B_Monitor_Delete_Denegado.png) |
| Contingencia | 22 kg de electrónicos, factor 1,50 y 1.485 puntos. | [Campaña](Evidencias_EcoBarrio_V2/05_Campanias/E17_Campania_Contingencia.png) |
| Optimización | EXPLAIN del JOIN e índices PRIMARY, uk_ent_mat y fk_det_material verificados. | [Plan de ejecución](Evidencias_EcoBarrio_V2/09_Optimizacion/E18_EXPLAIN_JOIN.png) · [Índices](Evidencias_EcoBarrio_V2/09_Optimizacion/E19A_Indices_Detalle_Entrega.png) |

### Ejemplo de evidencia: alerta única por peso acumulado

![Resultado de la prueba acumulada de 65 kg](Evidencias_EcoBarrio_V2/02_Puntos_y_Alertas/E03_Alerta_Unica_65kg_Stevenson.png)

*Prueba temporal de una entrega de 30 kg de PET, 25 kg de cartón y 10 kg de vidrio: 65 kg, 700 puntos y una única alerta cuyo peso detectado fue 55 kg.*

### Optimización y consistencia transaccional

Se verificaron los planes de ejecución mediante `EXPLAIN` y los índices con `SHOW INDEX`. El JOIN selectivo utiliza claves primarias y el índice compuesto `uk_ent_mat`; el análisis de agregación muestra un recorrido completo de índice sobre `detalle_entrega`. El conjunto de datos es reducido y no se realizaron pruebas de carga ni mediciones comparativas de rendimiento.

Las pruebas que modificaron registros se realizaron de manera temporal y los datos originales se comprobaron al finalizar. La [evidencia de consistencia final](Evidencias_EcoBarrio_V2/10_Consistencia_Final/E20_Consistencia_Final.png) respalda la restauración de los conteos y el saldo total.

Para consultar el conjunto completo de **82 capturas y un PDF del modelo EER**, acceder al [README de evidencias](Evidencias_EcoBarrio_V2/README.md). Los archivos complementarios e intentos fallidos se mantienen separados y no se contabilizan como pruebas satisfactorias.

## Resultados de demostración

Los siguientes indicadores corresponden al conjunto de datos sintéticos original, no a operaciones reales ni a los registros temporales generados durante las pruebas.

| Indicador | Resultado |
|---|---:|
| Socios registrados | 4 |
| Centros de acopio | 6 |
| Categorías de materiales | 5 |
| Materiales | 6 |
| Entregas registradas | 4 |
| Material aportado | 139,2 kg |
| Puntos verdes generados | 2.773 |
| Puntos utilizados en canjes | 250 |
| Saldo acumulado de puntos | 2.523 |
| Alertas registradas | 1 |
| Canjes registrados | 1 |
| Campañas extraordinarias | 1 |
| Despachos de venta | 2 |
| Material vendido | 121,2 kg |
| Monto total de ventas | $75.700 CLP |

Los montos por despacho son $18.070 y $57.630 CLP. La diferencia entre los pesos aportados y vendidos no representa un inventario físico gestionado por el sistema.

## Vinculación con el Medio

La propuesta busca contribuir a la dignificación del trabajo de los recicladores de base, la transparencia en la gestión de incentivos y la sostenibilidad comunitaria mediante registros trazables, datos consistentes e información de gestión.

La incorporación de campañas de contingencia permite representar operativos extraordinarios de recolección ante situaciones de emergencia. El caso de demostración considera un operativo posterior a un temporal, con una bonificación del 50 % sobre los puntos ordinarios.

La pertinencia del proyecto se fundamenta en el contexto chileno de economía circular y valorización de residuos, desarrollado en el informe mediante la Ley REP, la Hoja de Ruta para un Chile Circular al 2040 y literatura institucional sobre gestión de residuos. Los aportes sociales y organizacionales son beneficios potenciales: no se presentan como impactos medidos en una organización real.

## Alcance y proyecciones

EcoBarrio Circular V2 es un prototipo académico de base de datos. La solución se concentra en los requerimientos del caso y en la demostración de las reglas de negocio mediante SQL.

- Las entregas y los canjes se consideran definitivos en el flujo ordinario. No existe un mecanismo integral de rectificaciones ni compensaciones automáticas ante modificaciones administrativas posteriores.
- No se implementan inventario por lotes, facturación, logística avanzada ni una interfaz de usuario final.
- La validación se realizó con datos sintéticos y operaciones secuenciales; no certifica comportamiento bajo carga o concurrencia de producción.
- Como evolución futura, se propone una interfaz accesible para monitores, procedimientos de respaldo y recuperación, control de rectificaciones y validación participativa con actores comunitarios.

Todos los datos personales y comerciales de demostración son sintéticos y se utilizan exclusivamente con fines académicos.

---

**Desarrollado por David Alejandro Pareles Cedeño y Stevenson Muscadin**  
Ingeniería Civil en Informática · Universidad Gabriela Mistral · 2026

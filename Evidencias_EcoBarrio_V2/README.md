# Evidencias de validación — EcoBarrio Circular V2

Evaluación final de Base de Datos (ICID2241) · Universidad Gabriela Mistral

**Integrantes:** David Alejandro Pareles Cedeño y Stevenson Muscadin.

## Alcance

Este archivo reúne 82 capturas PNG y un PDF de modelo procedentes de los tres ZIP entregados. Se preservan los archivos originales sin alterar sus píxeles. Las capturas de David mantienen sus identificadores E (se corrigió una extensión duplicada .png.png); las de Stevenson reciben nombres descriptivos y sufijo `_Stevenson`. Q01–Q07 identifican las consultas originales del informe. Los identificadores E son referencias de archivo, no números de figura ni una lista de pruebas nuevas.

Motor de las pruebas finales de David: MySQL Server 8.4.13 y MySQL Workbench 26.10.0.1, según el informe y la información proporcionada por el equipo. No se ejecutó nuevamente el SQL al ordenar este archivo.

## Antes de publicar

Los nombres, RUT y datos de contacto de socios que aparecen en las capturas corresponden a datos sintéticos de demostración, según confirmó el equipo. Las seis capturas anteriormente separadas para revisión se integran en sus módulos de origen sin alterar los archivos. Antes de publicar, comprobar que no se incluyan credenciales reales ni datos ajenos al conjunto sintético.

`99_Registro_Complementario/` conserva intentos fallidos, consultas parciales, metadatos y estadísticas no disponibles. No deben presentarse como pruebas aprobadas. Las carpetas `Complementarias/` contienen vistas adicionales o repetidas; no son pruebas independientes.

## Organización

| Carpeta | Archivos | Contenido |
|---|---:|---|
| [01_Instalacion/](01_Instalacion/) | 7 | Conteo de tablas, triggers y vista. |
| [02_Puntos_y_Alertas/](02_Puntos_y_Alertas/) | 3 | Puntos y umbral de alertas. |
| [03_Jerarquia/](03_Jerarquia/) | 1 | Relación padre-hijo. |
| [04_Validacion_Entregas/](04_Validacion_Entregas/) | 2 | Rechazos y restricciones de integridad. |
| [05_Campanias/](05_Campanias/) | 2 | Vigencia y bonificación. |
| [06_Canjes/](06_Canjes/) | 6 | Canjes, stock y atomicidad. |
| [07_Despachos/](07_Despachos/) | 2 | Cabeceras y totales de despacho. |
| [08_Seguridad_DCL/](08_Seguridad_DCL/) | 6 | Autenticación y privilegios del monitor. |
| [09_Optimizacion/](09_Optimizacion/) | 11 | EXPLAIN e índices. |
| [10_Consistencia_Final/](10_Consistencia_Final/) | 4 | Restauración de registros, saldos y stock. |
| [11_Consultas_SQL/](11_Consultas_SQL/) | 16 | Q01–Q07 y vistas de resultados. |
| [12_Modelo_Workbench/](12_Modelo_Workbench/) | 2 | Modelo EER original y captura. |
| [99_Registro_Complementario/](99_Registro_Complementario/) | 21 | Registros auxiliares y no concluyentes. |

## Evidencias principales por actividad

| Actividad | Archivo(s) | Resultado documentado |
|---|---|---|
| Instalación | [E01_Conteo_Objetos_Stevenson.png](01_Instalacion/E01_Conteo_Objetos_Stevenson.png)<br>[E01E_Listado_Siete_Triggers_Stevenson.png](01_Instalacion/E01E_Listado_Siete_Triggers_Stevenson.png)<br>[E01G_Vista_Despachos_Stevenson.png](01_Instalacion/E01G_Vista_Despachos_Stevenson.png) | 15 tablas, 7 triggers, 1 vista. |
| Puntos y alertas | [E02_Alerta_Acumulada_55kg_Stevenson.png](02_Puntos_y_Alertas/E02_Alerta_Acumulada_55kg_Stevenson.png)<br>[E03_Alerta_Unica_65kg_Stevenson.png](02_Puntos_y_Alertas/E03_Alerta_Unica_65kg_Stevenson.png)<br>[E04_Umbral_50kg_Sin_Alerta_Stevenson.png](02_Puntos_y_Alertas/E04_Umbral_50kg_Sin_Alerta_Stevenson.png) | 55 kg: 650 puntos y una alerta; 65 kg: 700 puntos y una alerta; 50 kg: ninguna alerta. |
| Validaciones | [E05_Validaciones_Negativas_1644_Stevenson.png](04_Validacion_Entregas/E05_Validaciones_Negativas_1644_Stevenson.png)<br>[E06_Restricciones_CHECK_UNIQUE_y_Canje_Stevenson.png](04_Validacion_Entregas/E06_Restricciones_CHECK_UNIQUE_y_Canje_Stevenson.png)<br>[E08_Campania_Fuera_Vigencia.png](05_Campanias/E08_Campania_Fuera_Vigencia.png) | Errores esperados 1644, 3819 y 1062. |
| Canjes | [E10_Canje_Original_Stock.png](06_Canjes/E10_Canje_Original_Stock.png)<br>[E11A_Estado_Antes_Canje_Invalido.png](06_Canjes/E11A_Estado_Antes_Canje_Invalido.png)<br>[E11_Canje_Rechazado.png](06_Canjes/E11_Canje_Rechazado.png)<br>[E12_Canje_Sin_Cambios.png](06_Canjes/E12_Canje_Sin_Cambios.png) | Saldo y stock conservados ante canje inválido. |
| Seguridad | [E13_Monitor_Identidad_y_Consulta.png](08_Seguridad_DCL/E13_Monitor_Identidad_y_Consulta.png)<br>[E14_Monitor_Inserciones.png](08_Seguridad_DCL/E14_Monitor_Inserciones.png)<br>[E15B_Monitor_Rollback.png](08_Seguridad_DCL/E15B_Monitor_Rollback.png)<br>[E15_Monitor_Trigger.png](08_Seguridad_DCL/E15_Monitor_Trigger.png)<br>[E16A_Monitor_Update_Denegado.png](08_Seguridad_DCL/E16A_Monitor_Update_Denegado.png)<br>[E16B_Monitor_Delete_Denegado.png](08_Seguridad_DCL/E16B_Monitor_Delete_Denegado.png) | Inserción y lectura autorizadas; UPDATE y DELETE denegados; reversión. |
| Contingencia | [E17_Campania_Contingencia.png](05_Campanias/E17_Campania_Contingencia.png) | 22 kg, factor 1,50 y 1485 puntos. |
| Optimización | [E18S_Visual_Explain_Agregacion_01_Stevenson.png](09_Optimizacion/E18S_Visual_Explain_Agregacion_01_Stevenson.png)<br>[E18_EXPLAIN_JOIN.png](09_Optimizacion/E18_EXPLAIN_JOIN.png)<br>[E19A_Indices_Detalle_Entrega.png](09_Optimizacion/E19A_Indices_Detalle_Entrega.png)<br>[E19B_Indices_Detalle_Entrega.png](09_Optimizacion/E19B_Indices_Detalle_Entrega.png) | Planes e índices, sin medición comparativa de rendimiento. |
| Cierre | [E20B_Saldos_Finales.png](10_Consistencia_Final/E20B_Saldos_Finales.png)<br>[E20C_Stock_Final.png](10_Consistencia_Final/E20C_Stock_Final.png)<br>[E20_Consistencia_Final.png](10_Consistencia_Final/E20_Consistencia_Final.png) | Datos originales restaurados. |

## Inventario completo

El archivo [inventario.csv](inventario.csv) contiene los 83 archivos, con nombre original, autor, ZIP de procedencia, clasificación, descripción y SHA-256.

Las dos capturas ampliadas enviadas por separado en el chat no forman parte de los tres ZIP de esta recopilación. Se conserva la evidencia equivalente disponible en los ZIP.

Repositorio: https://github.com/stevenmus/ecobarrio-circular-bd

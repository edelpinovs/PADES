# Protocolo de evaluación

- Estado: borrador. Se congela con etiqueta de Git antes de medir (issue EVA-02).
- Estrategia FEDS: *Human Risk & Effectiveness*.

## Reglas de decisión

| Atributo | Cumple | Parcial | No cumple |
|---|---|---|---|
| A1 Adecuación funcional | 100 % Must y ≥ 95 % de casos, sin críticos | ≥ 90 % con críticos corregidos antes del piloto | < 90 % o algún Must sin aprobar |
| A2 Control de acceso | 100 % y cero accesos indebidos | no aplica | un acceso indebido |
| A3 Comportamiento temporal | media ≤ 2 s y ≥ 90 % ≤ 2 s en cada operación | media ≤ 2 s, una operación < 90 % | media > 2 s |
| A4 Exactitud y trazabilidad | 100 % | no aplica | diferencias sin causa |
| A5 Capacidad de interacción | ≥ 80 % tareas sin ayuda y SUS ≥ 70 | 60–79 % o SUS 51.7–69.9 | < 60 % o SUS < 51.7 |
| A6 Relación con el proceso | mejora observada (por indicador) | sin cambio | empeora |
| A7 Pertinencia y aceptación | sin umbral: categorías con evidencia y casos contrarios | | |

**Compuerta E4:** solo se pasa al piloto si A2 y A4 cumplen y A1 no tiene defectos críticos abiertos.

Los umbrales no se ajustan después de medir; todo cambio se reporta como desviación.

## Registro de desviaciones

| Fecha | Cambio | Motivo | Efecto |
|---|---|---|---|

## Por definir antes de congelar

- Las cinco operaciones frecuentes de A3
- Definiciones operativas de los indicadores de A6
- Oráculo de datos de A4
- Ítems del SUS en español (Sevilla-González et al., 2020)

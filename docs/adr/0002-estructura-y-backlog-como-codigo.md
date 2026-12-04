# ADR-0002 · Repositorio único y backlog como código

- Estado: propuesta
- Fecha: 2026-12-03

## Contexto

La tesis necesita evidencia trazable y la mantiene una sola persona.

## Alternativas

- Varios repositorios (aplicación, documentos).
- Repositorio único, con backlog creado a mano.
- Repositorio único, con backlog inicial y wiki definidos como código.

## Decisión

Repositorio único. `tools/github/backlog.py` define la carga inicial; `wiki/` es la fuente de la wiki.

## Consecuencias

- Después de la carga inicial, los issues son la fuente viva del estado y de los cambios de alcance.
- El script no actualiza issues existentes: solo crea los que falten.
- La matriz CSV se regenera desde el archivo: los resultados de prueba se registran en una copia fechada.

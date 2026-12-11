# Task Breakdown

Work is organized into clear issue cards recorded in `issues.md`, serving both as a local task reference and as drafts ready for an external issue tracker.

Cards default to Brazilian Portuguese (`pt-BR`) unless the tracker or catalog uses another language.

## Splitting principles

- When `resources/catalog.xlsx` is present, card granularity follows the catalog definitions.
- A single catalog activity that explicitly encompasses multiple steps stays one card rather than being split artificially.
- Multiple cards are created only when the work spans distinct catalog activities or, without a catalog, distinct deliverables.
- Cards are ordered by dependency so earlier work unblocks later work.

## Card title

- Titles are used directly as the card heading without numbering prefixes such as `Card 1:`.
- Titles are at most 72 characters and have no trailing period.
- Titles start with an imperative action verb describing the concrete deliverable rather than repeating the catalog category.
- Titles are specific enough to explain the work without opening the card.

## Card description

Descriptions use three labeled sections with flat, single-level bullets so cards stay easy to scan.

- **Contexto**: One or two plain sentences explaining why the work exists and the expected outcome.
- **Escopo**: Flat bullet list of included work and explicit out-of-scope items.
- **Critérios de aceite**: Flat bullet list of observable conditions that prove the card is complete.

## Using a local catalog

When `resources/catalog.xlsx` is present inside the skill directory, each card is matched to a catalog activity before presenting drafts.

```bash
python3 <skill-dir>/scripts/read_catalog.py <skill-dir>/resources/catalog.xlsx
```

- The catalog is read with `scripts/read_catalog.py` rather than guessed from memory.
- The selected catalog activity and any required catalog fields are included as defined in the file.
- When a card could fit multiple catalog activities, the ambiguity is highlighted to the user before finalizing.
- When `resources/catalog.xlsx` is not present, cards omit the catalog activity field.

## Example

```markdown
# Issues

## Implementar cálculo de distância geodésica entre coordenadas

- **Atividade do catálogo**: Desenvolvimento / Lógica de Negócio

**Contexto**
Permitir calcular a distância em quilômetros entre dois pontos geográficos na Terra a partir de latitude e longitude usando a fórmula de Haversine.

**Escopo**
- Criar o modelo de coordenada com validação de limites (`[-90, 90]` e `[-180, 180]`).
- Implementar o cálculo de distância entre dois pontos.
- Escrever testes unitários para casos válidos, pontos iguais e entradas inválidas.
- Fora de escopo: rotas viárias e suporte a altitude.

**Critérios de aceite**
- Coordenadas válidas retornam a distância correta em quilômetros.
- Entradas fora dos limites levantam erro de domínio.
- Testes automatizados passam.
```

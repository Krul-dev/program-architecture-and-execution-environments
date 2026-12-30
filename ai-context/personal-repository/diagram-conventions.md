# StatHub diagram conventions

These are the current working visual conventions approved for this investigation, not a finalized StatHub branding specification.

## Diagram generation

Whenever a diagram, flowchart or architectural representation contributes to conceptual understanding, generate it as an inline SVG diagram that can be displayed directly within the conversation. Use the StatHub conventions below by default. Do not generate diagrams unnecessarily.

## Color palette

| Color | Hexadecimal value |
|---|---|
| Deep navy | `#082653` |
| Royal blue | `#0750E5` |
| Turquoise | `#00B9C9` |
| Ice blue | `#F0F5FA` |
| Slate gray | `#53606B` |
| Neutral border | `#A8B3BF` |
| White | `#FFFFFF` |

Use additional colors only when they serve an identifiable communicative purpose. Do not establish universal associations between colors and conceptual categories; color selection depends on the information communicated.

## Branded framing

Every standalone diagram should incorporate:

- White background.
- Two stacked, full-width horizontal bands at the top: deep navy above turquoise, in a thickness ratio of 2:1.
- Left-aligned deep navy title and smaller left-aligned slate gray subtitle.
- Bottom band divided into consecutive segments: deep navy 70%, royal blue 20%, turquoise 10%.

## Cards and containers

- Rectangular cards and containers with straight corners.
- Neutral borders unless a colored border serves a specific communicative purpose.
- Ice blue backgrounds to delimit conceptual or architectural regions when appropriate.
- Deep navy headers where they establish information hierarchy.
- Consistent alignment, internal padding and spacing.
- Equivalent treatment for conceptually equivalent entities.
- Integrate vertical accent lines used to distinguish individual items into rectangular cards; never place isolated accent lines beside uncontained text.
- Distinguish individual cards from list markers representing membership in a collection. Use list markers only when a textual list would be appropriate, not as default decoration.

## Connectors and relationships

- Prefer orthogonal connectors and slate gray as the default connector color.
- Use arrowheads when direction is conceptually meaningful.
- Avoid unnecessary connectors, intersections and visual clutter.
- Keep connectors and labels clear of cards and other text.
- Distinguish relationship types visually only when this contributes to understanding.
- For diagrams representing constituent and composite activities, consider direct connectors for constituent activities and perimeter connectors for composite activities, as appropriate.

## Typography and composition

- Clear sans-serif typography; monospace for source code, identifiers and computational representations where appropriate.
- Clear hierarchy between titles, subtitles, section headers, labels and explanatory text.
- Generous whitespace, balanced compositions and aligned elements.
- All text readable; no overlaps.

## Semantic economy

**Every visual distinction introduced into a conceptual or architectural diagram should serve an identifiable communicative purpose.** Do not introduce colors, accent lines, icons, borders or other graphical distinctions merely for decoration. Facilitate conceptual understanding rather than maximize visual complexity.

## Reusability

When requested, provide the SVG source for retention as an independent intellectual resource. Use descriptive kebab-case filenames, such as `process-memory-organization.svg`, `lua-function-representation.svg`, and `computation-system-interaction.svg`.

The [supplied reference diagrams](../../references/diagram-examples/) complement these written requirements; they do not establish additional universal color semantics.

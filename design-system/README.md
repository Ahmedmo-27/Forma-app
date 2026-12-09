# Scoreboard design system (Forma member app)

Open `index.html` (catalogue). The concept screens are one click away (`concept.html`). Over `file://` the Google Fonts still load. If you're offline, the pages fall back to system fonts.
A local server works too: the `member-design-system` entry in `D:\Work\Forma\.claude\launch.json` serves this folder on port 5188.

| File | What |
|---|---|
| `styles.css` | Tokens (`:root`) + generated colour roles per sample gym × light/dark + every component class |
| `index.html` | Living style guide: foundations, MUI-grouped components, Forma extensions, Dev Mode inspector, Copy as prompt |
| `concept.html` | Home + Package detail, switchable gym / theme / English↔Arabic |
| `icons.html` | Canonical inline SVG sprite (copied into the other pages) |
| `theme.js` | Shared gym / theme / language switches |
| `derive.mjs` | The colour derivation: seed + background → all roles, with a WCAG report |
| `UI_PLAN.md` | Phased plan to apply this to the Flutter app |

## Derivation
`node derive.mjs out.css report.txt` regenerates the per-gym colour blocks and the contrast report. To preview another gym, add it to `GYMS` in `derive.mjs`, paste the output over the generated section of `styles.css`, and add an `<option>` to `#gymSel`. Flutter ports the same function (`lib/theme/derive_roles.dart`), so the app and these pages match.

## Extending
- **Token:** add the CSS variable in the right group in `styles.css` and reference it by name. If it's a colour role, add it to `derive()` with its `on-*` partner and a contrast pair in `PAIRS`.
- **Component:** add a class block (tokens only), a `<section id="key">` in `index.html` with every variant and state, a `SPECS.key` entry, and a sidebar link. The Copy-as-prompt button appears automatically.
- **Dark mode / new gym:** no component changes. Colours come only from the token blocks.
- Keep the rules: one brand block per screen, Cairo for text, Barlow Condensed only for numerals, flat + hairline surfaces, start/end (never left/right) for RTL.

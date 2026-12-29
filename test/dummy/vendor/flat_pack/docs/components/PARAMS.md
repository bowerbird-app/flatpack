# FlatPack Component Params

Use these names whenever a component exposes a shared concept. Prefer an existing name over inventing a synonym.

## Shared names

| Concept | Param | Use for |
| --- | --- | --- |
| Color / semantic appearance | `style` | `:default`, `:primary`, `:success`, `:warning`, `:danger`, `:info`, and other visual schemes. Heading and Text ink is only `:default` (`--surface-content-color`), `:muted` (`--surface-muted-content-color`), or `:primary` (`--color-primary`). |
| Card colour fill | `background` | Card and Card Stat. `:default`, `:none`, `:shaded`, `:brand`, `:brand_subtle`, `:gradient`. Not a raw colour. `:none` is transparent and inherits text. Card `shadow`, `border`, and `hover` are separate. |
| Literal CSS colour | `color` | ColorSwatch fill and RadioGroup `variant: :swatches` option fill. Not semantic `style`. |
| Structural / layout shape | `variant` | Layout or composition choices such as `:underline` vs `:pills`, `:centered` vs `:split`. Picker uses `:default` (panel chrome) and `:flush` (embedded, no chrome). Card uses `:default` (stacked), `:featured` (square cover beside copy), `:horizontal` (compact square cover beside copy), and `:overlay` (full-bleed photo behind the slots). |
| Navigation destination | `href` | User-facing links the visitor clicks to go somewhere |
| Turbo Frame source | `src` | Navigable Modal (and later Drawer) lazy-load URL. Not a clickable `href`. Embed and Floating frame `src` are the iframe URL. Media `src` is the image URL. |
| Data / form endpoint | `url` or `*_url` | Search, upload, reorder, form submit, and other non-navigation URLs. Button and TrashButton use `url` for the form action. |
| Compact visible copy | `text` | Primary string on buttons, badges, chips, nav items, quotes, and toasts. Exception: `FlatPack::CopyButton::Component` `text` is the clipboard string. The visible label is `label`. |
| Form or accessible name | `label` | Field labels and dedicated accessible names that are not the primary visual copy. Video preview's play button requires `label:` (for example `"Play: Launch trailer"`). The host translates it. |
| Section heading | `title` | Headings on pages, modals, cards, empty states, and sidebar groups. Exception: Embed and Floating frame `title` is the iframe accessible name, required. Floating frame also shows it as the panel heading. |
| Beside a heading | `trailing` | Section Title slot (`with_trailing`). After the heading element, before the copy-link icon. Outside both, so the accessible name stays `title`. Generic content. Not a count param. |
| Supporting copy | `description` or `subtitle` | `description` for body explainer text; `subtitle` for a heading companion. `FlatPack::Button::DropdownItem` `description` is the muted second line under the item label. |
| Floating layer anchor | `placement` | Tooltips, popovers, dropdowns, and notification menus. Typical values are `:top`, `:bottom`, `:left`, `:right`. Menu components that already list corner values keep those. |
| Content on media | `placement` | `FlatPack::Overlay::Item` `with_item`. Media and Video preview pass the same argument through. Card media `hover_actions` uses the same nine-cell grid (default `:top_right`). Nine-cell grid: `:top_left`, `:top_center`, `:top_right`, `:middle_left`, `:center`, `:middle_right`, `:bottom_left`, `:bottom_center`, `:bottom_right`. Default `:top_left` on Overlay items. Not FAB `position`, and not the floating-layer anchor above. |
| Gap from the media edge | `inset` | `FlatPack::Overlay::Item` `with_item`. Media and Video preview pass the same argument through. Card media `hover_actions` uses the same argument (default `:sm`). `:sm`, `:md`, and `:lg` resolve on the item from `--overlay-edge-offset` (`8px`, `16px`, and `24px` at the default). A parent `--overlay-inset-sm`, `--overlay-inset-md`, or `--overlay-inset-lg` wins for that size. Default `:md` on Overlay items. `:center` ignores it. Edge-centers use it on the edge axis only. |
| Image description | `alt` | Media, required String (`""` when the image is decorative). Avatar uses `alt` too. Cover defaults to `""`. |
| Image box | `width` / `height` | Media only. Positive integers. They set the `img` attributes and `aspect-ratio`. Not Card media or Video preview `aspect_ratio`. Not EmptyState `width`. Not Sidebar Layout `height`. |
| Image fetch priority | `priority` | Media only. `true` or `false`. Default `false`. `true` sets `loading="eager"` and `fetchpriority="high"`. `false` keeps `loading="lazy"` and omits `fetchpriority`. Anything else raises `ArgumentError`. |
| Responsive image candidates | `srcset` | Media only. Optional `srcset` string. Omit the attribute when `nil` or blank. Candidate URLs use the same allowlist as Media `src`. |
| Responsive image sizes | `sizes` | Media only. Optional `sizes` string, usually with a width `srcset`. Omit the attribute when `nil` or blank. |
| Corner | `radius` | Card and Media both use `radius`. Media is omit (`nil`), `:none`, `:xs`, `:sm`, `:md`, `:lg`, `:xl`, or `:card_inner`. Card uses `:default`, `:none`, `:sm`, `:md`, `:lg`, `:xl`, `:xxl`, or `:xxxl`. Cover uses the card steps and defaults to `:default` (`--media-radius`). On a card `cover` slot the top corners follow the card. |
| Floating rail height | `height` | `FlatPack::SidebarLayout::Component` only. `:full` (default) or `:content`. Content height applies only while `floating: true`, and only from the `md` breakpoint up. Not the image `height` attribute. |
| Chat and embed frame | `height` / `min_height` | `FlatPack::Chat::Layout::Component` and `FlatPack::Embed::Component`. Tokens `:full`, `:sm`, `:md`, `:lg`, `:viewport`. Chat defaults `height: :full` and `min-h-0`. Embed omits `height` and keeps `aspect_ratio`. `:full` is Chat only. Not Sidebar Layout `height`, not Media `height`, and not Cover `height`. |
| Cover banner height | `height` | `FlatPack::Cover::Component` only. `nil` (default, keep `aspect_ratio:`), `:sm` (8rem), `:md` (12rem), or `:lg` (16rem). Not the chat and embed frame above. |
| Panel resize | `resizable` | `FlatPack::SidebarLayout::Component`, and the same argument on its `aside` slot. `true` or `false`. Default `false`. Desktop only. The rail uses the sidebar content min and max. The aside uses `--aside-min-width` and `--aside-max-width`. |
| Aside column | `aside` | `FlatPack::SidebarLayout::Component` slot, opposite `side:`. `open:` defaults to `true`. `resizable:` defaults to `false`. Both are booleans. `mobile:` is `:drawer` (default) or `:stack`. `layout.aside_trigger("Details")` is the toggle. |
| Pane scrollbar | `scrollbar` | Sidebar Layout (main pane and aside), Drawer, and Modal. `:hidden` (default) or `:visible`. Anything else raises `ArgumentError`. `:visible` uses the browser bar. The width for a hidden pane is the theme token `--pane-scrollbar-width`, not a Ruby setting. |
| Bar and content | `content_scroll` | Sidebar Layout and Page Layout. `:below` (default) keeps the top bar in flow above the page. `:behind` lets the page scroll under the bar. Not `scroll:` (`:pane` or `:page`). |
| Empty state measure | `width` | `FlatPack::EmptyState::Component` only. `:sm`, `:md`, `:lg`, or `:full`. Caps the text block (and a `media` image) with `--empty-state-measure-*`. The root still fills its container. `:full` is `max-width: none`. |
| Page column | `width` | `FlatPack::PageLayout::Component` only. `:narrow`, `:default`, `:wide`, or `:full`. Sets `--page-layout-width-*`. Unknown values raise `ArgumentError`. Not a CSS length and not a class. |
| Page top bar measure | `top_nav_width` | `FlatPack::PageLayout::Component` only. `:content` (default) or `:full`. `:content` keeps the band full width and constrains the slot wrapper to the column measure and inline inset. `:full` leaves the slot content full width. Anything else raises `ArgumentError`. Not Page Layout `width`. Not Top Nav `padding`. |
| Page alignment | `align` | `FlatPack::PageLayout::Component` only. `:top` (default) or `:center`. `:center` centers the column in the viewport. Not Hero, Email, Button, Table, or Grid `align`. |
| Top nav inline padding | `padding` | `FlatPack::TopNav::Component` only for this row. `:default` (the `--top-nav-padding-inline` inset) or `:none` (side safe area only). Anything else raises `ArgumentError`. Not Card `padding`. |
| Card side padding | `padding_top` / `padding_bottom` | `card.title` (the stacked title wrapper) and `FlatPack::Card::Body`. Integer `1`–`6`, or `nil`. `1` is `pt-` or `pb-` of `--space-1`. `6` is `--space-6`. `nil` leaves that side on the card or slot padding. One side does not change the others. Anything else raises `ArgumentError`. Not Card `padding` (`:none`, `:sm`, `:md`, `:lg`). |
| Top nav bar height | `size` | `FlatPack::TopNav::Component` only for this row. `:md` (default, `72px`) or `:lg` (`96px`). `:default` is an alias of `:md`. Anything else raises `ArgumentError`. Not Button `size` and not Page Layout `width`. |
| Table column track | `width` | `FlatPack::Table::Column` only. `:fit` (shrink to content), `:fill` (remaining space), or a CSS length such as `"12rem"`. A length uses `table-layout: fixed` unless a sibling is `:fit`. The length stays a `max-width` cap on the header and cells. |
| Table column floor and cap | `min_width` / `max_width` | On a column, CSS lengths such as `"8rem"`. Table `min_width:` stays the scroll floor (`:none`, `:sm`, `:md`, `:lg`, or a `min-w-*` class). |
| Popover shell cap | `max_height` | `FlatPack::Popover::Component`. A CSS length such as `"9rem"`. `%` is rejected. Omit it and the popover is uncapped. Not Table column `max_width`. |
| Close popover on navigation | `close_on_navigate` | `FlatPack::Popover::Component`. `true` or `false`. Default `false`. `true` hides the panel immediately on a plain left-click of an `a[href]` inside it. `FlatPack::Notification::Component` sets `true`. Anything else raises `ArgumentError`. |
| Table column wrapping | `wrap` | `FlatPack::Table::Column` only. `:wrap` (default), `:nowrap`, `:truncate`. Truncated cells expose the full text in `title`. |
| Table column visibility | `hide_below` | `FlatPack::Table::Column` only. `:sm`, `:md`, `:lg`, `:xl`. Hides that header and its cells below the breakpoint. The column stays in `colspan`. |
| Table frame | `style` | `FlatPack::Table::Component` `:default` (border, radius, row hover) and `:plain` (none of those). Same param name as Button and Badge. Card fill is `background`. |
| List row chrome | `style` | `FlatPack::List::Component`, `FlatPack::List::Item`, and `FlatPack::Notification::Component`. `:filled` (default) keeps the active row. A divided list squares that row. `:plain` removes the active fill, the radius, and the gap. Not Table `:plain` and not Button `style`. |
| List row rule | `divider` | `FlatPack::List::Component` and `FlatPack::Notification::Component`. `true` draws the 1px rule and drops the spacing gap so the fill meets the line. On a notification, `:filled` always draws that rule. On `:plain`, `false` draws no rule. Not Table `dividers`. |
| Table row lines | `dividers` | `FlatPack::Table::Component` only. `true` (default) draws the header rule and row lines. `false` removes them. Not List `divider`. |
| Media frame ratio | `aspect_ratio` | Card media, Carousel, Video preview, Embed, and Cover. `"16/9"`, `"4/3"`, `"1/1"`, or a custom ratio such as `"21/9"` or `"3/1"`. Video preview and Embed default to `"16/9"`. Cover defaults to `"3/1"`. |
| Iframe permissions | `allow` | Embed and Floating frame. Permissions Policy string. Omit it to leave the attribute off. |
| Iframe sandbox | `sandbox` | Embed and Floating frame. Space-separated tokens, or `""` for the strict sandbox. Omit it on Embed to leave the iframe unsandboxed. Floating frame defaults to `allow-scripts allow-same-origin allow-forms allow-popups`. Pass a string to replace that list. |
| Iframe fetch | `loading` | Embed and Floating frame. `"lazy"` (default) or `"eager"`. |
| Iframe referrer | `referrerpolicy` | Embed and Floating frame. Default `"strict-origin-when-cross-origin"`. |
| Chosen date-picker preset | `preset_name` | `DateRangeInput` and `DateInput` (`picker: :flatpack_date_picker`). Optional hidden field name for the selected preset key. Omit it and the picker still writes start/end or the single date. `DateInput` with `picker: :native` ignores it. |
| Date picker Clear | host hook | The picker Panel does not render a Clear button. A host can add an element with `data-flat-pack-date-picker-command="clear"` to empty the fields and fire the same bubbling `change` events as Apply, then `flat-pack--flatpack-date-picker:apply`. |
| Overlay enter origin | `origin` | Modal (and later Drawer). `:center` is today’s fade and scale. `:trigger` grows from the control that opened it. |
| Content / cluster alignment | `align` | Hero overlay copy (`:left` / `:center`) and Email (`:left` / `:center` / `:right`). Email-compatible values. Button label alignment is `:center` (default) or `:start`. `:start` left-aligns the label and gives it `flex-1 min-w-0`. RadioGroup cards use `:center` (default, stacked) or `:start` (icon on the left). Other RadioGroup variants ignore `align`. |
| Table column alignment | `align` | `FlatPack::Table::Column` only. `:start` (default), `:center`, `:end`. Logical, so RTL flips start and end. |
| Cover emblem | `align` | `FlatPack::Cover::Component` only. `:center` (default), `:start`, or `:end`, along the bottom edge of the banner. Not Table column `align`. |
| Overlay copy on a photo | `on` | Hero `:centered_image`. `:dark` is light type on a dark wash. `:light` is dark type on a light wash. |
| Grid item alignment | `align` | Grid, Stack, and Cluster `items-*` presets: `:start`, `:center`, `:stretch`. Grid and Stack default `:stretch`. Cluster defaults `:center`. Same param name as content `align`, different enum. |
| Grid item column span | `span` | `FlatPack::Grid::Item` and Grid `with_item`. Integer `1`–`12`, `:full`, or a breakpoint hash (`base`, `sm`, `md`, `lg`, `xl`). A bare integer starts at the first breakpoint where that grid's `cols` preset has at least that many columns, and later identical breakpoints are omitted. If the preset never has that many columns, the span is clamped to the widest count and starts where that width first appears. `with_item` passes the preset. A hand-built item with no `columns:` emits no span class for a bare integer. A hash, including `base:`, is emitted as written. `:full` is `col-span-full` at `base`. Omit `span` for one column. Not Table `colspan`. |
| Grid span placement | `span_mode` | Grid, and the same argument on `with_item` / `FlatPack::Grid::Item`. `:default` (omit) keeps today's start-when-wide-enough rule. `:proportional` scales a bare integer to the column count at each breakpoint. A hash is not rewritten. |
| Cluster main-axis | `justify` | `FlatPack::Cluster::Component` only. `:start` (default), `:center`, `:end`, `:between`. Maps to `justify-start`, `justify-center`, `justify-end`, `justify-between`. Not Grid `align`. |
| Masonry column count | `columns` | Masonry: integer 1–6 or a breakpoint hash (`base`, `sm`, `md`, `lg`, `xl`). Collage grid: one integer 1–6. Collage brick uses `rows` instead. Do not use Grid's `cols` here. RadioGroup cards: `nil` (auto-fit, 14rem minimum) or an integer 1–4 (one column on mobile, that many from `sm`). Other RadioGroup variants ignore `columns`. |
| Masonry pack direction | `order` | Masonry only. `:columns` reads down each column. `:rows` keeps left-to-right source order. |
| FAB viewport corner | `position` | FAB and Floating frame. `:bottom_right`, `:bottom_left`, `:top_right`, `:top_left`. Not overlay `placement`. |
| FAB speed-dial arrangement | `layout` | FAB only. `:stack` in this release. `:arc` is reserved for a later PR. |
| List shape | `layout` | List only. `:items` (default, `<ul>` or `<ol>`) or `:key_value` (`<dl>`). Not FAB `layout`. Not Collection `layout`. |
| Collection arrangement | `layout` | `FlatPack::Collection::Component` only. `:stack` (default, vertical), `:grid` (auto-fill, equal height), or `:wrap` (inline flex-wrap for badges and chips). |
| Empty state actions | `layout` | `FlatPack::EmptyState::Component` only. `:wrap` (default, wrapping row) or `:stack` (one button under the next). The actions render as `FlatPack::Collection::Component` with that layout. Not `:grid`. |
| Collection element | `as` | `FlatPack::Collection::Component` only. `:list` (default, the `<ul>` alone) or `:nav` (wraps the list in `<nav aria-label>`). |
| Flash presentation | `as` | `FlatPack::Flash::Component`. `:alert` stacks alerts in place. `:toast` renders toasts in a toast region. Required. |
| Text tag | `as` | `FlatPack::Text::Component` only for this row. `:p` (default), `:span`, or `:div`. Heading tags stay on Heading `level:`. Not Collection `as` and not Flash `as`. |
| Nav accessible name | `label` | Collection `as: :nav` requires `label:`. That string is the nav's `aria-label`. Not the visible button label (`text`). |
| Collection item floor | `min_item_width` | Collection `layout: :grid` only. A CSS length such as `"14rem"` (the default). Sets `--fp-collection-min-item-width`. Not Table `min_width`. |
| Collection gap | `gap` | Collection and Masonry: `:sm`, `:md`, `:lg` (`gap-2`, `gap-4`, `gap-6`). Grid, Stack, and Cluster share `FlatPack::Shared::Flex` and map those names to `--stack-gap-sm`, `--stack-gap-md`, and `--stack-gap-lg`. |
| Button label lines | `lines` | `FlatPack::Button::Component`. `1` (default) or `2`. Clamps the label with an ellipsis. ReadMore `lines` is the clamp budget, a positive integer of line boxes (default `4`). |
| Button cross alignment | `cross_align` | `FlatPack::Button::Component` only. Omit it. One line stays centred. `lines: 2` stays top-aligned. `:center` centres the icon, the label, and the trailing slot. The label can still wrap. Not Button `align`. |
| Button icon artwork | `icon_variant` | Heroicon weight on a button-family leading icon, a Menu Collapse header, a collapsed dropdown row, and EmptyState `icon:`. `:outline`, `:solid`, `:mini`, `:micro`. Omit to use `default_icon_variant`. |
| Button icon colour | `icon_style` | `nil` inherits the row text through `currentColor`. `:primary`, `:success`, `:warning`, `:danger` use `--button-icon-*` tokens. The same names colour a Menu Collapse header and each collapsed dropdown row. |
| Button icon-only | `icon_only` | `FlatPack::Button::Component` and `FlatPack::Button::Dropdown`. `true`, `false`, or `:below_md`. `:below_md` is icon-only under the `md` breakpoint and a labelled control from `md` up. `text:` is required for `:below_md`. |
| Button leading slot | `leading` | `with_leading` on Button and Button::Dropdown. Replaces `icon:`. Do not pass both. |
| Menu item icon side | `icon_position` | `FlatPack::Button::DropdownItem` only. `:start` (default) or `:end`. `:end` renders the icon after the label with `ms-auto`. Not Button `align`. |
| Keep a menu open | `keep_open` | `FlatPack::Button::DropdownItem` boolean. `true` leaves the menu open after that item, including a `url:` submit. The item stays `role="menuitem"`. `menu_form` sets keep-open on its wrapper and switches the panel to `role="dialog"`. A plain `form` in `menu_html` still closes the menu unless it sets `data-flat-pack-dropdown-keep-open`. |
| Extra menu classes | `menu_class` | `FlatPack::Button::Dropdown::Component` only. Extra classes on the menu. The wrapper still uses `class:`. |
| Modal body classes | `body_class` | `FlatPack::Modal::Component` only. Extra classes on `.flat-pack-modal__body`, merged last with `FlatPack::ClassMerger`. A padding class such as `pt-0` replaces `pt-[var(--modal-padding)]`. The root still uses `class:`. |
| Modal padding | `padding` | `FlatPack::Modal::Component` only. `:default` (omit it and the markup stays as it is) or `:none`. `:none` drops dialog padding and the body's top padding so media can meet `rounded-[var(--modal-radius)]`. `title` is required. Anything else raises `ArgumentError`. Not EmptyState `padding`, which only allows `:none` or `nil`. |
| Modal aside side | `aside_position` | `FlatPack::Modal::Component` only. `:left` (default) or `:right`. Places the `aside` pane from the `md` breakpoint. Anything else raises `ArgumentError`. The slot is what turns the split on. Do not combine `aside` with `navigable: true` or `padding: :none`. |
| Modal aside width | `aside_width` | `FlatPack::Modal::Component` only. `:narrow` (`25%`), `:third` (default, `33.333%`), or `:half` (`50%`). Sizes the `aside` pane from the `md` breakpoint. Anything else raises `ArgumentError`. Below `md` the pane stays a full-width inset. `--modal-aside-width` still overrides the used width. |
| Extra menu HTML | `menu_attributes` | `FlatPack::Button::Dropdown::Component` only. Extra attributes on the menu. `trigger_attributes` stays on the trigger. The visible trigger copy is the `trigger_label` slot (`with_trigger_label`). A host `role` is dropped. In development that drop is written to the log. |
| Trigger state | `with_trigger_state` | `FlatPack::Button::Dropdown::Component` slot. `id:`, `style:`, `label:`, optional `press:`. Renders a hidden node in the dropdown root. Replace that node with `turbo_stream.replace`. The controller restyles the existing trigger. `with_trigger_label` stays the label slot. Render the replacement with `FlatPack::Button::Dropdown::TriggerState`. |
| Current page control | `current` | `FlatPack::Button::Component` boolean. `true` paints the current look. On a link it also sets `aria-current="page"`. Not a billing plan hash key. |
| Form action | `url` | `FlatPack::Button::Component`, `FlatPack::Button::DropdownItem::Component`, and `FlatPack::TrashButton::Component`. The form `action`. Same allowlist as `href`. Not a navigation destination. On a menu item the submit button keeps the menu-item classes and `role="menuitem"`. |
| Form verb | `method` | On Button, link mode passes it to `link_to`. Form mode (`url:`) defaults to `:post`. DropdownItem `method:` is form-only and raises without `url:`. TrashButton defaults to `:delete`. Verbs: `:get`, `:post`, `:put`, `:patch`, `:delete`. |
| Form hidden fields | `params` | `FlatPack::Button::Component` and `FlatPack::Button::DropdownItem::Component` with `url:`. A Hash rendered as hidden inputs. Nested hashes use `name[key]`. Arrays use `name[]`. |
| Form Turbo | `turbo` | `FlatPack::Button::Component` and `FlatPack::Button::DropdownItem::Component` with `url:`. `true` (default) or `false`. Sets `data-turbo` on the form. TrashButton keeps `turbo: true` unless `form_data` overrides it. |
| Confirm form frame | `turbo_frame` | `FlatPack::TrashButton::Component`. Sets `data-turbo-frame` on the confirm form. `"_top"` leaves a surrounding Turbo Frame, including Modal Screen. |
| Confirm form data | `form_data` | `FlatPack::TrashButton::Component`. Hash of extra `data` attributes on the confirm form. `nil` is the same as `{}`. |
| Clamped label tooltip | `title` | On Button, the full label for the HTML `title` tooltip when `lines` clamps the visible text. Elsewhere, `title` stays a section heading. |
| Key/value term | `key` | `FlatPack::List::Item` when the list `layout` is `:key_value`. The `<dt>` text. The block is the value. |
| Key column size | `key_width` | List `:key_value` only. `:fit` (widest key) or a CSS length such as `"10rem"`. |
| Stack key above value | `stack_below` | List `:key_value`: `:sm`, `:md`, or `:lg`. Below that breakpoint the key sits above the value. Collage: omit it for the phone row. `:sm`, `:md`, `:lg`, or `:xl` makes one column below that breakpoint and drops the tilt. |
| Collage brick | `rows` | `FlatPack::Collage::Component` only. A list of counts, such as `[5, 4]`. Each count is a row. A shorter row is centered, so it sits between the cards above. Omit it for an even grid of `columns`. |
| Collage scatter | `scatter` | `FlatPack::Collage::Component` only. `:subtle` (default), `:loose`, or `:none`. A deterministic tilt and offset from the item index. `:none` sits square. |
| Collage entrance | `entrance` | `FlatPack::Collage::Component` only. `:rise` (default, staggered fade-up), `:deal` (from the centre, then the tilt settles), or `:none`. |
| Collage idle | `idle` | `FlatPack::Collage::Component` only. `:none` (default) or `:drift` (a slow ±1deg sway). Off below `md`. |
| Collage hover | `hover` | `FlatPack::Collage::Component` only. `:lift` (default), `:focus` (straighten, raise, siblings ease back), or `:none`. Pointer hover needs `(hover: hover)`. Keyboard uses `:focus-visible` and `:focus-within`. Off below `md`. |
| Collage phone count | `mobile_items` | `FlatPack::Collage::Component` only. Default `4`. How many items stay in the phone row. Later items stay in the markup and are not displayed below `md`. Ignored when `stack_below` is set. |
| Card media hover controls | `hover_actions` | `FlatPack::Card::Media::Component` nested slot (`media.hover_actions`). One overlay on the photo. Not Card `actions`, and not Reveal (scroll-in). |
| Scroll reveal | `reveal` | Any component root that calls `merge_attributes`, and `FlatPack::Reveal::Component`. `:fade`, `:rise`, `:blur`, `:scale`, `:wipe`, `:zoom`. `:words` and `:lines` are the Reveal component only. Reveal does not hide or show overlay controls on hover. |
| Reveal delay | `delay` | Reveal timing. `:sm`, `:md`, or `:lg` (`--motion-delay-*`, 120ms, 250ms, 450ms). A non-negative Integer is milliseconds. Omit it to start at once. Not Number `duration`. |
| Reveal duration | `duration` | On a reveal: `:fast`, `:base`, `:slow`, or `:slower` (`--motion-duration-*`; `:slower` is 600ms). A non-negative Integer is milliseconds. Omit it for `--motion-duration-slow`. Number `duration` is still only `:fast`, `:base`, or `:slow`. |
| Reveal children | `stagger` | `false`, `true` (`--reveal-stagger`), `:sm`, `:md`, `:lg` (`--motion-stagger-*`, 40ms, 80ms, 120ms), or a non-negative Integer of milliseconds per step. `true` sets `--reveal-index` on the children of a box reveal. Not a text-stream prop. |
| Media scroll shift | `parallax` | Boolean. `true` only with `reveal: :wipe` or `reveal: :zoom`. CSS `animation-timeline: view()` when supported. |
| Reveal intensity | `intensity` | `:strong` or omit. Strong uses `--motion-distance-lg`, `--motion-scale-strong`, and `--motion-zoom-strong`. |
| Animated number | `value` | `FlatPack::Number::Component` only. The numeric amount. A number or a plain numeric string. |
| Number start | `from` | Number only. Where the count or roll begins. Default `0`. |
| Number format | `format` | Number only. `:number` (default), `:currency`, `:percent`, or `:compact`. Percent is a ratio: `0.18` is 18%. |
| Number currency | `currency` | Number only, required with `format: :currency`. A three-letter code such as `"USD"`. |
| Number places | `decimals` | Number only. Omit for the format's own places. `0`–`20` sets both the minimum and the maximum. |
| Number affixes | `prefix` / `suffix` | Number only. Extra text outside the formatted number, such as `"About "` and `" left"`. |
| Number duration | `duration` | Number only. `:fast`, `:base`, or `:slow` (default). Reads `--motion-duration-*`. |
| Number motion | `animate` | Number only. `:count` (default), `:roll`, `:fade`, or `:none`. |
| FAB speed-dial item look | `style` | FAB `with_action` only. Omit for today’s surface glyph. `:danger` uses `--button-danger-*` (same tokens as TrashButton). |
| Pill corners | `round` | Boolean on Button, PageNav, Search, and single-line form fields. `true` uses `--radius-full` (`--button-round-border-radius` on Button, `--search-input-radius` on Search, `--form-control-round-radius` on a field). `false` keeps that component's usual radius. Anything else raises `ArgumentError`. Search omits it so a collapsible field still opens with `--form-control-radius`. `TextArea` does not accept `round:`. `chrome: :cell` stays `rounded-none`. |
| Field height | `size` | Single-line form fields only for this row: text, email, password, phone, search input, URL, number, date, time, date-time, select, icon picker, combobox, and date range. `:sm`, `:md` (default), `:lg`. A field matches a Button of the same size. `:md` keeps today's classes. `:lg` steps inset icons to icon `:md`. `TextArea` raises. Not Checkbox, Radio, Switch, File, Image, Range, Fieldset, or the standalone Search component. |
| Scale | `size` | `:sm`, `:md`, `:lg`, and other size tokens. Heading uses `:xs`, `:sm`, `:base`, `:lg`, `:xl`, `:"2xl"`, `:"3xl"`, `:"4xl"`, `:"5xl"` (`:"2xl"` is `--text-2xl`, the default). Text uses `:xs` through `:"2xl"` (`:base` is the default). PageTitle and Hero also accept `:display` for cover type. HeroTitle uses `:md`, `:lg`, `:xl`, `:xxl` (`:xl` is `--type-display-size`, aliased as `--display-size`). Animated character sizes are `:sm`, `:md`, `:lg`, `:xl` on a larger scale than icons (`:xl` is `w-40`). |
| Heading rank | `level` | `FlatPack::Heading::Component`, Card Title, Section Title, and Hero Title. `:h1`–`:h6`. Heading and Card Title also accept `1`–`6`. Visual size stays on `size:` for Heading. Card Title size, weight, and colour stay on `--card-title-*`. Page Title uses `variant` for the same tags. |
| Type weight | `weight` | Heading and Text only. `:normal`, `:medium`, `:semibold`, `:bold`. Heading defaults to `:semibold`. Text defaults to `:normal`. |
| Character definition | `definition` | `FlatPack::AnimatedCharacter::Component` only. A Hash of `parts` and `states`. Not a raw SVG string. |
| Character mood | `state` | `FlatPack::AnimatedCharacter::Component` only. A state name from `definition`, such as `:idle` or `:blink`. Not billing `status`. |
| Icon motion | `animate` | `FlatPack::Shared::IconComponent` only. `:wiggle`, `:pop`, `:draw`, `:spin`, `:nudge`. |
| Icon optical nudge | `optical_nudge` | `FlatPack::Shared::IconComponent` only. `true` (default) adds `-translate-y-0.5` for handle-heavy names. `false` omits it. Icon-only buttons pass `false`. |
| Icon motion trigger | `trigger` | `FlatPack::Shared::IconComponent` only, with `animate`. `:hover` (default), `:click`, or `:mount`. |
| Combobox leading icon | `icon` | `FlatPack::Combobox::Component` only for this row. Optional IconComponent name drawn inside the field, before the text. The trailing chevron stays. Not a search-only variant. |
| Hero cover step | `title_size` | Hero only. Opt-in `FlatPack::HeroTitle::Component` size (`:md`, `:lg`, `:xl`, `:xxl`) for the headline. Omit to keep today's default or `size: :display` mapping. Not EmptyState `title_size`. |
| Empty state heading | `title_size` | `FlatPack::EmptyState::Component` only. `:xs`, `:sm`, `:base`, `:lg`, `:xl`, `:xxl`, or `:display`. `:display` uses `.fp-display`. Omit and the heading follows `size` (`:sm` → `:base`, `:md` → `:lg`, `:lg` → `:xl`). |
| Empty state sentence | `description_size` | `FlatPack::EmptyState::Component` only. `:sm`, `:md`, `:lg`, or `:xl` (`--text-sm`, `--text-base`, `--text-lg`, `--text-xl`). Omit and it follows `size` with those names. Not `title_size` and not `:base`. |
| Empty state icon | `icon_size` | `FlatPack::EmptyState::Component` only. IconComponent `:sm`, `:md`, `:lg`, or `:xl`. Requires `icon`. Omit and `size` maps `:sm` → `:md`, `:md` → `:lg`, `:lg` → `:xl`. Not EmptyState `size`. |
| Empty state visual | `visual` | `FlatPack::EmptyState::Component` only. One slot above the title. A block is host markup and spans the empty state. An image uses `media` (`src`, `alt`, `width`, `height`) and is not a second slot. Either one replaces `icon:`. |
| Extra CSS | `class` | System argument. Do not add `class_name` |
| Action button copy | `*_label` | Confirm, close, submit, cancel, and reset strings |
| Empty-state copy | `empty_text` or `empty_title` / `empty_description` | Single-line empty copy vs title-plus-body empty states. Picker also accepts an `empty` slot. When that slot is set, it replaces `empty_text`. Picker `error_text` and the `error` slot are the failed remote load. The slot replaces `error_text`. |
| List of records | `items` | Search catalogs, pickers, avatar groups, billing plan/invoice rows, and other collections already in the page |
| Open / closed start state | `open` | Whether a collapse, group, or layout starts expanded |
| Host-formatted money | `price_text` / `amount` | Display-only plan prices and invoice amounts. Billing does not format currency. `FlatPack::Number::Component` is the counter, and its `value:` is the numeric amount. |
| Host-formatted date copy | `renews_on`, `trial_ends_on`, `expires_text` | Billing renewal, trial, and card expiry strings the host already formatted |
| Period end date | `ends_on` | `FlatPack::Billing::PlanSummary::Component` only. A date. Renders “Ends 1 Dec 2026” and a warning badge, “Cancels at period end”. Not a status |
| Scheduled plan copy | `scheduled_change_text` | Plan summary only. Host sentence such as “Changes to Basic on 1 Dec”. A secondary line. Not a status |
| Extra plan badges | `badges` | Plan summary only. Array of `{text:, style:}`. `style` is a Badge style. Shown beside the status badge |
| Subscription / invoice state | `status` | Billing enums such as `:active`, `:past_due`, `:paid`; map to Badge/Alert `style` in the component. Plan summary does not use `status` for cancel-at-period-end or a scheduled change |
| Sliding active marker | `indicator` | Tabs, Button::Pill, and Segmented Buttons. Omit for today’s instant swap. `:slide` moves one marker on `--duration-base`. |
| Pill group track | `track` | Button::Pill and Tabs. `false` keeps the row flush. `true` on a pill row adds the border, the transparent track fill, and `--pill-padding`. Stacked and underline tabs ignore it. |
| Inline edit flavour | `mode` | InlineEdit only. `:text` (single line), `:plain` (multi-line), `:rich` (bubble toolbar). |
| Inline edit rest cue | `cue` | InlineEdit only. `:highlight` (default, one wash on the field), `:tint` (same paint), `:underline`, `:none`. Not Badge/Button `style`. |
| Inline edit status corner | `placement` | InlineEdit only. Where the round status icon sits. `:top_right` (default), `:bottom_right`, `:top_left`, `:bottom_left`. Top corners reserve a side gutter. Bottom corners reserve the gutter under the words. Saving, Saved, and the error words are a tooltip on that icon. |
| RangeInput end glyphs | `start_icon` / `end_icon` | Kit icon names at the track ends. `variant: :size` / `:text_size` use theme-font `A` glyphs instead; `:zoom` defaults to magnifying-glass minus/plus. |
| RangeInput live preview | `preview_target` | CSS selector or element id. Stimulus writes `--fp-range-value` and `--fp-range-scale` on the target while dragging. |
| Clipboard source element | `target` | `FlatPack::CopyButton::Component` only. An element id or CSS selector whose value or text is copied. Not RangeInput `preview_target`. |
| RangeInput sample letters | `sample` | Text under a `:size` / `:text_size` slider. Default `"Aa"`. Pass `""` to hide. `with_preview` replaces it. |
| RangeInput step notches | `ticks` | Visible notches under the track, one per `step`. Size and zoom variants show ticks unless you pass `ticks: false`. |
| Lightbox gallery name | `group` | `FlatPack::Lightbox` and its triggers. A letter, then letters, numbers, hyphens, or underscores. Several triggers can name one group. |
| Lightbox start item | `index` | Zero-based item in that `group`. Triggers pass it. The gallery opens on the clicked item. |
| Lightbox item list | `items` | `FlatPack::Lightbox` only. Each hash has `src`, optional `alt` and `caption`, and `type` `:image` or `:video`. |
| Slide or item caption | `caption` | Carousel slides, lightbox items, and Embed. Optional supporting copy under the media. Embed also accepts the same copy as a block. Tile does not use this string. |
| Tile caption | `caption` | `FlatPack::Tile::Component` only. Boolean, default `false`. `true` shows `label` under the square and sets the image `alt` to `""`. Not a second string. |
| Lightbox count | `show_count` | `FlatPack::Lightbox` boolean. `true` shows `3 / 12` when there is more than one item. Maps to Carousel `show_counter`. |
| Lightbox thumbnails | `thumbs` | `FlatPack::Lightbox` boolean. Default `false`. `true` shows the carousel thumb strip when there is more than one item. Maps to Carousel `show_thumbs`. |
| Lightbox item thumbnail | `thumb_src` | Optional image URL on a lightbox item. Falls back to `src`. Carousel slides use the same key. |
| Button group shape | `variant` | `FlatPack::ButtonGroup::Component`, `page_nav_button_group`, and `FlatPack::Modal::Screen` when `page_nav: true`. `:joined` merges the row. `:outlined` is a bordered desktop container. The button group defaults to `:joined`. The modal screen defaults to `:outlined`. Not a color. |
| Button group container | `style` | `FlatPack::ButtonGroup::Component`, `page_nav_button_group`, and `FlatPack::Modal::Screen` when `page_nav: true`. A button style name. On `:outlined`, the container sets `data-fp-style` and paints `--fp-button-background` and `--fp-button-border`. `:default` is the surface. Joined groups do not set the attribute. Children keep their own `style`. The modal screen defaults to `:default`. |
| Button group count | `visible` | `FlatPack::ButtonGroup::Component` and `page_nav_button_group`. A whole number, or omitted. The first that many children stay in the row. Not scrollbar `:visible`. |
| Button group overflow | `overflow` | `group.button` and `register_page_nav`. `true` forces that child into the trailing menu. `false` keeps it in the row. Omit it and `visible` decides. |
| Button group overflow label | `overflow_label` | `FlatPack::ButtonGroup::Component` and `page_nav_button_group`. Visible text on the trailing trigger. Omit it and the trigger is an icon with accessible name "More". |
| Button group overflow icon | `overflow_icon` | `FlatPack::ButtonGroup::Component` and `page_nav_button_group`. Heroicon on that trigger. Omit it for an ellipsis when there is no label, and a chevron when there is one. |
| Button count | `badge` | `FlatPack::Button::Component` and the link form of `register_page_nav`. A count or short text. Drawn as Badge `size: :sm` after the label, including in `menu_row`. Nil omits it. Not Section Title, and not a trailing slot. |
| Button count name | `badge_label` | Optional screen-reader text for `badge`, such as `"8 pending"`. Replaces the bare number in the accessible name. Needs `badge:`. |
| Button count style | `badge_style` | A Badge style. `:default` is the neutral chip. Needs `badge:`. Not Button `style`. |

## Billing namespace notes

Planned family docs live under `docs/components/billing*.md`. When implementing `FlatPack::Billing::*`:

- Prefer `items` for plan picker and invoice collections (do not invent `plans` or `invoices` as prop names).
- Prefer `href` for Change plan, Update card, and invoice Download/View navigation. On a Plan Picker item, `href` is the link and `url` is the form action. Pass `method`, `params`, and `turbo` with `url`. Do not set `href` and `url` on the same plan.
- Plan Picker `cols` uses the Grid presets (`1`, `2`, `3`, `4`, `6`, `12`, `:auto`). Default `3`. That number is the column count at the widest breakpoint. Narrower widths collapse.
- Plan Picker `padding` uses the Card scale (`:none`, `:sm`, `:md`, `:lg`). Default `:md`. It pads the card body and the card footer.
- Prefer `empty_title` / `empty_description` for payment-method and invoice empty states.
- Prefer `price_text` and `amount` as preformatted strings on billing. Do not add a billing currency formatter. `FlatPack::Number::Component` formats a single `value:` for display.
- Prefer `cta_text` for plan-picker button copy (action label pattern via `*_text` / `text`).
- Keep PCI out of FlatPack: never add props for full PAN, CVC, or Elements mount points.
- Usage meter `limit: nil` is unlimited. `limit: 0` renders “None on plan” and no progress bar.
- Usage meter `warning_ratio` (default `0.8`) is the share of the limit that switches the bar to warning. At or over the limit the bar is danger. The meter derives that progress `style`. Do not pass `style` for it.
- Usage meter `included` and `purchased` are optional non-negative counts. Pass both or neither, and omit `limit`. Their sum is the limit. One breakdown line reads like “100 included + 50 purchased”, above one progress bar. A sum of zero is “None on plan”.

## Do not mix

- Do not use `variant`, `type`, `theme`, or `scheme` for color. Use `style`. Card colour fill is `background`. Card shadow, border width, and hover are `shadow`, `border`, and `hover`. Card `variant` is `:default`, `:featured` (the cover layout), `:horizontal` (the compact split), or `:overlay` (the photo behind the slots), not a colour. The overlay wash is `scrim:`. Do not pass Card `:featured` or `:overlay` to Hero. Hero overlay contrast uses `on`, because `style` is the HTML attribute on the section.
- Do not use `url` for a clickable navigation destination. Use `href`. On Button, DropdownItem, and a Plan Picker item, do not pass `href` and `url` together. `href` navigates. `url` submits a form.
- Do not pass Button, DropdownItem, or Plan Picker `params:` without `url:`. `params` is the hidden-field hash, not a grab-bag of component options. DropdownItem `method:` needs `url:`.
- Do not use `label` for the visible string of a compact control. Use `text`. Copy Button is the exception: `text` is the clipboard string and `label` is the visible label.
- Do not use `position` for overlay placement. Use `placement`. FAB and Floating frame viewport corners stay `position`. Overlay, Media, and Video preview use the nine-cell grid on `with_item`, not the tooltip `:top` / `:bottom` / `:left` / `:right` set.
- Do not use `placement` for where a Modal grows from. Use `origin`.
- Keep `type` only for native HTML control types such as button `type: "submit"`. Carousel slides and lightbox items are the exception: `type` is `:image`, `:video`, or (carousel only) `:html`.
- Do not use `plans` or `invoices` as collection prop names when `items` already covers the concept.
- Do not pass Grid's `:start` or `:stretch` to Hero or Email `align`. Hero accepts `:left` and `:center`. Email also accepts `:right`. Table columns use `:start`, `:center`, and `:end`.
- Do not pass a Table column `width:` length to Media `width`, or a Media integer to a column. Column `min_width:` is a CSS length. Table `min_width:` is the scroll floor. Do not pass EmptyState `:sm` / `:md` / `:lg` / `:full` to Media or a Table column, or a Media integer to EmptyState `width`. Do not pass Page Layout `:narrow`, `:default`, `:wide`, or `:full` to EmptyState, Media, or a Table column. Do not pass a CSS length or a class to Page Layout `width`. Do not pass Page Layout `:top` to Hero, Email, Button, Table, or Grid `align`. Do not pass Page Layout `width` values to `top_nav_width`. That argument is `:content` or `:full`. Do not pass Card `:sm` or `:lg` to Top Nav `padding`. That argument is `:default` or `:none`. Do not pass Button `:sm` to Top Nav `size`. That argument is `:md`, `:lg`, or the `:default` alias of `:md`. Do not pass single-line field `size` (`:sm`, `:md`, `:lg`) to `TextArea`, Checkbox, Radio, Switch, File, Image, Range, Fieldset, or the standalone Search component. `TextArea` raises. Those other components keep their own size, or have none.
- Do not use `divider` on Table. The param is `dividers`.
- Do not add a per-column `class` or raw `style` string. Width, min width, max width, align, wrap, and `hide_below` are the column controls.
- Do not add a count or badge param to Section Title. Pass that content through `with_trailing`.
- Do not pass FAB `layout: :stack` to List or Collection, or List `layout: :key_value` to FAB or Collection. Collection `layout` is `:grid`, `:wrap`, or `:stack`. EmptyState `layout` is only `:wrap` or `:stack` for its action row. Do not pass Collection `:grid` or List `:key_value` to EmptyState.
- Do not pass Hero `title_size` (`:md`, `:lg`, `:xl`, `:xxl`) to EmptyState. EmptyState `title_size` is `:xs`, `:sm`, `:base`, `:lg`, `:xl`, `:xxl`, or `:display`. `:xxl` is `--text-2xl` there, not HeroTitle's largest step.
- Do not pass EmptyState `title_size` to `description_size`. `description_size` is `:sm`, `:md`, `:lg`, or `:xl`. `:md` is `--text-base`. `:base` is not a description step.
- Do not pass Heading `size: :"2xl"` to Section Title. Section Title `size` is `:lg`, `:md`, or `:sm`. Do not pass Heading `level:` to Page Title; that argument is `variant`.
- Do not add `tone` or `color` on Heading or Text. Ink is `style: :default`, `:muted`, or `:primary`. Do not pass Badge `:success` to that `style`.
- Do not pass Text `as: :h2`. Headings use `FlatPack::Heading::Component`. Do not pass Collection `:nav` or Flash `:toast` to Text `as`.
- Do not pass EmptyState `size` (`:sm`, `:md`, `:lg`) to `icon_size` and expect the same glyph. `icon_size` is the IconComponent scale. `size: :md` draws a `:lg` icon unless `icon_size` is set.
- Do not pass `graphic` to EmptyState, and do not pass `visual` and `media` together. Markup is `visual`. An image is `media`. `icon:` is the default when neither is set. A block replaces the icon.
- Do not pass Grid `:stretch` or Hero `:left` to Button `align`. Button accepts `:center` and `:start`. Do not pass those to `cross_align`. Omit `cross_align`, or pass `:center`.
- Do not pass Avatar `:rounded` or `:square` to Badge `shape`. Badge `shape` is `:pill` (default) or `:circle`.
- Do not pass Collection `min_item_width` to Table, or a Table column `min_width` to Collection.
- Do not add a colour `style` or an item class to Collection. Hosts style the items.
- Button `title` is the full-text tooltip. Do not use it as a heading. Button `label` is not the visible string; use `text`.
- Do not add `icon_class` on a button. Recolour the glyph with `icon_style` and the `--button-icon-*` tokens.
- Do not use `label` for a key/value term. Use `key`. The item block is the value.
- Do not pass `reveal: :words` or `reveal: :lines` as a system argument. Those split the copy in `FlatPack::Reveal::Component`.
- Do not pass Number `duration: :slow` and expect `:slower`. `:slower` is a reveal step. Do not pass a millisecond string. Use a step, or an Integer.
- Do not pass `parallax: true` with `:fade`, `:rise`, `:blur`, `:scale`, `:words`, or `:lines`. It belongs on `:wipe` and `:zoom`.
- Do not add `stream:` to a chat message. Render `FlatPack::Text::Stream::Component` inside the message.
- Do not pass billing `price_text` or `amount` to `FlatPack::Number::Component`. Pass the numeric `value:`. Do not pass Number `currency:` to a billing plan.
- Do not add cancel or scheduled values to billing `status`. A plan can be `:active` and still pass `ends_on`. `ends_on` is a date. Renewal copy stays on `renews_on`. Do not pass a formatted string to `ends_on`.
- Do not pass Badge `size`, `dot`, or `removable` inside plan summary `badges`. Each hash is `text` and `style` only.
- Do not pass Usage Meter `limit` together with `included` and `purchased`. The limit is the sum of those two counts.
- Do not add a segmented usage bar, or Stripe fields such as a price id, subscription item id, or meter id. The counts are display numbers.

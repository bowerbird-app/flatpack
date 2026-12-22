# Page Layout

## Purpose
Arrange a public page into a top bar, one column, and a footer.

## When to use
Use Page Layout for a page with no sidebar: a press kit, an article, a landing page, or a centered sign-in card. The host owns the words, the cards, and the photos. Use [Sidebar Layout](sidebar_layout.md) when the page needs a rail.

## Class
- Primary: `FlatPack::PageLayout::Component`
- Related classes: `FlatPack::TopNav::Component`, `FlatPack::Backdrop::Component`, `FlatPack::SidebarLayout::Component`

## Props

| name | type | default | required | description |
|------|------|---------|----------|-------------|
| `width` | Symbol | `:default` | No | Measure of the column. Allowed: `:narrow`, `:default`, `:wide`, `:full`. Reads `--page-layout-width-narrow` (`40rem`), `--page-layout-width-default` (`56rem`), `--page-layout-width-wide` (`72rem`), and `--page-layout-width-full` (`100%`). Anything else raises `ArgumentError`. Not a CSS length and not a class. |
| `align` | Symbol | `:top` | No | `:top` starts the column under the bar. `:center` centers it in the viewport, horizontally and vertically. Anything else raises `ArgumentError`. |
| `content_scroll` | Symbol | `:below` | No | `:below` keeps the bar in flow above the column. The space under the bar is `--page-layout-gap` only. `:behind` lets the page scroll under the bar and pads with `--top-nav-height` plus the top safe area. A large TopNav (`size: :lg`) makes that token `96px`. Anything else raises `ArgumentError`. |
| `top_nav_width` | Symbol | `:content` | No | `:content` keeps the band full window width and constrains an inner wrapper to the same measure and inline inset as the column. `:full` leaves the slot content full width. Anything else raises `ArgumentError`. |
| `page_transition` | Symbol | `:none` | No | `:none` adds nothing. `:clear` hides `<main>` and `footer.fp-page-layout-footer` as soon as a Turbo Drive visit starts, and leaves `.fp-layout-top-nav` visible. Back (`restore`) shows the cached page at once. A frame, a failed fetch, and a same-page hash do not leave the column blank. A string `"clear"` is accepted. Anything else raises `ArgumentError`. |
| `page_transition_loader` | Boolean | `false` | No | `true` needs `page_transition: :clear` and shows a centred loader in the cleared column if the visit is still pending after 400ms. `false` adds nothing. Anything else raises `ArgumentError`. A loader without `:clear` raises `ArgumentError`. |

## Slots

| name | type | required | description |
|------|------|----------|-------------|
| `top_nav` | block slot | No | Optional bar. The shell wraps the slot in `.fp-layout-top-nav`. With `top_nav_width: :content`, that band holds `.fp-page-layout-top-nav-column`. A `TopNav` keeps its `<header>`. Other markup is wrapped in `<header>`. |
| content | block | No | The column. Rendered in `<main>`. |
| `footer` | block slot | No | Optional footer. Wrapped in `<footer>`. |
| `background` | block slot | No | Decorative photo (`img`, `picture`, or `video`) behind the page. Renders `FlatPack::Backdrop::Component` and stretches it to the shell, the same way Sidebar Layout does. The shell is at least one viewport tall. |
| `page_transition_loader` | block slot | No | Custom wait mark. Filling the slot opts in, the same as `page_transition_loader: true`. Needs `page_transition: :clear`. Omit it and `true` uses the kit spinner. |

## Variants

| variant | description |
|---------|-------------|
| `width: :narrow` | Column uses `--page-layout-width-narrow`. |
| `width: :default` | Column uses `--page-layout-width-default`. This is the default. |
| `width: :wide` | Column uses `--page-layout-width-wide`. |
| `width: :full` | Column fills the padded page. |
| `align: :top` | Column starts under the bar. This is the default. |
| `align: :center` | Column sits in the middle of the viewport. The bar stays at the top. The footer stays at the bottom. |
| `content_scroll: :below` | The bar sits above the column. This is the default. |
| `content_scroll: :behind` | The page scrolls under the bar. |
| `top_nav_width: :content` | The band stays full width. `.fp-page-layout-top-nav-column` matches the column. This is the default. |
| `top_nav_width: :full` | The slot content spans the band. |
| `background` slot | Photo behind the bar, the column, and the footer. It fills the shell. A short page stays one viewport. A tall page keeps the photo to the bottom. |

## Example

```erb
<%= render FlatPack::PageLayout::Component.new(width: :default) do |layout| %>
  <% layout.top_nav do %>
    <%= render FlatPack::TopNav::Component.new(padding: :none) do |nav| %>
      <% nav.left { "Field notes" } %>
    <% end %>
  <% end %>

  <h1>Packing notes</h1>

  <% layout.footer do %>
    Field notes
  <% end %>
<% end %>
```

Center a sign-in card. Float the bar over a photo. Narrow the column for an article.

```erb
<%= render FlatPack::PageLayout::Component.new(width: :narrow, align: :center) do |layout| %>
  <% layout.top_nav do %>
    <%= render FlatPack::TopNav::Component.new(padding: :none) do |nav| %>
      <% nav.left { "Field notes" } %>
    <% end %>
  <% end %>

  <%= render FlatPack::Card::Component.new(padding: :lg) do %>
    <h1>Welcome back</h1>
  <% end %>
<% end %>
```

```erb
<%= render FlatPack::PageLayout::Component.new(width: :wide, content_scroll: :behind, top_nav_width: :full) do |layout| %>
  <% layout.background do %>
    <%= image_tag "/images/hero-packaging.jpg", alt: "" %>
  <% end %>

  <% layout.top_nav do %>
    <%= render FlatPack::TopNav::Component.new do |nav| %>
      <% nav.left do %>
        <%= render FlatPack::Card::Component.new(padding: :sm, radius: :xxxl, shadow: :sm, class: "self-start mt-[var(--sidebar-float-inset)]") do %>
          Field notes
        <% end %>
      <% end %>
      <% nav.right do %>
        <%= render FlatPack::Button::Component.new(text: "Sign in", href: "/sign-in", style: :default, size: :sm, class: "self-start mt-[var(--sidebar-float-inset)]") %>
      <% end %>
    <% end %>
  <% end %>

  <%= render FlatPack::Card::Component.new(padding: :lg, class: "mt-[var(--sidebar-float-inset)]") do %>
    <h1>On the road</h1>
  <% end %>
<% end %>
```

`content_scroll: :below` keeps the bar in flow. `.fp-page-layout-frame` already separates the bar and `<main>` with `--page-layout-gap`. When `.fp-layout-top-nav` comes first, `<main>` drops its own `padding-top`, so the gap is not added twice. With no top bar, `<main>` keeps `padding-top: var(--page-layout-padding-block)`.

`content_scroll: :behind` lets the page scroll under the bar. The in-flow bar is `--z-top-nav` (20). The behind bar is `calc(var(--z-top-nav) + 10)`. The bar fill, hairline, and frost belong to `.fp-layout-top-nav`. Clearance is `--top-nav-height` plus the top safe area. `TopNav` `size: :lg` sets that token to `96px` (`:md` and `:default` stay `72px`). A card in a `TopNav` slot is the host's surface for content that has none. A pill button stays in the slot. The host's margin (`--sidebar-float-inset`, `1rem`) is the gap above the cluster and before the page. The row's own side padding is `--top-nav-padding-inline` unless that row is `padding: :none`.

`top_nav_width: :content` (the default) keeps that band the full window. Inside it, `.fp-page-layout-top-nav-column` uses the same measure and inline inset as the column: `max-width` is `--layout-content-max-width` plus two times `--layout-content-inset`, and the side padding is `--layout-content-inset`, never less than the side safe area. The page sets `--layout-content-max-width` from the `width:` token and `--layout-content-inset` from `--page-layout-padding-inline`. The wrapper does not name Top Nav classes or tokens. Pass `padding: :none` on `TopNav` when the buttons should sit on those column edges. `top_nav_width: :full` leaves the slot content across the band. A floating cluster uses `:full`, because its inset is the row's own padding.

The shell scrolls with the window. It does not lock a pane, store state, or read a cookie. The first paint is the finished page. Sidebar Layout's wrap measurement is not part of this shell. The window keeps its scrollbar. `--pane-scrollbar-width` does not apply here.

## Page nav
This shell does not read the page nav registry and does not place the buttons. Register the items, then call `page_nav_button_group` where the row should sit. In the top bar, put the back and anchor controls on the left and the group on the right. `padding: :none` keeps that row flush with the column. `variant: :outlined` is the quiet desktop frame. Its children are `style: :ghost`, so the group border is the only chrome. `collapse: :menu` is that row from 768px up and a menu below that.

```erb
<% flat_pack_page_nav(anchor_href: press_kits_path, anchor_tooltip: "Close") %>
<% register_page_nav "Edit", edit_press_kit_path, role: :primary, icon: :pencil %>
<% register_page_nav "Share", share_press_kit_path, role: :secondary, icon: :share %>
<% register_page_nav "Delete", press_kit_path, role: :destructive, icon: :trash, overflow: true %>

<%= render FlatPack::PageLayout::Component.new(width: :default) do |layout| %>
  <% layout.top_nav do %>
    <%= render FlatPack::TopNav::Component.new(padding: :none) do |nav| %>
      <% nav.left do %>
        <%= flat_pack_page_nav_tag %>
      <% end %>
      <% nav.right do %>
        <%= page_nav_button_group(
          styles: {
            primary: {style: :ghost, size: :sm},
            secondary: {style: :ghost, size: :sm},
            destructive: {style: :danger, size: :sm}
          },
          variant: :outlined,
          collapse: :menu,
          visible: 2
        ) %>
      <% end %>
    <% end %>
  <% end %>

  <%= render FlatPack::Card::Component.new(padding: :lg) do %>
    <h1>Press kit</h1>
  <% end %>
<% end %>
```

`SOLID` is the map for a public page when the group sits in the column (solid primary, subtle secondary, danger). A named bucket stays out unless `from:` names it. See [Page nav registry](page-nav-registry.md).

```erb
<% register_page_nav "New press kit", new_press_kit_path, role: :primary, icon: :plus %>
<div class="flex items-center justify-between gap-4">
  <h1 class="m-0">Press kit</h1>
  <%= page_nav_button_group(styles: FlatPack::PageNavRoleStyles::SOLID, collapse: :menu) %>
</div>
```

## Page transition
`page_transition: :none` is the default and adds no controller. `page_transition: :clear` connects `flat-pack--page-transition` on `.fp-page-layout`. A Turbo Drive visit sets `data-fp-page-transition="clearing"` on `<html>` immediately. `main.fp-page-layout-main` and `footer.fp-page-layout-footer` are `visibility: hidden`. `.fp-layout-top-nav` stays visible and can still be clicked. The footer sits outside the frame, beside it. The column keeps its height, so the bar does not move. Back is a `restore` visit: the attribute comes off before the cached page paints, including when Back happens mid-request. A preview render leaves the attribute until the fresh response. `turbo:load`, `turbo:before-cache`, and a failed fetch take it off. A failed fetch stays on the current page. A frame, `data-turbo="false"`, a download, `mailto:` or `tel:`, and a cancelled `turbo:before-visit` do not fire `turbo:visit`, so the column stays. A same-page hash may still emit `turbo:visit`. The controller ignores a visit with the same path and query, so the column stays. A Turbo form opts in with `data-fp-page-transition="clear"` on the `<form>` or on the submitter. Submit clears the column at once. A failed submit, a 422, or a 200 that does not redirect puts the column back. A successful redirect keeps the column clear until the next page paints, including a redirect back to the same path and query. Ordinary Turbo forms stay as they are. `FlatPack::Button::DropdownItem::Component` with `url:`, `method:`, and `data: { fp_page_transition: "clear" }` writes that attribute on the submit button, including the phone and overflow collapse copy.

`page_transition_loader: true`, or a `page_transition_loader` slot, adds `.fp-page-transition-loader` on the shell. The default mark is the kit spinner and the word Loading. The slot replaces that mark. The loader sits in the cleared column, centred below the bar. It stays `hidden` until the visit is still pending after 400ms, so a fast visit does not flash it. `data-fp-page-transition-loader="visible"` on `<html>` shows it. The same events that end clearing hide it and cancel the timer: load, cache, a failed fetch, a fresh render, and Back. A preview render leaves a showing loader until the fresh response. Overlapping visits keep a visible loader and restart the wait only when it is still hidden. The region is `role="status"`. The default spinner is decorative. Under `prefers-reduced-motion`, the spinner pulses. On a page with this loader, Flatpack hides `.turbo-progress-bar` so the two waits do not compete. Turbo's own progress behaviour is unchanged. A `:clear` page without the loader still shows Turbo's bar.

## Accessibility
The bar is a `<header>` (or the `<header>` from `TopNav`). The column is `<main>`. The footer slot is `<footer>`. The photo is decorative. `FlatPack::Backdrop::Component` marks it `aria-hidden="true"`. Pass `alt=""` on the image. Under `prefers-reduced-transparency: reduce`, or when `filter: blur()` is unavailable, the photo is hidden and the tint becomes solid. The page-transition loader is `role="status"` and stays `hidden` until the wait is long enough to announce. The default spinner is decorative.

## Dependencies
- FlatPack install generator setup (`rails generate flat_pack:install`).
- The top bar uses `flat-pack--top-nav` for scroll frost. A button group in the column with `collapse: :menu` uses `flat-pack--button-group-menu`.
- The `background` slot renders `FlatPack::Backdrop::Component`.
- Tokens: `--page-layout-width-narrow`, `--page-layout-width-default`, `--page-layout-width-wide`, `--page-layout-width-full`, `--page-layout-padding-inline` (`var(--space-4)`, then `var(--space-6)` from `640px`), `--page-layout-padding-block` (`var(--space-6)`), `--page-layout-gap` (`var(--space-6)`), `--top-nav-height`, `--top-nav-background-color`, `--top-nav-border-color`, `--top-nav-backdrop-blur`, `--top-nav-fade-height`. The shell copies the chosen width onto `--page-layout-width`. That token is not in the theme file. Do not set it on `:root`. `[data-theme~="rounded"]` does not restate them. The larger `--space-*` steps on that theme make the padding generous. No token is tied to a photo colour. The photo uses `--backdrop-*`. `--backdrop-content-color` and `--backdrop-muted-content-color` alias the surface content colours. Rounded uses the hero overlay text tokens. `.fp-on-backdrop` opts page text in only inside `[data-flat-pack-layout-background]`. Put the class on the title, breadcrumb, top nav, link, or ghost button. Do not put it on a wrapper that is meant to recolour a card. A card inside the class keeps its own text.

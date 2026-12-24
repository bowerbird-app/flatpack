# Modal

## Purpose
Display layered dialog content with managed focus/keyboard/backdrop behavior.

## When to use
Use Modal for confirmation flows, forms, and detailed contextual content that should temporarily block page interaction. Use [Drawer](drawer.md) when the extra content should slide in from an edge instead of centering.

## Class
- Primary: `FlatPack::Modal::Component`

## Related classes
- `FlatPack::Modal::Screen` is the turbo-frame wrapper for a navigable screen. Helper: `flat_pack_modal_screen`.
- `FlatPack::Modal::PageNav` draws the shared header group for a dialog and a screen.

## Props
| name | type | default | required | description |
|---|---|---|---|---|
| `id` | String | `nil` | yes | DOM id for the modal root; also used to derive the title id. |
| `title` | String | `nil` | no | Header title when `header` slot is not provided. |
| `size` | Symbol | `:md` | no | Dialog width: `:sm`, `:md`, `:lg`, `:xl`, `:"2xl"`. |
| `scroll` | Symbol | `:body` | no | `:body` caps the dialog to the viewport and scrolls the body. `:page` sizes the dialog to its content and scrolls the overlay. |
| `sticky_footer` | Boolean | `false` | no | With `scroll: :page`, pin the footer to the bottom of the viewport while the overlay scrolls. Invalid with `:body`. |
| `body_height_mode` | Symbol | `:auto` | no | Body sizing mode: `:auto`, `:fixed`, `:min`. |
| `body_height` | String | `nil` | conditional | Required when `body_height_mode` is `:fixed` or `:min`; validated for safe CSS-length/expression characters. In `:page` mode these still size the body; they do not add a viewport cap. |
| `close_on_backdrop` | Boolean | `true` | no | Allow closing when clicking backdrop. |
| `close_on_escape` | Boolean | `true` | no | Allow closing on Escape. |
| `scrollbar` | Symbol | `:hidden` | no | `:hidden` hides the body bar when the body scrolls. `:visible` uses the browser bar. Anything else raises `ArgumentError`. `scroll: :page` leaves the overlay bar alone unless the body itself scrolls (`body_height_mode: :fixed`). |
| `navigable` | Boolean | `false` | no | Opt-in multi-screen navigation. Off keeps today’s markup and behaviour. |
| `src` | String | `nil` | with `navigable` | Turbo Frame URL loaded lazily on open. Required when `navigable: true`. Relative, `http`, and `https` only. Not a clickable `href`. |
| `origin` | Symbol | `:center` | no | Enter/exit origin. `:center` is today’s fade and scale (markup unchanged). `:trigger` grows the panel out of the control that opened it and shrinks back on close. Not a shape morph. |
| `align` | Symbol | `:center` | no | Dialog placement. `:center` is today’s top alignment on small screens and vertical centre from `sm`. `:start` keeps the dialog at the top on every viewport. Search modal uses `:start`. Anything else raises `ArgumentError`. |
| `body_class` | String | `nil` | no | Extra classes merged onto `.flat-pack-modal__body`, after the default body classes. Merged with `FlatPack::ClassMerger` (`tailwind_merge`), so a padding utility replaces the default `pt-[var(--modal-padding)]`. `pt-0`, `py-0`, and `p-0` drop that default. A class that does not conflict, such as `gap-2`, keeps it. `nil` or blank leaves the markup unchanged. The root still uses `class:`. |
| `padding` | Symbol | `:default` | no | `:default` or `:none`. `:default` keeps the dialog padding and the body's top padding. `:none` drops both so a picture or clip can meet the rounded edge. `rounded-[var(--modal-radius)]` and `overflow-hidden` stay, so the media is clipped to the corners. Anything else raises `ArgumentError`. `title` is required with `:none`. |
| `aside_position` | Symbol | `:left` | no | Side of the `aside` pane from the `md` breakpoint. `:left` or `:right`. Anything else raises `ArgumentError`. Ignored when the `aside` slot is empty. |
| `aside_width` | Symbol | `:third` | no | Width of the `aside` pane from the `md` breakpoint. `:narrow` is `25%`, `:third` is `33.333%`, `:half` is `50%`. Anything else raises `ArgumentError`. Ignored when the `aside` slot is empty. Below `md` the pane stays a full-width inset. |
| `page_nav` | Boolean | `false` | no | Opt-in header actions from the page nav registry. Off keeps today's markup. `true` with `navigable: true` raises `ArgumentError`. Navigable dialogs take `page_nav` on each `Modal::Screen`. |
| `page_nav_from` | Symbol, String | `:default` | no | Registry bucket. Same default as `Modal::Screen`. |
| `styles` | Hash, nil | `nil` | no | Role style map for registered links. Omit it for ghost at `:md`, and danger at `:md` for `:destructive`. |
| `style` | Symbol, nil | `nil` | no | Outlined group style. Omit it for `:default`. |
| `variant` | Symbol, nil | `nil` | no | `:outlined` or `:joined`. Omit it for `:outlined`. |
| `**system_arguments` | Hash | `{}` | no | HTML attributes on the modal root. `data-controller` and `data-action` tokens join the modal's own controller and actions. |

## Slots
| name | type | required | description |
|---|---|---|---|
| `header` | method/slot | no | Provides custom header content (replaces title text area). |
| `body` | method/slot | no | Provides main dialog body content. Scrolls inside the card when `scroll: :body`. A hidden bar is a named region ("Dialog") in the tab order. The width is `--pane-scrollbar-width`. A fade on `--pane-scroll-fade-size` marks the edge that has more content. The fade is a mask, so it turns off while a Popover inside the body is open. The menu can then paint past the card. |
| `footer` | method/slot | no | Provides footer action row content. |
| `aside` | method/slot | no | Optional side pane. Omit it and the dialog markup stays as it is. From `md` the pane sits full-bleed on the left or right. Below `md` it stacks under the header as a rounded inset. Cannot be used with `navigable: true` or `padding: :none`. |

## Variants
- Size variants via `size`.
- Scroll variants via `scroll` (`:body`, `:page`).
- Body sizing variants via `body_height_mode` (`:auto`, `:fixed`, `:min`).
- Origin variants via `origin` (`:center`, `:trigger`).
- Alignment variants via `align` (`:center`, `:start`).
- Padding variants via `padding` (`:default`, `:none`).
- Split layout via the `aside` slot, `aside_position` (`:left`, `:right`), and `aside_width` (`:narrow`, `:third`, `:half`).

## Example
```erb
<%= render FlatPack::Modal::Component.new(id: "invite-modal", title: "Invite member", size: :lg) do |modal| %>
  <% modal.body do %>
    <p class="text-sm">Send access to a new collaborator.</p>
  <% end %>

  <% modal.footer do %>
    <%= render FlatPack::Button::Component.new(text: "Cancel", style: :secondary) %>
    <%= render FlatPack::Button::Component.new(text: "Send invite") %>
  <% end %>
<% end %>
```

A picture or clip that should meet the corners. `padding: :none` drops the dialog padding and the body's top padding. The body is a column, so an inline picture does not leave a gap under the frame. Pass `title`. With no header slot, that title is visually hidden and still names the dialog. The close control floats on a surface chip in the top end. The × sits in the center of that circle. Header close buttons stay end-aligned, and the back button stays start-aligned. A header or footer keeps its own inset (`p-[var(--modal-padding)]` and `sm:p-[var(--modal-padding-wide)]`) so the text does not sit on the edge. Omit `padding`, or pass `:default`, and the markup matches a modal that never heard of this prop.

```erb
<%= render FlatPack::Modal::Component.new(
  id: "clip-modal",
  title: "Launch trailer",
  size: :xl,
  padding: :none
) do |modal| %>
  <% modal.body do %>
    <%= render FlatPack::Embed::Component.new(
      src: trailer_embed_url,
      title: "Launch trailer",
      aspect_ratio: "16/9",
      allowfullscreen: true
    ) %>
  <% end %>
<% end %>
```

```erb
<%= render FlatPack::Modal::Component.new(
  id: "stool-modal",
  title: "The stool",
  size: :lg,
  padding: :none
) do |modal| %>
  <% modal.body do %>
    <%= render FlatPack::Media::Component.new(
      src: stool_image_path,
      alt: "A pale wooden stool beside an open box of blue legs",
      width: 1280,
      height: 850,
      radius: :none
    ) %>
  <% end %>
<% end %>
```

A side pane for people, filters, or a short summary. Omit `aside` and the dialog stays the stacked card. From `md` the pane runs to the top, bottom, and outer edge, clipped by `--modal-radius`. `aside_width: :third` is the default (`33.333%`). `:narrow` is `25%`. `:half` is `50%`. Below `md` the header stays first, then the pane sits as a rounded inset, then the body and footer. `--modal-aside-surface-color`, `--modal-aside-radius`, `--modal-aside-padding`, `--modal-aside-width`, `--modal-aside-width-narrow`, `--modal-aside-width-third`, and `--modal-aside-width-half` style the pane. A theme or host can still override `--modal-aside-width`.

```erb
<%= render FlatPack::Modal::Component.new(
  id: "share-modal",
  title: "Share folder",
  size: :xl,
  aside_position: :left,
  aside_width: :third
) do |modal| %>
  <% modal.aside do %>
    <p class="text-sm">People with access</p>
  <% end %>

  <% modal.body do %>
    <p class="text-sm">Invite someone by email.</p>
  <% end %>

  <% modal.footer do %>
    <%= render FlatPack::Button::Component.new(text: "Done") %>
  <% end %>
<% end %>
```

`aside_width: :half` gives the pane half the dialog from `md`:

```erb
<%= render FlatPack::Modal::Component.new(
  id: "share-half-modal",
  title: "Share folder",
  size: :xl,
  aside_width: :half
) do |modal| %>
  <% modal.aside do %>
    <p class="text-sm">People with access</p>
  <% end %>

  <% modal.body do %>
    <p class="text-sm">Invite someone by email.</p>
  <% end %>
<% end %>
```

Drop the body's top padding on one modal:

```erb
<%= render FlatPack::Modal::Component.new(id: "invite-modal", title: "Invite member", body_class: "pt-0") do |modal| %>
  <% modal.body do %>
    <p class="text-sm">The body sits against the header.</p>
  <% end %>
<% end %>
```

A wrapping title keeps the close control on the first line:

```erb
<%= render FlatPack::Modal::Component.new(
  id: "long-title-modal",
  title: "Invite everyone who should see this thread before Friday",
  size: :sm
) do |modal| %>
  <% modal.body do %>
    <p class="text-sm">The close control stays on the first line when the title wraps.</p>
  <% end %>
<% end %>
```

Page-scroll overlay with pinned actions:

```erb
<%= render FlatPack::Modal::Component.new(
  id: "policy-modal",
  title: "Workspace policy",
  size: :lg,
  scroll: :page,
  sticky_footer: true
) do |modal| %>
  <% modal.body do %>
    <%# Long copy. The overlay scrolls; Save stays on screen. %>
  <% end %>

  <% modal.footer do %>
    <%= render FlatPack::Button::Component.new(text: "Cancel", style: :secondary) %>
    <%= render FlatPack::Button::Component.new(text: "Save changes") %>
  <% end %>
<% end %>
```

Navigable screens (opt-in). Default calls are unchanged. The body becomes a Turbo Frame whose id is `#{id}-screen`. Each screen is a server-rendered URL wrapped in `flat_pack_modal_screen` (or `FlatPack::Modal::Screen`). Links and forms inside use `data-fp-nav` — hosts do not write custom JavaScript.

```erb
<%= render FlatPack::Modal::Component.new(
  id: "gallery-editor",
  title: "Gallery",
  size: :lg,
  navigable: true,
  src: gallery_path
) %>
```

```erb
<%= flat_pack_modal_screen(modal_id: "gallery-editor", title: "Edit image") do |screen| %>
  <% screen.header_actions do %>
    <%# Optional controls next to the close button. %>
  <% end %>
  <% screen.footer do %>
    <%= render FlatPack::Button::Component.new(text: "Save", data: {fp_nav: "back"}) %>
  <% end %>

  <%= render FlatPack::Button::Component.new(
    text: "Edit photographer",
    href: photographer_path,
    data: {fp_nav: "push"}
  ) %>
<% end %>
```

On a dialog that is not navigable, `page_nav: true` draws that request's registrations into `.fp-modal__header-actions`, before Close. An empty bucket renders nothing. The title column uses `min-w-0 flex-1` in both modes so a header with actions does not shrink-wrap. Register a `CopyButton` with `style: :ghost, size: :md` when it belongs in that header. The group does not restyle a caller-supplied component.

```erb
<% register_page_nav component: FlatPack::CopyButton::Component.new(text: folder_url, label: "Copy link", style: :ghost, size: :md), role: :secondary %>
<% register_page_nav "Invite", invite_folder_path, role: :primary, icon: :plus %>
<%= render FlatPack::Modal::Component.new(id: "share-folder", title: "Share folder", page_nav: true, size: :"2xl", scroll: :page, aside_width: :half) do |modal| %>
  <% modal.aside do %>
    <p>People with access</p>
  <% end %>
  <% modal.body do %>
    <p>Invite someone by email.</p>
  <% end %>
<% end %>
```

`page_nav` defaults to `false`. Omit it and the screen markup stays the same. Pass `page_nav: true` to draw that request's registrations into `data-fp-screen-header-actions`. The navigable controller moves that slot into the dialog header, before Close. `page_nav_from` names the bucket. It defaults to `FlatPack::PageNavRegistry::DEFAULT_BUCKET` (`:default`). The group defaults to ghost at `:md` for `:primary` and `:secondary`, and danger at `:md` for `:destructive`, with `variant: :outlined` and `collapse: :menu`. Pass `styles:`, `style:`, and `variant:` when the screen should use another look. Those are the same options `page_nav_button_group` already takes. An empty bucket renders nothing. Explicit `header_actions` render first. The registered group follows. Close stays outside the group, last in the header. Below 768px the group is its menu trigger. That trigger uses the surface tokens and `--color-primary` so it sits with the ghost close control. Each frame response carries its own registrations, so the next screen replaces the group.

```erb
<% register_page_nav "Share", share_press_kit_path, role: :secondary, icon: :share %>
<% register_page_nav "Pack", pack_press_kit_path, role: :primary, icon: :plus %>
<%= flat_pack_modal_screen(modal_id: "gallery-editor", title: "Weekender", page_nav: true) do |screen| %>
  <% screen.header_actions do %>
    <%= render FlatPack::Button::Component.new(text: "Preview", style: :ghost, size: :sm) %>
  <% end %>
<% end %>
```

Keep the 0.3.13 buttons. `styles:` is `FlatPack::PageNavRoleStyles::SOLID`. `variant: :joined` is the plain group.

```erb
<%= flat_pack_modal_screen(
  modal_id: "gallery-editor",
  title: "Weekender",
  page_nav: true,
  styles: FlatPack::PageNavRoleStyles::SOLID,
  variant: :joined
) %>
```

Grow from the control that opened it. Default calls stay on `:center`. Logic lives in `trigger_origin.js` so Drawer can reuse it later. Picker, Modal Filter, and other Modal hosts stay on `:center` unless they pass `origin:`.

```erb
<%= render FlatPack::Modal::Component.new(id: "invite-modal", title: "Invite member", origin: :trigger) do |modal| %>
  <% modal.body do %>
    <p class="text-sm">Send access to a new collaborator.</p>
  <% end %>
<% end %>
```

`origin: :trigger` measures the opening control (the click target or its closest `[data-modal-id]`, or `document.activeElement` for a keyboard open). The panel starts translated and scaled over that rect, then eases to identity on `--duration-slow` / `--easing-enter`. Close remeasures the control and reverses on `--duration-base` / `--easing-exit`. Only `transform` and `opacity` animate. Backdrop fade is unchanged.

It falls back to the `:center` fade and scale when:

- No trigger is known (programmatic open, Turbo Stream, or open on page load)
- The trigger was removed or is fully off-screen
- `prefers-reduced-motion: reduce` (fade only, same as today)
- The viewport is narrower than `640px` (`sm`). Near-full-width cards growing from a corner look wrong on a phone.

Works with every `size`, `scroll: :body`, and `scroll: :page` (including `sticky_footer: true`). Focus still moves into the dialog and back to the trigger.

With `navigable: true`, only the first open and the final close use the trigger motion. Screen-to-screen navigation is unchanged.

`data-fp-nav` values: `push` (load into the frame and stack the URL), `back` (re-fetch the previous URL; DOM is not cached), `close` (clear history and close), `replace` (update the current URL without growing the stack), `reset` (clear the stack and make this URL the root). Closing the dialog clears history. Reopening starts at `src`. Browser history is not used (`pushState` is not called).

The header is managed: title comes from the current screen, a back arrow appears only when the stack has a previous URL, and close stays. Title changes are announced (`aria-live`). Focus moves to the heading (or the remembered control on back). One dialog and one focus trap for the whole flow. Escape still closes.

A control that opens the dialog can set `data-modal-title` on the same element as `data-modal-id`. That text is the heading as soon as the dialog opens, before the frame returns. When the screen loads, its `data-title` replaces it. Closing the dialog clears the heading, so the next open does not keep the previous screen's title. A trigger without `data-modal-title` does not set one.

```erb
<%= render FlatPack::Button::Component.new(
  text: "Files",
  data: { modal_id: "gallery-editor", modal_title: "Files" }
) %>
```

While a screen loads, title and text skeletons sit over the body. A request with `X-Sec-Purpose: prefetch` does not show that skeleton. Hovering a link inside the frame is that request, and the current screen stays put. The skeleton shows for a frame visit and for a form aimed at the frame, then hides when the frame loads. If the frame request fails (missing frame, network, or non-2xx), an error state with **Try again** is shown. A prefetch failure does not show that error.

`[data-fp-screen-header-actions]` and `[data-fp-screen-footer]` stay in the frame markup until `flat-pack--navigable` moves their children into the dialog header and footer. Kit CSS sets those slots to `display: none` while they are inside `[data-flat-pack--navigable-target="frame"]`, so the dialog does not grow by the slot height during the swap. A standalone `FlatPack::Modal::Screen` outside that frame still shows the slots in place.

Navigation lives in `flat-pack--navigable`, attached next to `flat-pack--modal` only when `navigable: true`. Drawer can reuse that controller later. `header` and `body` slots are invalid with `navigable: true`; screens supply title, body, and actions.

## Open and close events

The modal root dispatches these events. Each one bubbles.

`flat-pack:modal-opened` fires from `open()` after the root is visible (`hidden` is removed and `aria-hidden` is `false`). A later `open()` while the modal is already open and not closing does not fire again. An `open()` that interrupts a close does fire.

`flat-pack:modal-closed` fires at the start of `close()`, before the exit timeout. A host can stop playback while the panel is still leaving. `turbo:before-cache` fires the same event when it snaps an open modal shut. If `close()` already started, that snap does not fire a second time.

`flat-pack:overlay-settled` still fires on the dialog after the enter transition. `flat-pack:modal-close` is the inbound command from `flat_pack_modal_close`. It is a different event. Listening for `flat-pack:modal-closed` does not close the modal.

A host controller on the same root receives both events. Pass it through `data:`:

```erb
<%= render FlatPack::Modal::Component.new(
  id: "clip-modal",
  title: "Clip",
  data: {
    controller: "clip-player",
    action: "flat-pack:modal-opened->clip-player#mount flat-pack:modal-closed->clip-player#stop"
  }
) do |modal| %>
  <% modal.body do %>
    <p class="text-sm">The player mounts when the dialog opens and stops when it closes.</p>
  <% end %>
<% end %>
```

The root `data-controller` is `clip-player flat-pack--modal`. The root `data-action` keeps the host actions and the modal actions (`keydown.tab`, and `keydown.esc` when escape close is on).

## Close after a save

A form inside the dialog can close it after a successful save. The response is a Turbo Stream. The host does not add JavaScript.

```ruby
def update
  title = params.dig(:note, :title).to_s.strip
  if title.blank?
    render :edit, status: :unprocessable_entity, formats: [:html]
    return
  end

  render turbo_stream: [
    turbo_stream.replace(
      "note-status",
      render_to_string(
        FlatPack::Badge::Component.new(id: "note-status", text: "Saved", style: :success)
      )
    ),
    turbo_stream.flat_pack_modal_close("note-modal", toast: { text: "Note saved", style: :success })
  ]
end
```

`flat_pack_modal_close` runs the same close path as the header control. History resets, focus returns to the control that opened the dialog, and the scroll lock drops. That is true when `navigable` is on and when it is off. An id that is not on the page does nothing.

`toast:` is optional. When you pass it, `text` is required and `style` is a [Toast](toast.md) style (`:info`, `:success`, `:warning`, or `:danger`). The default style is `:info`. The text is escaped plain text. The toast is appended to the page's [Toast Region](toasts.md). If the page has no region, the action creates one with that component's classes and live-region attributes, then reuses it. Omit `toast:` and no toast is shown.

A navigable form that returns `422` renders that response into the frame. The errors stay on the screen. The history stack is left as it was. `5xx` and a network failure still show the error panel with **Try again**.

`data-fp-nav="close"` is unchanged. It still closes without submitting the form.

The dummy page is `/demo/modals/note`.

## Overlay scroll and insets
Opening a modal moves the overlay to `document.body` (the same slot pattern as Drawer) and locks `document.body` (`overflow: hidden` and `overscroll-behavior: none`, same lock count as Drawer and Command palette). The overlay is not clipped to the scrolling pane, and it is not scoped to that pane. The frost is `z-[var(--z-scrim)]` and the dialog wrapper is `z-[var(--z-modal)]`, so both cover the sidebar and the top nav. Close and `turbo:before-cache` put the overlay back in its slot. Focus and the scroll lock survive the move. The overlay itself is `overflow-y-auto` and uses `overscroll-behavior: contain`, so a fling does not scroll the page underneath. The dim and the blur sit on a fixed sibling of the dialog (`pointer-events: none`). That sibling is not an ancestor of the menu, so `backdrop-filter` leaves the menu's fixed position on the viewport. The overlay wrapper stays at opacity 1. The frost sibling fades its own opacity, so the blur samples the page during the fade. Clicks on the dim still use the layer inside the scrolling wrapper. On `turbo:before-cache` the controller hides itself immediately (no exit animation), dispatches `flat-pack:modal-closed` when the modal was open and not already closing, and releases its own lock count, so a restored page is never an open dialog or a stuck `overflow: hidden`. Nested open modals each decrement once. A close already in flight does not decrement again.

`scroll: :body` (default) keeps today’s card: the dialog is capped with `.fp-modal-dialog-cap` (`100dvh` minus padding, `100vh` fallback) and `.flat-pack-modal__body` scrolls inside.

`scroll: :page` drops that cap, `overflow-hidden`, and the body’s internal scroller. The dialog grows with its content. The overlay is the scroller. Opening resets `scrollTop` to `0`. Short dialogs still sit like today (top-aligned on small screens, vertically centred from `sm` via `sm:my-auto`). Tall dialogs start at the top. `sticky_footer: true` pins the action row to the bottom of the viewport and the header to the top.

The clickable dim sits inside the wrapper so a click on the margin still closes after the overlay has scrolled. Clicks inside the dialog do not.

The dialog wrapper uses `.fp-overlay-pad` so padding is at least `1rem` (`1.5rem` from the `sm` breakpoint) and never less than the device safe-area insets. That rule is unlayered, the same as `.fp-top-nav`, so host Tailwind preflight (`* { padding: 0 }` in `@layer base`) cannot zero it when Flatpack CSS is linked first. While a page-scroll modal is open, the overlay lays out as a block (`[data-fp-modal-scroll="page"].flex`). A flex overlay would stretch the wrapper to the viewport. A tall dialog would overflow that box, and the bottom padding would not be part of the scroll height. Block layout lets the wrapper grow, so the bottom inset matches the top at the end of the scroll. `scroll: :body` stays a flex overlay. The wrapper ignores pointer events, and the dialog accepts them, so a click on the dimmed area reaches the backdrop. Hosts need `viewport-fit=cover` on the viewport meta for those insets to be non-zero. See [Installation](../installation.md).

## Accessibility
- Renders `role="dialog"`, `aria-modal="true"`, and `aria-labelledby` bound to the header id.
- With `padding: :none` and no header, the title is an `h2` with `sr-only` and that same id, so the dialog still has a name. The close control keeps `aria-label` from `flatpack.modal.close` and the inset focus ring. Its chip uses `--surface-background-color`, `--surface-content-color`, and `--color-primary`.
- A click on the dimmed backdrop closes when `close_on_backdrop` is on. `isBackdropClick` in `flat_pack/click_outside.js` is true when the event target is the backdrop element. A click inside the dialog is not. Escape close stays on this controller.
- Escape/backdrop close controls are configurable. The header close control is a ghost icon-only Button. `.fp-modal__close` maps `--modal-close-icon-color` and `--modal-close-icon-hover-color` onto that button. The header stays `items-start` so a wrapped title still stacks under the first line. Close uses `-mt-[calc((var(--hit-target-min)-calc(var(--text-lg)*var(--leading-normal)))/2)]` so the X sits on that first line, and `-me-[var(--space-1)]` so the glyph meets the dialog content edge (the control's own padding). A close-only row (no title) gets the inline pull only. Navigable back mirrors that on the leading edge (`-ms-[var(--space-1)]` and the same first-line offset). The action stays `flat-pack--modal#close`. The navigable back control is the same Button, hidden until a screen asks for it.
- Tab cycles inside the dialog. The trap is wired as `keydown.tab->flat-pack--modal#handleKeydown` even when Escape close is off. The cycle is `trapTab` in `flat_pack/focus_trap.js` with `{ modal: true }`: disabled controls, hidden inputs, and `aria-hidden` controls are skipped, focus returns to the dialog when nothing inside can take Tab, and Tab wraps when focus is outside the dialog. The dialog itself is `tabindex="-1"` so it can take focus when nothing else inside is focusable.
- Ensure trigger and focus-management behavior are implemented in the modal controller usage flow.
- Under `prefers-reduced-motion: reduce`, the dialog fades without scale. Enter uses `--duration-slow` / `--easing-enter`; exit uses `--duration-base` / `--easing-exit`. A close in flight can reverse. The frost layer uses those same durations. The overlay wrapper does not fade. `:center` writes the Tailwind v4 `scale` property (not `transform`). `:trigger` writes `transform` and `opacity` from `trigger_origin.js` and falls back to that fade when the trigger cannot be used.
- When the enter transition ends, the dialog clears that inline motion (`scale`, `translate`, `rotate`, `transform`, and `transition`) and drops the `scale-95` and `motion-reduce:scale-100` utilities. Those utilities exist only while the dialog is moving. A `position: fixed` menu inside the dialog, such as Popover or a font swatch, then sits under its trigger and stays visible. Exit and `origin: :trigger` still animate. Reduced motion clears the same styles immediately. If the transition never ends, a timeout at `--duration-slow` plus 50ms clears them.
- Navigable modals keep one `role="dialog"` and update `aria-labelledby` through the stable title id. A polite live region announces the new title. The back button is omitted from the tab order until there is a previous screen.

## Dependencies
- FlatPack install generator setup (`rails generate flat_pack:install`).
- Stimulus controller: `flat-pack--modal`.
- Navigable only: Stimulus controller `flat-pack--navigable`, Turbo Frames, and `src` responses that include a matching `<turbo-frame id="{modal_id}-screen">`.

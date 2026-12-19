# Inline Edit

## Purpose
Edit a heading or paragraph in place. The same element becomes `contenteditable`. Type, size, weight, and wrapping stay put. No bordered field appears.

## When to use
Use Inline Edit on a show page when people change a title, a short note, or a rich blurb without opening a form. Prefer a normal Text Input inside a form when the field sits in a settings layout. Prefer Content Editor when the page already has an Edit / Save / Cancel bar around a long HTML body.

## Class
- Primary: `FlatPack::InlineEdit::Component`

## Props
| name | type | default | required | description |
|---|---|---|---|---|
| `name` | String | — | yes | Hidden input name, and the key sent to `update_url:`. |
| `value` | String | `nil` | no | Starting text. `:rich` is sanitized with `RichTextSanitizer`. |
| `tag` | Symbol | `:span` for `:text`, `:div` otherwise | no | Element to render when there is no block. Allowed: `:span`, `:h1`–`:h6`, `:p`, `:div`. |
| `mode` | Symbol | `:text` | no | `:text` is one line (Enter saves, newlines blocked). `:plain` is multi-line (Enter newline, Cmd/Ctrl+Enter saves). `:rich` shows the Content Editor bubble toolbar. |
| `update_url` | String | `nil` | no | Self-save URL. Sanitized (`http`, `https`, `mailto`, `tel`, or relative). Omit to sync only the hidden input. |
| `method` | Symbol | `:patch` | no | Request method for `update_url:`. Allowed: `:patch`, `:put`, `:post`. |
| `label` | String | `"Edit text"` | no | Accessible name (`aria-label`). |
| `placeholder` | String | `"Untitled"` | no | Faint text when the surface is empty and not focused. Hidden while focused or editing. The surface stays at least `--inline-edit-min-width`. |
| `maxlength` | Integer | `nil` | no | Component-enforced character limit. |
| `required` | Boolean | `false` | no | Component-enforced. Empty save shows an error and does not request. |
| `save_on_blur` | Boolean | `true` | no | Save when the surface loses focus. |
| `cue` | Symbol | `:highlight` | no | Rest hint. Allowed: `:highlight` (default), `:tint` (same paint), `:underline`, `:none`. |
| `placement` | Symbol | `:top_right` | no | Corner for the status icon. Allowed: `:top_right`, `:bottom_right`, `:top_left`, `:bottom_left`. |
| `radius` | Symbol | `nil` | no | Corner of the hover, saving, and saved wash. `nil` keeps `--inline-edit-radius`. Allowed: `:none`, `:sm`, `:md`, `:lg`, `:full`. An unknown value raises `ArgumentError`. |
| `**system_arguments` | Hash | `{}` | no | Extra HTML attributes. In tag mode, `class:` lands on the editable tag. In wrap mode, extras land on the wrapper. |

## Slots
- Default block: the wrapped markup stays as-is. The controller edits `data-inline-edit-target`, then the first heading, then the first `p`. A heading wins over an earlier tagline `p` (Hero wrap).

## Variants
- **Text** (`mode: :text`): single line. Enter saves. Paste is plain. Newlines are stripped. Deleting the last character leaves the field empty, with the caret at the start. A leftover break is not kept as a space.
- **Plain** (`mode: :plain`): multi-line. Cmd/Ctrl+Enter saves.
- **Rich** (`mode: :rich`): selection shows the Content Editor bubble. No Edit / Save / Cancel bar. The page, or a Turbo Frame response, renders that bubble once inside a `<template>`. The active rich field mounts it while editing. A second rich field takes the same toolbar.
- **Cue** (`cue:`): highlight (default) is one wash on the field. The wrapper is a block, or an inline-block when the field sits in a line. Hover and keyboard Tab (`:focus-visible`, before edit) paint `--inline-edit-hover-bg` once, with `--inline-edit-radius`. The default theme uses `--radius-sm`. The rounded theme uses `--radius-xl`, the same step as its cards and menus. `radius:` sets the token on the field. A wrapped field is one block, so a larger corner rounds that block. The lines do not each grow a halo. Padding on that box is offset by a matching negative margin, so the words do not move. Wrapped lines do not each grow a halo. While editing there is no wash: only the text and caret, even if the pointer stays over the words. `:tint` is the same paint. `:underline` is a rest line under the words. `:none` stays quiet until keyboard focus, then uses the same single wash. Pointer is `cursor: text`.
- **Status** (`placement:`): a round icon inside the field. It scales with the type. Hover or keyboard focus shows a pencil in the text colour, on a translucent wash of that colour with a fine border. Saving shows the spinner in the text colour. A successful save shows a check for about 1.5s. An error shows an alert icon and leaves the field wash alone. Saved and error keep the success and danger icon colours on that same wash. Default corner is `:top_right`. `--inline-edit-status-inset` is the gap between the circle and the wash. On a top corner, a short single line centers the circle in the field. A taller field keeps it on the first line, at that inset. Bottom corners always sit at the inset. The gutter is the circle plus that inset on both sides of it. Top corners reserve that gutter beside the words. Bottom corners reserve it under the words, so the line does not shift sideways. The icon is decorative. The textbox stays the only tab stop. Saving, Saved, and the error words are a Flatpack tooltip on the icon. Hover opens it. Keyboard focus on the textbox opens it too. There is no Editing label.

## Example

```erb
<%= render FlatPack::InlineEdit::Component.new(
  tag: :h1,
  value: @kit.title,
  name: "kit[title]",
  update_url: kit_path(@kit),
  label: "Kit title",
  placeholder: "Untitled kit"
) %>
```

### Keep a PageTitle look

```erb
<%= render FlatPack::InlineEdit::Component.new(
  name: "kit[title]",
  update_url: kit_path(@kit)
) do %>
  <%= render FlatPack::PageTitle::Component.new(title: @kit.title) %>
<% end %>
```

### Rich blurb

```erb
<%= render FlatPack::InlineEdit::Component.new(
  tag: :div,
  mode: :rich,
  value: @kit.intro_html,
  name: "kit[intro]",
  update_url: kit_path(@kit)
) %>
```

### Hidden field only

```erb
<%= form_with url: kit_path(@kit), method: :patch do %>
  <%= render FlatPack::InlineEdit::Component.new(
    tag: :h2,
    value: @kit.title,
    name: "kit[title]",
    label: "Kit title"
  ) %>
  <%= render FlatPack::Button::Component.new(text: "Save kit", type: :submit) %>
<% end %>
```

## Accessibility
- Rest is focusable (`tabindex="0"`, `role="textbox"`, `aria-label`, `aria-placeholder`). `aria-multiline` is set when `mode` is not `:text`. A wrapped heading gets the same `aria-placeholder` when the controller connects.
- An empty field shows its placeholder at rest. Focus or editing hides it, and the caret sits at the left edge of the first line. Blur brings the placeholder back when the field is still empty. The empty line keeps its height. `--inline-edit-min-width` (default `8ch`) is the floor on every surface. Activating an empty field locks its width to the rendered width, placeholder included, so the pencil stays put. Blur clears that lock. Text wider than the lock still grows the field.
- Keyboard Tab before edit shows the hover wash via `:focus-visible`, and the pencil in the status corner. Click or Enter starts editing; the wash drops so only the caret remains. Escape restores the last saved value.
- The status icon sits inside the field (`placement:`, default top right). It is `aria-hidden` and not a tab stop. Hover or keyboard focus shows a pencil in the text colour, on a translucent wash of that colour. Saving shows the spinner in the text colour. Saved shows a check for about 1.5s, then fades. An error shows an alert icon on that same wash, in the danger colour. There is no error wash and no error underline. Saving, Saved, and the error words are a Flatpack tooltip on that icon (`role="tooltip"`), not a native `title`. Hover opens it. Focusing the textbox opens it while those words are showing. There is no Editing label and no second tab stop. The live region already speaks those words. `--inline-edit-status-inset` keeps the circle off the wash edge. Top corners center the circle in a short field, and sit on that inset once the field is tall enough that the center would fall lower. Bottom corners keep the inset. Top corners keep a side gutter. Bottom corners keep the gutter under the words.
- Saving announces through an `aria-live` polite region. Failure restores the value, sets `aria-invalid`, and reads the error. The field colour does not change.
- `prefers-reduced-motion: reduce` drops the wash and icon motion. The saved check skips the 1.5s hold and stays only briefly, then disappears. The tooltip and the live region still carry the words.

## Dependencies
- Stimulus controller `flat-pack--inline-edit`.
- Stylesheet `flat_pack/inline_edit.css`. `flat_pack/application.css` imports it with `@import url("inline_edit.css")`, and Propshaft serves the digested file. A layout that links `flat_pack/application` does not need a separate `inline_edit` tag.
- Tokens `--inline-edit-caret-color`, `--inline-edit-hover-bg`, `--inline-edit-focus-color`, `--inline-edit-cue-color`, `--inline-edit-placeholder-color`, `--inline-edit-placeholder-hover-color`, `--inline-edit-min-width`, `--inline-edit-status-size`, `--inline-edit-status-inset`, `--inline-edit-radius`, `--radius-full`, `--duration-fast`, `--easing-standard`, `--toast-success-icon-color`, and `--toast-danger-icon-color` (light and dark). Hover (and keyboard `:focus-visible` before edit) uses `--inline-edit-hover-bg`, a 12% mix of the text colour. The caret uses `--inline-edit-caret-color`, which defaults to the text colour. `--inline-edit-focus-color` stays the brand colour. Placeholder copy darkens a little on hover and keyboard focus. `--inline-edit-min-width` defaults to `8ch` on every surface, in text, plain, and rich. A host sets it on a parent to change the floor. `--inline-edit-status-size` defaults to `clamp(1.5rem, 0.7em, 3rem)`, so body text keeps a 1.5rem mark and a display title stops at 3rem. The gutter is that size plus the inset. The field copies the text’s size and colour onto itself so those `em` and `currentColor` values match the words, including when the type sits on the text rather than the wrapper. A resize or a `data-theme` change measures again. The pencil uses the text colour. The check uses `--toast-success-icon-color`. The alert uses `--toast-danger-icon-color`. An error does not tint the field.
- Status words use `FlatPack::Tooltip::Component` (`tag: :span`, so the bubble stays valid inside the inline wrapper). Top corners open the tooltip above the icon. Bottom corners open it below.
- Status glyphs are `FlatPack::Shared::IconComponent` (`pencil`, `check`, `exclamation-triangle`) and `FlatPack::Spinner::Component` at `:sm`. The spinner stays `aria-hidden` (`label: nil`).
- The surface uses `white-space: pre-wrap` at rest and while editing. That matches the UA `contenteditable` wrap, so a wrapped headline does not grow when the caret appears.
- The field’s padding and the status gutter are unlayered. A host preflight rule `* { padding: 0; margin: 0 }` would otherwise drop them, and the icon would sit on the words.
- `:rich` reuses the Content Editor balloon (`FlatPack::Shared::ExecCommandBalloon` and `exec_command_bubble.js`). Inline edit renders that balloon once per page or Turbo Frame, inside `<template data-flat-pack-inline-edit-toolbar>`, and mounts it on the field being edited. Button titles stay on the `content_editor.*` keys. Content Editor still renders its own balloon in place. One theme observer on `<html>` remeasures every inline edit when `data-theme` or the viewport changes.
- `update_url:` requests send `name=value` with the CSRF token and `Accept: text/vnd.turbo-stream.html`. Turbo Stream bodies are applied with `Turbo.renderStreamMessage`.
- Events: `flat-pack:inline-edit:save` (cancelable), `flat-pack:inline-edit:saved`, `flat-pack:inline-edit:error`.

# Cover

A full-width banner, with an optional emblem sitting on its bottom edge.

## Purpose
Give a page or a card a photo band, or a plain fill when there is no photo, and let one foreground element straddle the bottom of that band.

## When to use
Use Cover at the top of a page or section, or as the `cover` slot on `FlatPack::Card`. The host writes whatever comes next. Cover does not take a name, an email, or other profile fields.

Do not use it for a hero with a headline on the photo (`FlatPack::Hero`) or for a photo inside card padding (`FlatPack::Card::Media` and `FlatPack::Media`).

## Class
- Primary: `FlatPack::Cover::Component`
- Related classes: `FlatPack::Card::Component`, `FlatPack::Avatar::Component`

## Props
| name | type | default | required | description |
|---|---|---|---|---|
| `src` | String, nil | `nil` | no | Image URL. Relative paths and `http` / `https` are kept. Blank and `nil` render the fill with no image. Anything else that fails `FlatPack::AttributeSanitizer` raises `ArgumentError`. A non-string raises `ArgumentError`. |
| `alt` | String, nil | `""` | no | Image description. `""` marks the photo as decorative. `nil` becomes `""`. A non-string raises `ArgumentError`. |
| `aspect_ratio` | String, nil | `"3/1"` | no | Banner shape when `height:` is omitted. `"16/9"`, `"4/3"`, `"1/1"`, `"3/1"`, or another `width/height` pair. `nil` uses `"3/1"`. Anything else raises `ArgumentError`. |
| `height` | Symbol, nil | `nil` | no | Fixed banner height: `:sm` (8rem), `:md` (12rem), `:lg` (16rem). Replaces the aspect ratio. Not Embed or Chat `height`. `nil` keeps `aspect_ratio:`. Unknown values raise `ArgumentError`. |
| `radius` | Symbol, nil | `:default` | no | Banner corners, separate from padding. `:default` (`--media-radius`), `:none`, `:sm`, `:md`, `:lg`, `:xl`, `:xxl`, `:xxxl`. `nil` is `:default`. Unknown values raise `ArgumentError`. On a card `cover` slot the top corners follow the card instead. |
| `background` | Symbol, nil | `:neutral` | no | Fill behind the image, and the whole banner when `src:` is blank. `:neutral` (`--surface-muted-background-color`), `:shaded` (`--card-background-shaded`), `:brand` (`--card-background-brand-subtle`), `:none` (transparent). `nil` is `:neutral`. Unknown values raise `ArgumentError`. |
| `align` | Symbol, nil | `:center` | no | Where the `overlap` slot sits on the bottom edge. `:start`, `:center`, `:end`. `:center` adds no modifier. `nil` is `:center`. Unknown values raise `ArgumentError`. |
| `**system_arguments` | Hash | `{}` | no | HTML attributes on the root. A `style` is kept and the banner variables are appended. |

## Slots
| name | type | required | description |
|---|---|---|---|
| `overlap` | slot (`overlap`) | no | One emblem on the bottom edge: `FlatPack::Avatar`, a logo, or any other element. A ring in `--flat-pack-surface-fill` (or `--surface-background-color` outside a card) follows that element's own corner. The slot stays in the cover, and the lower half is reserved so the next block clears it. |

## Variants
- Align: `:start`, `:center`, `:end`.
- Background: `:neutral`, `:shaded`, `:brand`, `:none`.
- Height: none (aspect ratio), `:sm`, `:md`, `:lg`.

Inside `FlatPack::Card`, call `card.cover` instead of rendering Cover in the body. The card stays `overflow-visible` unless it also has a `media` slot. The banner's top corners use `max(0px, var(--card-radius) - var(--card-border-width))`. The bottom of the banner stays square so it meets the card. With `body_align: :center` or `:end` on a stacked card, the body text follows that alignment. The cover itself stays at the top.

The overlap's box is as tall as the emblem. The emblem is shifted up by half that height, so half of it covers the banner and the other half of the box is empty space. That empty half is the gap before the next content.

## Example
```erb
<%= render FlatPack::Cover::Component.new(src: photo_path, alt: "North window") do |cover| %>
  <% cover.overlap do %>
    <%= render FlatPack::Avatar::Component.new(initials: "JP", size: :"2xl", show_tooltip: false) %>
  <% end %>
<% end %>
```

No photo:

```erb
<%= render FlatPack::Cover::Component.new(alt: "") do |cover| %>
  <% cover.overlap do %>
    <%= render FlatPack::Avatar::Component.new(initials: "NB", size: :"2xl", show_tooltip: false) %>
  <% end %>
<% end %>
```

On a card, with the words centered:

```erb
<%= render FlatPack::Card::Component.new(padding: :none, body_align: :center) do |card| %>
  <% card.cover(src: photo_path, alt: "Oak stool by a north window") do |cover| %>
    <% cover.overlap do %>
      <%= render FlatPack::Avatar::Component.new(initials: "JP", size: :"2xl", show_tooltip: false) %>
    <% end %>
  <% end %>
  <% card.body(padding_top: 1) do %>
    <p>June Park</p>
  <% end %>
<% end %>
```

Start edge:

```erb
<% card.cover(src: photo_path, alt: "Packaging on a bench", align: :start) do |cover| %>
  <% cover.overlap do %>
    <%= render FlatPack::Avatar::Component.new(initials: "HS", size: :"2xl", show_tooltip: false) %>
  <% end %>
<% end %>
```

## Accessibility
`alt:` is the photo's name. Use `""` when the photo adds nothing the surrounding text does not already say. The overlap is normal content, so an avatar keeps its own name. The ring is decorative. There is no extra live region and no keyboard handler. Do not put a link in the overlap when the card itself is an `href`.

## Dependencies
- `FlatPack::Card` for the flush top of a card. Cover does not require it.
- `.fp-cover` in `app/assets/stylesheets/flat_pack/application.css`.
- The ring reads `--flat-pack-surface-fill` on a card and `--surface-background-color` elsewhere. The neutral fill reads `--surface-muted-background-color`.
- No Stimulus controller.

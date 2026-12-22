# Input Components

## Purpose
Provide a consistent set of text, choice, and file form inputs with shared validation styling and accessible labeling patterns.

## When to use
Use these components when you need FlatPack-styled form controls with consistent error handling, required/disabled states, and optional interactive behaviors. This guide also covers Select-based nested multiselects for hierarchical parent/child choices.

## Class
- Primary: `FlatPack::TextInput::Component`
- Related classes: `FlatPack::PasswordInput::Component`, `FlatPack::EmailInput::Component`, `FlatPack::PhoneInput::Component`, `FlatPack::SearchInput::Component`, `FlatPack::TextArea::Component`, `FlatPack::UrlInput::Component`, `FlatPack::NumberInput::Component`, `FlatPack::DateInput::Component`, `FlatPack::DateRangeInput::Component`, `FlatPack::DateTimeInput::Component`, `FlatPack::TimeInput::Component`, `FlatPack::FileInput::Component`, `FlatPack::ImageInput::Component`, `FlatPack::Checkbox::Component`, `FlatPack::RadioGroup::Component`, `FlatPack::Select::Component`, `FlatPack::Combobox::Component`, `FlatPack::Switch::Component`, `FlatPack::IconPicker::Component`
- Choosing a Heroicon by sight is [Icon Picker](icon_picker.md).
- One picture with a preview and a remove control is [Image Input](image_input.md).
- A dropzone or a button that picks files is [File Input](file_input.md). The host uploads them.
- Internal (not a host-facing API): text-like inputs and Select compose `FlatPack::FormField::Component` for the shared label / help_text / error wrapper, and `FlatPack::FormField::ControlStyles` for the box class list. Padding and type size come from `--control-padding-x/y-*` and `--control-font-size-*`, the same tokens as `Button`. Keep rendering the public input components above — do not switch hosts to FormField.
- A single-line field and a `FlatPack::Button::Component` of the same `size` share a height. Both read `--control-padding-x-*`, `--control-padding-y-*`, and `--control-font-size-*`, and both have a 1px border. `:sm` is `--space-3` / `--space-1` and `--text-xs` (`fp-control-size-sm`). `:md` is the default: `--space-4` / `--space-2` and `--text-sm` (`fp-control-size-md`). `:lg` is `--space-5` / `--space-3` and `--text-base` (`fp-control-size-lg`). `fp-type-control` still sets weight and tracking. `round: true` changes the corner. `TextArea` uses the `:md` tokens and stays multiline. It does not accept `size:`. `--form-control-padding-x` and `--form-control-padding-y` alias the `:md` padding for kit CSS that is not a sized control.
- Related Stimulus controller: `flat-pack--nested-multiselect` for legacy hierarchical checkbox groups that submit hidden inputs.
- Related docs: [Fieldset](fieldset.md) (`FlatPack::Fieldset::Component`) for a titled group of controls, [Range Input](range-input.md) (`FlatPack::RangeInput::Component`), [Combobox](combobox.md) (`FlatPack::Combobox::Component`), [Color Swatch](color-swatch.md) (`FlatPack::ColorSwatch::Component`), [Font Swatch](font-swatch.md) (`FlatPack::FontSwatch::Component`)

## Props
Common props used across most input components:

| name | type | default | required | description |
| --- | --- | --- | --- | --- |
| `name` | String | none | yes | Field name submitted with the form. |
| `value` | String, Numeric, Date, Time, DateTime | `nil` | no | Current value. Supported value types vary by component. |
| `placeholder` | String | `nil` | no | Placeholder text for text-like inputs. |
| `label` | String | `nil` | no | Visible label text. |
| `help_text` | String | `nil` | no | Optional plain-text guidance. Text inputs render it below the control. Checkbox and Switch render it under the label, beside the control. RadioGroup renders it under the group. Same muted text style as character counts. Only plain `String` values are accepted; HTML-like content is escaped as text. |
| `error` | String | `nil` | no | Error message; enables invalid styling and `aria-describedby`. Checkbox and Switch render it in the same column as the label. RadioGroup renders it under the group. |
| `chrome` | Symbol | `:field` | no | `:field` keeps the bordered control. `:cell` drops the border, radius, and background so a collection editor cell can draw them. Text input, email, phone, URL, number, password, search, text area, date, time, date-time, select, and icon picker accept it. Any other name raises `ArgumentError`. |
| `round` | Boolean | `false` | no | `true` uses `--form-control-round-radius` (`--radius-full` on every theme). A single-line field becomes a pill. Pair it with `Button` `round: true`. `false` keeps `--form-control-radius`. `chrome: :cell` stays `rounded-none`. Anything other than `true` or `false` raises `ArgumentError`. Text input, email, phone, URL, number, password, search, date, time, date-time, select, and icon picker accept it. `TextArea` does not. Horizontal padding stays `--form-control-padding-x`. |
| `disabled` | Boolean | `false` | no | Disables interaction and submission for the control. |
| `required` | Boolean | `false` | no | Marks the control as required. |
| `**system_arguments` | Hash | `{}` | no | Standard HTML attributes (`id`, `class`, `data`, `aria`, etc.). |

Component-specific props:

| name | type | default | required | description |
| --- | --- | --- | --- | --- |
| `rows` | Integer | `3` (`1` when `variant: :chat`) | no | Initial row count (`TextArea` plain mode only; ignored when `rich_text: true`). |
| `autogrow` | Boolean | `true` | no | Grows the plain `TextArea` with its content. `:chat` keeps this on unless you pass `false`. |
| `submit_on_enter` | Boolean | `false` | no | Submits the enclosing form on Enter in a plain `TextArea`. Shift+Enter still inserts a newline. |
| `variant` | Symbol | `:default` | no | `TextArea` look: `:default` is the form field. `:chat` uses Chat::Composer tokens (`--chat-composer-control-height`, `--chat-composer-radius`, `--chat-composer-control-padding-y`, `--chat-input-*`) for a compact autogrow field. On `[data-theme~="rounded"]` one line stays a pill. Taller text sets `data-flat-pack-chat-multiline` on the composer shell (or the field wrapper) so the shell and the field use `--radius-xl`, and the field's block padding becomes `1rem`. Other themes keep their composer radius. Invalid names raise `ArgumentError`. `:chat` cannot be paired with `chrome: :cell`. |
| `character_count` | Boolean | `false` | no | Enables live count text in `TextInput` and `TextArea` (plain and rich text modes). |
| `quick_copy` | Boolean | `false` | no | Enables one-click copy for `TextInput` and plain `TextArea` from both a field click and a trailing icon button. The control is `readonly`. Feedback is a toast, then the icon swaps to a check or an error icon. The check keeps the field’s icon colour. Not applied when `TextArea` uses `rich_text: true`. |
| `rich_text` | Boolean | `false` | no | Activates the TipTap rich text editor in place of the native `<textarea>`. |
| `rich_text_options` | Hash | `{}` | no | Fine-grained config for the rich text editor; see [Rich Text Options](#rich-text-options) below. |
| `min_characters` | Integer | `nil` | no | Low threshold warning for `TextInput` and `TextArea` count color. |
| `max_characters` | Integer | `nil` | no | High threshold and `current/max` format for `TextInput` and `TextArea` count. |
| `min` | Numeric or date-like | `nil` (`NumberInput`), `0` (`RangeInput`) | no | Minimum value/date/time (`NumberInput`, `DateInput`, `DateTimeInput`, `TimeInput`, `RangeInput`). |
| `max` | Numeric or date-like | `nil` (`NumberInput`), `100` (`RangeInput`) | no | Maximum value/date/time (`NumberInput`, `DateInput`, `DateTimeInput`, `TimeInput`, `RangeInput`). |
| `picker` | Symbol | `:native` | no | Date input picker mode (`DateInput`): `:native` or `:flatpack_date_picker`. |
| `start_name` | String | none | yes (`DateRangeInput`) | Hidden field name used to submit the selected range start date. |
| `end_name` | String | none | yes (`DateRangeInput`) | Hidden field name used to submit the selected range end date. |
| `start_value` | String, Date, Time, DateTime | `nil` | no (`DateRangeInput`) | Initial selected range start date. |
| `end_value` | String, Date, Time, DateTime | `nil` | no (`DateRangeInput`) | Initial selected range end date. |
| `presets` | Array of names or hashes, nil | default quick list | no (`DateRangeInput`) | Quick ranges in the picker. Omit to keep the default names. `:last_30_days` is a built-in name and is not in the default list. Custom hashes take `label:` plus `days:` or `start:` and `end:`. |
| `preset_name` | String, nil | `nil` | no | Optional hidden field name for the chosen preset key on `DateRangeInput` and on `DateInput` in `picker: :flatpack_date_picker`. Omit it and no extra field is rendered. `DateInput` with `picker: :native` ignores it. |
| `step` | Numeric | `1` | no | Step increment (`NumberInput`, `RangeInput`). |
| `accept` | String | `nil` | no | File MIME/extensions whitelist for `FileInput`. Dangerous executable extensions raise `ArgumentError`. |
| `multiple` | Boolean | `false` | no | Enables multiple file selection (`FileInput`) and multi-value selection (`Select`). |
| `max_size` | Integer | `nil` | no | Max file size in bytes for `FileInput` client-side checks. Must be positive when provided. |
| `max_files` | Integer | `nil` | no | `FileInput` cap. Extra files are ignored. The browser file list is not rewritten. See [File Input](file_input.md). |
| `preview` | Boolean | `true` | no | `FileInput` dropzone. `true` shows an image thumbnail in the file row. `false` keeps the file icon. The button variant never shows a list. Ignored when `show_file_list` is false. See [File Input](file_input.md). |
| `show_file_list` | Boolean | `true` | no | `FileInput` dropzone list. `false` omits the list and its thumbnails. The change event still fires. See [File Input](file_input.md). |
| `text` | String | `nil` | no | `FileInput` `variant: :button` label. Blank uses "Choose a file". Raises on `:dropzone`. |
| `checked` | Boolean | `false` | no | Initial checked state (`Checkbox`, `Switch`). |
| `options` | Array | none | yes (`RadioGroup`, `Select`) | Options list. Supports `String`, `[label, value]`, or `{ label:, value:, disabled: }`. RadioGroup hashes may also include `icon:` (kit icon name), `description:` (shown on `variant: :cards`), and `color:` (fill on `variant: :swatches`; defaults to `value` when that is a CSS colour). Select hashes may include `icon:` (Heroicon name). For nested Select multiselects, hashes may include `children:` and may use `id:` instead of `value:`. Child hashes may include `icon:` too. |
| `searchable` | Boolean | `false` | no | Uses custom searchable dropdown mode for `Select`. |
| `search_mode` | Symbol | `:local` | no | Search mode for `Select` and `Combobox`: `:local` (client filter) or `:remote` (AJAX endpoint). |
| `search_endpoint` | String | `nil` | no | Required when `search_mode: :remote`; URL used to fetch Select or Combobox options. |
| `search_param` | String | `"q"` | no | Query string parameter name used for remote Select requests. |
| `min_search_length` | Integer | `2` | no | Minimum query length before remote Select requests are triggered. |
| `size` | Symbol | `:md` | no | Single-line fields: `:sm`, `:md`, `:lg` on text, email, password, phone, search input, URL, number, date, time, date-time, select, icon picker, combobox, and date range. `:sm`, `:md`, and `:lg` use `px-[var(--control-padding-x-*)]`, `py-[var(--control-padding-y-*)]`, `fp-type-control`, and `fp-control-size-*`. `:sm` is `--space-3` / `--space-1` and `--text-xs`. `:md` is `--space-4` / `--space-2` and `--text-sm`. `:lg` is `--space-5` / `--space-3` and `--text-base`. A field at a size matches a Button at that size. Anything else raises `ArgumentError`. Labels, help text, and errors stay on their current type. Inset icons stay icon `:sm`, except `:lg`, which uses icon `:md`. The select menu search row uses the same padding and type. `TextArea` raises if you pass `size:` because its height comes from `rows`. Native date, time, and date-time pickers may not grow on iOS. In a hero row, put the label and caption outside the row so the button lines up with the control. Switch, Checkbox, and RadioGroup keep their own `:sm`, `:md`, `:lg` (Checkbox/Radio share `--checkbox-size`). RadioGroup `size:` still applies to the default radio dots. On `variant: :swatches` it maps to ColorSwatch circle sizes (`:sm` 2rem, `:md` 2.5rem, `:lg` 3rem). File, image, and range keep their own `size`. The standalone Search component keeps its own scale. |
| `variant` | Symbol | `:default` | no | RadioGroup layout: `:default` (vertical radio list), `:inline` (wrapping pills with optional icons), `:cards` (grid of cards with optional icon and description), `:swatches` (wrapping colour circles). Invalid names raise `ArgumentError`. `FileInput` uses `:dropzone` (default) or `:button`. |
| `align` | Symbol | `:center` | no | RadioGroup `variant: :cards` only. `:center` stacks the icon, title, and description in the middle. `:start` puts the icon on the left and left-aligns the title and description beside it, and drops the 7rem card min-height. Other variants ignore it. `:center` and `:start` are the only values. Anything else raises `ArgumentError`. |
| `columns` | Integer, nil | `nil` | no | RadioGroup `variant: :cards` only. `nil` keeps the auto-fit grid (minimum 14rem). An integer `1`–`4` is one column on mobile and that many columns from the `sm` breakpoint. A numeric string such as `"2"` is accepted. Other variants ignore it. Anything else raises `ArgumentError`. |
| `hide_label` | Boolean | `false` | no | RadioGroup. When `label` is set, `true` renders that legend with `sr-only` so the group stays named when a heading already shows the title. |
| `show_tooltip` | Boolean | `true` | no | RadioGroup `variant: :swatches` only. Wraps each circle in `FlatPack::Tooltip::Component` when the option `label` is present. Other variants ignore it. |
| `tooltip_placement` | Symbol | `:top` | no | RadioGroup `variant: :swatches` only. Tooltip placement: `:top`, `:right`, `:bottom`, `:left`. |

## Phone input

`FlatPack::PhoneInput::Component` renders a plain `type="tel"` field when `country_name:` is omitted. Pass `country_name:` to add an international country control. Existing calls stay the same.

| name | type | default | required | description |
| --- | --- | --- | --- | --- |
| `country_name` | String | `nil` | no | Hidden field name for the ISO code, such as `"user[phone_country]"`. Omit it and the component stays a plain telephone input. |
| `country_value` | String, Symbol | `nil` | no | ISO 3166-1 alpha-2 code. Case-insensitive. Stored and rendered in uppercase. An unknown code falls through to `default_country`. |
| `default_country` | String, Symbol | `nil` | no | ISO code used when `country_value` is blank. When both are blank, the trigger shows `+` and the hidden value is empty. |
| `preferred_countries` | Array | `nil` | no | ISO codes pinned to the top of the list, in the order given. Example: `%w[AU NZ US GB]`. |
| `countries` | Array | built-in list | no | Override the list. Each entry is a hash or object with `code`, `name`, and `dial` (digits, a leading `+` is stripped). |
| `country_error` | String | `nil` | no | Error for the country control. Shown with `error:` under the group. The control that has an error gets error styling and `aria-invalid="true"`. |

The group is one bordered control: a country trigger (`AU +61` and a chevron), a hairline divider, and the telephone input. `size:` uses the same `--control-padding-*`, `--control-font-size-*`, and `fp-control-size-*` tokens as a button. The menu is `20rem` wide, anchored to the left edge of the field, and caps to the viewport minus the overlay gutter on a narrow screen. It flips above the field near the bottom of the viewport. Codes and dial codes are text. There are no flag emojis.

The trigger's accessible name is `Country code: Australia +61`. The telephone input uses `inputmode="tel"` and `autocomplete="tel-national"`. `required:` applies to that input. `disabled: true` disables the trigger, the telephone input, and the hidden country field.

Search matches the English name, the ISO code (`AU` or `au`), or the dial code (`+61` or `61`). Arrow keys move the active row. Enter selects it. Escape closes the menu and returns focus to the trigger. Pasting or typing a number that starts with `+` or `00` selects the longest matching dial code and strips that prefix. A shared code such as `+1` keeps the current country when it uses that code, otherwise the first `preferred_countries` match, otherwise the first country in the list. A national number without `+` or `00` does not change the country.

The built-in list is ISO 3166-1 alpha-2 with English names and dial codes (`FlatPack::PhoneCountries`). No extra gem is required.

```erb
<%= render FlatPack::PhoneInput::Component.new(
  name: "user[phone]",
  label: "Mobile",
  country_name: "user[phone_country]",
  country_value: "AU",
  preferred_countries: %w[AU NZ US GB],
  placeholder: "412 345 678"
) %>
```

## Slots
Most inputs have no slots. `FileInput` has an `actions` slot for host controls beside the dropzone or the button. See [File Input](file_input.md).

## Variants
- Input classes by type: `TextInput`, `PasswordInput`, `EmailInput`, `PhoneInput`, `SearchInput`, `TextArea`, `UrlInput`, `NumberInput`, `DateInput`, `FileInput`
- TextArea looks: `:default` is the form field. `variant: :chat` is the Chat::Composer field (compact padding, composer radius, chat input colours, autogrow, `rows` 1). On the rounded theme a single line is a pill (`--radius-full`). Once the text is taller than one line, the field and the composer shell soften to `--radius-xl` and the field uses `1rem` of block padding, so the pill caps do not clip the first or last line. Deleting back to one line restores the pill. Other themes do not change.
- Choice inputs: `Checkbox`, `RadioGroup`, `Select`, `Switch`
- RadioGroup layouts: default vertical radios, `variant: :inline` pills, `variant: :cards` selectable cards, `variant: :swatches` colour circles. Visual variants hide the radio dot, keep a native radio for form submit and keyboard. Inline options reuse Button chrome: secondary tokens when unselected (`.fp-button`, `--button-border-radius`, Button padding). Selected keeps a `--color-primary` border and label, with a light fill of `color-mix(in oklab, var(--color-primary) 12%, var(--surface-background-color))`. Hover keeps that fill. It is not a solid primary button. Cards centre a plain icon above the title (no icon tile) and paint selected state with `--color-primary` plus `--surface-*`. `align: :start` on cards puts that icon on the left, with the title and description left-aligned beside it, and drops the 7rem min-height. `columns:` is `nil` (auto-fit, minimum 14rem) or `1`–`4` (one column on mobile, that many from `sm`). Swatches paint a filled circle with ColorSwatch ring tokens (`--color-swatch-*`), a selected offset ring, a check that flips ink on light vs dark fills, and an optional name tooltip. Help and error copy under visual variants uses `mt-4`; the default radio list keeps `mt-1` / `mt-2`. The group `label` is a `<legend>` inside an unstyled `<fieldset>` (`border-0 p-0 m-0 min-w-0`). Options sit in an inner div so the legend is not a grid or flex item. `hide_label: true` keeps the legend and marks it `sr-only`.
- Checkbox and RadioGroup checked paint follows `--color-primary` / `--color-primary-text` via Tailwind arbitrary values (`accent-[var(--color-primary)]`, `checked:bg-[var(--color-primary)]`, `checked:border-[var(--color-primary)]`, `checked:text-[var(--color-primary-text)]`). Rebuild host Tailwind after upgrading if you `@import` FlatPack CSS so those classes are generated.
- Checkbox and the default RadioGroup radio keep `appearance: auto`. Keyboard focus paints an outset ring (`focus-visible:ring-2 focus-visible:ring-ring`). A click does not. Checkbox and Switch put the label, `help_text`, and `error` in one column beside the control, so the copy lines up with the label. The checkbox box is centered on the first line of that label at `:sm`, `:md`, and `:lg`, including when the label wraps. Ids and `aria-describedby` stay the same. RadioGroup group help and error stay under the group.
- Select rendering modes: native select (`searchable: false`) and custom searchable select (`searchable: true`)
- The custom menu is a `popover="manual"` in the browser top layer. It is positioned on the trigger, the same width as the field, below it, and flips above when the viewport is short. Scroll and resize while it is open keep it with the field. An ancestor with `overflow: hidden`, such as an accordion, does not clip it.
- Select option `icon:` is a Heroicon name. The custom menu (including local search, remote search results, nested parent and child rows, and multiselect chips) draws it with `FlatPack::Shared::IconComponent` at size `:sm` (`w-4 h-4`). Option rows stay `text-sm`. The chevron is icon `:sm`, and icon `:md` when the field is `:lg`. The menu search row follows `size:`. The icon is decorative (`aria-hidden`). The text label stays. The closed control shows the icon for the selected value. Remote JSON that draws an icon includes `icon_svg`, the HTML from `FlatPack::Shared::IconComponent`. `icon` stays the name. A name alone does not become a glyph in the browser. A native `<select>` cannot draw icons; the value and label still submit. An unknown Heroicon name raises `ArgumentError` in development and test.
- Select selection modes: single-value (`multiple: false`) and multi-value (`multiple: true`)
- In searchable multiselect mode, selected options render as chips inside the trigger
- In searchable single select, the selected option uses `--surface-active-background-color` and `--surface-active-text-color`. Hover, multiselect, and indeterminate rows use `--surface-hover-background-color`.
- In searchable multiselect dropdown rows, selected state is indicated by checkbox state with that hover row (no primary selected row background)
- Nested multiselect option rows use square corners (`rounded-none`) to align child option grouping under parent rows
- Hierarchical nested multiselect via `FlatPack::Select::Component` with `multiple: true` and option `children:`, including parent/child synchronization, indeterminate parent states, initial selection hydration, and hidden input generation
- Legacy hierarchical nested multiselect via `flat-pack--nested-multiselect`; prefer Select for new usage
- Remote Select mode (`search_mode: :remote`) fetches options from `search_endpoint` with `search_param`
- Combobox `search_mode: :remote` uses that same request and `{ "items": [{ "label", "value" }] }` body. Combobox rows may also include `subtitle` and a flat `data` hash. `search_params:` is sent with every request. See [Combobox](combobox.md).
- `chrome: :cell` on those same controls removes the control border. The collection editor cell draws the line, the focus ring, and the error ring. Select menus and their search field keep their own border. A normal form omits `chrome` and stays bordered.
- `round: true` on a single-line field uses `--form-control-round-radius`. The default stays `--form-control-radius`. `TextArea` raises `ArgumentError` if you pass `round:`. A searchable select's closed trigger follows `round:`. The search field inside the menu stays on `--form-control-radius`.

## Example
```erb
<%= render FlatPack::TextInput::Component.new(
  name: "user[email]",
  label: "Email",
  placeholder: "you@example.com",
  help_text: "Use the address where you receive account updates.",
  required: true
) %>
```

A pill field sits next to a pill button. Omit `round:` and the field keeps the theme corner. Pass the same `size:` on the field and the button. On a hero row, leave the label off the field and put it above the row.

```erb
<%= render FlatPack::EmailInput::Component.new(
  name: "signup[email]",
  label: "Email",
  placeholder: "you@example.com",
  round: true
) %>
<%= render FlatPack::Button::Component.new(text: "Subscribe", type: "submit", style: :primary, round: true) %>
```

A large email field beside a large button. The label is outside the row.

```erb
<p>Email</p>
<%= render FlatPack::EmailInput::Component.new(
  name: "signup[email]",
  placeholder: "you@example.com",
  size: :lg,
  round: true
) %>
<%= render FlatPack::Button::Component.new(text: "Join", type: "submit", style: :primary, size: :lg, round: true) %>
```

```erb
<%= render FlatPack::TextInput::Component.new(
  name: "post[headline]",
  label: "Headline",
  placeholder: "Write a short headline...",
  character_count: true,
  min_characters: 20,
  max_characters: 60
) %>
```

```erb
<%= render FlatPack::TextInput::Component.new(
  name: "api[key]",
  label: "API Key",
  value: @api_key,
  quick_copy: true
) %>
```

Additional focused examples:

```erb
<%= render FlatPack::TextArea::Component.new(
  name: "post[body]",
  label: "Body",
  rows: 4,
  character_count: true,
  min_characters: 20,
  max_characters: 280
) %>
```

```erb
<%= render FlatPack::TextArea::Component.new(
  name: "chat[message]",
  placeholder: "Write a message...",
  variant: :chat,
  submit_on_enter: true
) %>
```

```erb
<%= render FlatPack::TextArea::Component.new(
  name: "release[notes]",
  label: "Release Notes",
  value: "Fixed onboarding bug\nAdded quick copy to text area",
  rows: 3,
  quick_copy: true
) %>
```

```erb
<%= render FlatPack::Select::Component.new(
  name: "user[country]",
  label: "Country",
  options: [["United States", "US"], ["Canada", "CA"]],
  help_text: "Choose the country used for billing and tax rules.",
  searchable: true,
  placeholder: "Search..."
) %>
```

```erb
<%= render FlatPack::Select::Component.new(
  name: "task[priority]",
  label: "Priority",
  value: "high",
  searchable: true,
  options: [
    { label: "Low", value: "low", icon: "arrow-down" },
    { label: "Medium", value: "medium", icon: "minus" },
    { label: "High", value: "high", icon: "arrow-up" }
  ]
) %>
```

```erb
<%= render FlatPack::Select::Component.new(
  name: "user[frameworks]",
  label: "Frameworks",
  options: [["Ruby on Rails", "rails"], ["Hotwire", "hotwire"], ["React", "react"]],
  searchable: true,
  multiple: true,
  value: ["rails", "hotwire"],
  placeholder: "Search frameworks..."
) %>
```

```erb
<%= render FlatPack::Select::Component.new(
  name: "locations",
  label: "Service Locations",
  placeholder: "Select locations...",
  searchable: true,
  multiple: true,
  options: [
    {
      label: "Australia",
      value: "australia",
      children: [
        { label: "VIC", value: "vic" },
        { label: "NSW", value: "nsw" },
        { label: "QLD", value: "qld" }
      ]
    },
    {
      label: "Malaysia",
      value: "malaysia",
      children: [
        { label: "Penang", value: "penang" },
        { label: "Kuala Lumpur", value: "kuala-lumpur" },
        { label: "Selangor", value: "selangor" }
      ]
    }
  ],
  value: ["australia"]
) %>
```

Nested Select options require `multiple: true`. Selecting a parent selects the parent and all child values; deselecting a parent clears its children. Selecting all children automatically selects the parent, partial child selection renders the parent indeterminate, and submitted hidden inputs are ordered parent first followed by selected children. Nested Select is intended to replace `flat-pack--nested-multiselect` for new usage.

```erb
<% location_options = [
  {
    id: "australia",
    label: "Australia",
    children: [
      { id: "victoria", label: "Victoria" },
      { id: "new-south-wales", label: "New South Wales" }
    ]
  },
  {
    id: "malaysia",
    label: "Malaysia",
    children: [
      { id: "penang", label: "Penang" },
      { id: "selangor", label: "Selangor" }
    ]
  }
] %>

<div
  data-controller="flat-pack--nested-multiselect"
  data-flat-pack--nested-multiselect-options-value="<%= location_options.to_json %>"
  data-flat-pack--nested-multiselect-selected-value="<%= ["australia", "victoria", "penang"].to_json %>"
  data-flat-pack--nested-multiselect-input-name-value="locations[]"></div>
```

`flat-pack--nested-multiselect` is retained for backward compatibility but is deprecated for new examples. It expects each option group to provide `id`, `label`, and optional `children` entries. When a parent is preselected, the controller automatically selects all of its children; when only some children are selected, the parent checkbox is rendered in the native indeterminate state.

```erb
<%= render FlatPack::Select::Component.new(
  name: "user[assignee]",
  label: "Assignee",
  options: [],
  searchable: true,
  search_mode: :remote,
  search_endpoint: demo_forms_select_options_path,
  search_param: "q",
  min_search_length: 2,
  placeholder: "Type to search people..."
) %>
```

Remote endpoint response format for `Select` supports either:

```json
[{ "label": "Alice Johnson", "value": "alice-johnson", "icon": "user", "icon_svg": "<svg>...</svg>" }]
```

or:

```json
{ "items": [{ "label": "Alice Johnson", "value": "alice-johnson", "icon": "user", "icon_svg": "<svg>...</svg>" }] }
```

`icon` is the Heroicon name. `icon_svg` is the HTML from `FlatPack::Shared::IconComponent`. The menu and the closed control draw `icon_svg`. A name alone does not become a glyph. A native select ignores both. Combobox remote search accepts the same `items` array (or a top-level array) and may include `subtitle` on each row. It does not read `icon`.

```erb
<%= render FlatPack::FileInput::Component.new(
  name: "profile[avatar]",
  label: "Profile image",
  accept: "image/png,image/jpeg",
  max_size: 2_097_152,
  preview: true
) %>
```

The button variant, `show_file_list`, `max_files`, `flat-pack:file-input:change`, and the `actions` slot are in [File Input](file_input.md).

```erb
<%= render FlatPack::RadioGroup::Component.new(
  name: "size",
  options: ["Small", "Medium", "Large"],
  label: "Choose a size",
  value: "Medium"
) %>
```

```erb
<%= render FlatPack::RadioGroup::Component.new(
  name: "check_in",
  variant: :inline,
  label: "How often should we check in?",
  value: "weekly",
  options: [
    {label: "Daily", value: "daily", icon: "sun"},
    {label: "Weekly", value: "weekly", icon: "calendar-days"},
    {label: "Monthly", value: "monthly", icon: "moon"}
  ]
) %>
```

```erb
<%= render FlatPack::RadioGroup::Component.new(
  name: "send_how",
  variant: :cards,
  label: "How should we send this?",
  value: "email",
  options: [
    {label: "Email", value: "email", icon: "envelope", description: "A note in the inbox."},
    {label: "Text", value: "sms", icon: "chat-bubble-left", description: "A short message to the phone."},
    {label: "In the app", value: "app", icon: "bell", description: "A bell on the home screen."}
  ]
) %>
```

```erb
<%= render FlatPack::RadioGroup::Component.new(
  name: "send_how_row",
  variant: :cards,
  align: :start,
  columns: 2,
  hide_label: true,
  label: "How should we send this?",
  value: "email",
  options: [
    {label: "Email", value: "email", icon: "envelope", description: "A note in the inbox."},
    {label: "Text", value: "sms", icon: "chat-bubble-left", description: "A short message to the phone."}
  ]
) %>
```

```erb
<%= render FlatPack::RadioGroup::Component.new(
  name: "cover_color",
  variant: :swatches,
  label: "Cover colour",
  value: "#1d4ed8",
  options: [
    {label: "Ocean", value: "#1d4ed8"},
    {label: "Snow", value: "#ffffff"},
    {label: "Ink", value: "#0a0a0a"}
  ]
) %>
```

```erb
<%= render FlatPack::DateInput::Component.new(
  name: "billing_anchor_date",
  label: "Billing Anchor Date",
  picker: :flatpack_date_picker,
  min: (Date.today - 30).to_s,
  max: (Date.today + 30).to_s,
  value: Date.today.to_s
) %>
```

```erb
<%= render FlatPack::DateRangeInput::Component.new(
  start_name: "reporting_period_start",
  end_name: "reporting_period_end",
  label: "Reporting Period",
  start_value: (Date.today - 30).to_s,
  end_value: Date.today.to_s,
  min: (Date.today - 365).to_s,
  max: Date.today.to_s
) %>
```

In custom picker mode, both `DateInput` (`picker: :flatpack_date_picker`) and `DateRangeInput` provide quick presets: `Today`, `Yesterday`, `Last 3 days`, `This week`, `Last week`, `Last 4 weeks`, `This month`, `Last month`, `This year`, `Last year`.
`DateRangeInput` also accepts `presets:`. Omit it and that default list stays. Pass names to choose the list, including `:last_30_days` (not in the default list). Custom hashes take `label:` plus `days:` or `start:` and `end:`.
The popup renders as side-by-side quick ranges + calendar on larger screens and stacks vertically on smaller screens. Open and close use the same overlay helper as Popover.
On Apply, each hidden field the picker writes gets a bubbling `change` event. The picker root then dispatches `flat-pack--flatpack-date-picker:apply` with `{start, end, preset}`. The picker does not render a Clear button. A host can add an element with `data-flat-pack-date-picker-command="clear"` to empty the fields and fire the same bubbling events as Apply. Pass `preset_name:` when the form should post the preset key. `DateInput` with `picker: :native` ignores `preset_name:`.

Both popups are `FlatPack::DatePicker::Panel`, built from `FlatPack::Button::Component` and the same surface tokens. `FlatPack::DatePicker::Field` holds the shared trigger, ids, preset list, and date formatting. Hosts still render `DateInput` and `DateRangeInput`. Prefer `DateRangeInput` `presets:` over a prepend. `DateRangeInput#quick_range_presets` and `#preset_range_for` stay instance methods, so a prepend can still add a preset and `super` still reaches the built-in list.

## Rich Text Mode

When `rich_text: true` is set on `FlatPack::TextArea::Component`, the native `<textarea>` is replaced with a fully featured [TipTap](https://tiptap.dev) editor. The editor is rendered server-side as empty containers and bootstrapped by the `flat-pack--tiptap` Stimulus controller at runtime. The editor surface uses the same `FormField::ControlStyles#form_control_border_classes` and `#form_control_padding_classes` as a plain textarea (`border` plus `--surface-border-color`, or `--color-error` when invalid, and `--form-control-padding-x` / `--form-control-padding-y`) so host Tailwind preflight cannot wipe the field chrome. Toolbar, bubble, and editor chrome use kit `--radius-md` / `--radius-sm` (with `0.5rem` / `0.25rem` fallbacks). Field corners use `--form-control-radius`. On `[data-theme~="rounded"]` that token is `1rem` (16px). Other themes keep `--radius-md`. If host Tailwind loads last, re-set those radii on unlayered `:root` so Tailwind’s `0.375rem` default does not show up as tight editor corners. See [Theming](../theming.md).

`FlatPack::Comments::Composer::Component` and `FlatPack::Comments::InlineInput::Component` both forward `rich_text` and `rich_text_options` directly to this same `TextArea` API, so the toolbar, bubble menu, and preset behavior documented below also apply to those comments components.

### How it works

- The editor output (HTML by default, or JSON) is written to a hidden `<input type="hidden">` that carries the field `name`, so the form submits as normal.
- Toolbar, bubble menu, and floating menu regions are pre-rendered in HTML and populated by JS after `Editor` is initialised.
- TipTap UI components (BubbleMenu, FloatingMenu) are used — not custom headless implementations.
- React and Vue framework wrappers are intentionally excluded; only the core vanilla-JS TipTap API is used.

### Rich Text Options

Pass any of these keys inside `rich_text_options: { ... }`. All keys accept symbols or strings.

| key | type | default | description |
| --- | --- | --- | --- |
| `preset` | Symbol | `:minimal` | Extension set: `:minimal`, `:content`, or `:full`. |
| `format` | Symbol | `:html` | Output format synced to the hidden field: `:html` or `:json`. |
| `toolbar` | Symbol \| Array | `:standard` | Toolbar preset (`:minimal`, `:standard`, `:full`, `:none`) or an Array of tool names, including host-registered addon tool names. |
| `bubble_menu` | Boolean | `true` | Show TipTap BubbleMenu on text selection. |
| `floating_menu` | Boolean | `false` | Show TipTap FloatingMenu at the start of an empty line. |
| `character_count` | Boolean | `false` | Display live character count below the editor. |
| `readonly` | Boolean | `false` | Put the editor in read-only mode. |
| `mentions` | Boolean \| Hash | `false` | Enable `@mention` support. Pass a Hash to supply `suggestion:` config. |
| `uploads` | Boolean \| Hash | `false` | Enable file-upload support in the image toolbar button. Pass `{ url: "/path/to/upload" }` to supply the upload endpoint. See [Image Upload](#image-upload) below. |
| `tables` | Boolean \| Hash | `false` | Enable Table toolbar button and table-keyboard shortcuts. |
| `collaboration` | Boolean \| Hash | `false` | Enable Collaboration extension (requires `:full` preset). Pass Hash for provider config. |
| `drag_handle` | Boolean | `false` | Enable drag-handle for block reordering (`:full` preset). |
| `addons` | Array | `[]` | Opt into host-registered TipTap addons. Entries may be addon names or `{ name:, import:, options: }` hashes. |
| `extensions` | Hash | `{}` | Reserved for FlatPack-managed extension overrides. It does not load arbitrary host addons. |
| `ui` | Hash | `{}` | Reserved for future UI customisation options. |
| `placeholder` | String | `nil` | Placeholder text shown when the editor is empty (overrides the top-level `placeholder:` prop). |

### Presets

| Preset | Included extensions |
| --- | --- |
| `:minimal` | StarterKit, Placeholder, CharacterCount, Link, Underline, TextAlign, BubbleMenu/FloatingMenu (optional) |
| `:content` | All of `:minimal` + Highlight, TextStyle, Color, Typography, Image, CodeBlockLowlight, TaskList, TaskItem, Table (+Row/Cell/Header) |
| `:full` | All of `:content` + Subscript, Superscript, FontFamily, Mention, YouTube, Audio, Details, TrailingNode, UniqueID, Focus, ListKeymap, Collaboration+Cursor, DragHandle, Mathematics, Emoji, InvisibleCharacters, TableOfContents |

### Custom addons

FlatPack now supports host-registered TipTap addons without forking the gem. The integration is split in two parts:

- Ruby opts into addons by name via `rich_text_options[:addons]`.
- JavaScript registers how those addons load extensions and optional toolbar or bubble-menu tools.

When an addon is requested but not registered, FlatPack logs a warning and still boots the editor with the selected built-in preset.

Use this flow when you want to bring in a compatible TipTap extension from the official extensions overview:

- Pick a TipTap extension from <https://tiptap.dev/docs/editor/extensions/overview>.
- Install or pin the package in your host app.
- Register the extension with `registerTiptapAddon(...)` in host-app JavaScript.
- Opt into it from `rich_text_options[:addons]`.
- If the addon needs UI, either reuse an existing FlatPack toolbar tool or register addon-specific tools.

#### 1. Register the addon in app JavaScript

```js
import { registerTiptapAddon } from "flat_pack/tiptap/addon_registry"
import { Image } from "@tiptap/extension-image"

registerTiptapAddon("tiptap-image", {
  extensions: ({ addonOptions }) => [
    Image.configure({
      inline: false,
      allowBase64: false,
      ...addonOptions,
    })
  ]
})
```

If you use Importmap, pin any third-party TipTap package in your app's `config/importmap.rb` with `preload: false`. importmap-rails modulepreloads a pin that omits the option. If you use npm, install the package into your app bundle as usual.

#### 2. Opt into the addon from Ruby

```erb
<%= render FlatPack::TextArea::Component.new(
  name: "article[body]",
  rich_text: true,
  rich_text_options: {
    preset: :minimal,
    addons: [
      { name: "tiptap-image", options: { inline: false } }
    ],
    toolbar: ["bold", "italic", "image", "undo", "redo"]
  }
) %>
```

Custom toolbar arrays may include registered addon tool names. They may also reuse existing FlatPack tools that depend on an addon-provided extension, like the built-in `image` toolbar button shown above. Addon bubble-menu tools are appended automatically when the addon is active and `bubble_menu: true`.

The `name` string has to match `registerTiptapAddon`. A Ruby symbol such as `:tiptap_image` is serialized as `tiptap_image`, which does not match `tiptap-image`.

To load the registration module only when an editor asks for it, add `import:` with a bare importmap specifier and leave that file out of the app entrypoint. Pin the file with `preload: false`.

```erb
<%= render FlatPack::TextArea::Component.new(
  name: "article[notes]",
  rich_text: true,
  rich_text_options: {
    preset: :minimal,
    addons: [
      { name: "lazy-highlight", import: "host_app/tiptap/highlight_addon" }
    ]
  }
) %>
```

`resolveTiptapAddons` imports that specifier before it looks the addon up. `http:`, `https:`, `//`, `./`, and `../` are ignored. A failed import is ignored. The editor still boots with the built-in preset. An addon hash without `import:` still uses a module the entrypoint already imported.

#### Where this code lives

FlatPack owns the extension mechanism:

- See `app/javascript/flat_pack/tiptap/addon_registry.js`

The host app owns the actual addon registration:

- In this repo, the host app is the dummy app, so the example lives in `test/dummy/app/javascript/tiptap_demo_addons.js`

The host app also has to import that registration file:

- See `test/dummy/app/javascript/application.js`

And if the host app uses Importmap, it has to pin anything it imports:

- See `test/dummy/config/importmap.rb`

So in a real consumer Rails app, the equivalent would be:

1. Add a JS file in the app, such as `app/javascript/tiptap_addons.js`.
2. Import `Image` from `@tiptap/extension-image` there.
3. Import `registerTiptapAddon` from FlatPack there.
4. Register the addon there.
5. Pin the file and the TipTap package in the app's importmap with `preload: false`.
6. Import that file from the app's JS entrypoint, or pass `import:` on the addon descriptor.

#### Upgrading from older FlatPack versions

If your app already uses FlatPack and you are upgrading to pick up the newer TipTap addon support, rerun the install generator and verifier in the host app:

```bash
bin/rails generate flat_pack:install
bin/rake flat_pack:contract
bin/rake flat_pack:verify_install
```

That makes sure your app has the latest FlatPack importmap and rich-text wiring before you start adding app-owned TipTap addons.

#### Example: adding TipTap Image to the minimal preset

FlatPack already includes the Image extension in the `:content` preset, so you do not need an addon if `preset: :content` already fits your use case. The addon route is useful when you want to bring `Image` into a smaller preset such as `:minimal`, or when you want host-app ownership of the exact extension config.

### Example — Minimal editor

```erb
<%= render FlatPack::TextArea::Component.new(
  name: "comment[body]",
  label: "Comment",
  placeholder: "Write your comment…",
  rich_text: true,
  rich_text_options: {
    preset: :minimal,
    toolbar: :minimal
  }
) %>
```

### Example — Content editor with character count

```erb
<%= render FlatPack::TextArea::Component.new(
  name: "post[body]",
  label: "Post Body",
  required: true,
  rich_text: true,
  rich_text_options: {
    preset: :content,
    toolbar: :standard,
    character_count: true
  }
) %>
```

### Example — HTML output mode

```erb
<%= render FlatPack::TextArea::Component.new(
  name: "page[content]",
  label: "Page Content",
  rich_text: true,
  rich_text_options: {
    format: :html,
    preset: :content
  }
) %>
```

### Example — Bubble menu only (no toolbar)

```erb
<%= render FlatPack::TextArea::Component.new(
  name: "note[body]",
  label: "Note",
  rich_text: true,
  rich_text_options: {
    toolbar: :none,
    bubble_menu: true
  }
) %>
```

### Example — Comments composer with standard toolbar

```erb
<%= render FlatPack::Comments::Composer::Component.new(
  name: "comment[body]",
  placeholder: "Write a formatted comment...",
  submit_label: "Post",
  avatar: { name: "You" },
  rich_text: true,
  rich_text_options: {
    preset: :content,
    toolbar: :standard
  }
) %>
```

## Image Upload

The `image` toolbar button normally shows a URL-input popover. When you supply `uploads: { url: "..." }`, the popover gains a second section with a `<input type="file">` that uploads directly to your endpoint and inserts the returned URL into the editor.

### Rails / ActiveStorage setup

**1. Install ActiveStorage** (skip if already installed):

```bash
bin/rails active_storage:install
bin/rails db:migrate
```

**2. Configure a storage service** in `config/environments/development.rb`:

```ruby
config.active_storage.service = :local
```

And in `config/storage.yml` (generated by Rails, verify it exists):

```yaml
local:
  service: Disk
  root: <%= Rails.root.join("storage") %>
```

**3. Create an upload controller**:

```ruby
# app/controllers/rich_text_images_controller.rb
class RichTextImagesController < ApplicationController
  ALLOWED_TYPES = %w[image/jpeg image/png image/gif image/webp image/svg+xml].freeze
  MAX_SIZE      = 10.megabytes

  def create
    file = params[:file]

    return render json: { error: "No file" }, status: :bad_request unless
      file.is_a?(ActionDispatch::Http::UploadedFile)
    return render json: { error: "Type not allowed" }, status: :unprocessable_entity unless
      ALLOWED_TYPES.include?(file.content_type)
    return render json: { error: "Too large (max 10 MB)" }, status: :unprocessable_entity if
      file.size > MAX_SIZE

    service_name = Rails.application.config.active_storage.service || :local
    blob = ActiveStorage::Blob.create_and_upload!(
      io:           file,
      filename:     file.original_filename,
      content_type: file.content_type,
      service_name: service_name
    )

    render json: { url: url_for(blob) }, status: :created
  end
end
```

> **Important:** `url_for(blob)` produces a signed URL that works with the default Disk service. In production, swap the service for S3/GCS/Azure in `storage.yml` and set `config.active_storage.service = :amazon` (etc.) — no controller changes needed.

**4. Add the route**:

```ruby
# config/routes.rb
post "rich_text/upload_image", to: "rich_text_images#create", as: :rich_text_upload_image
```

**5. Mount ActiveStorage routes** (Rails includes this automatically when you use `active_storage:install`, but confirm `config/routes.rb` is not excluding it):

```ruby
# This is added automatically by Rails — no manual step needed unless you use `draw :routes`
# direct :rails_blob_representation do ...
```

**6. Pass the URL to the component**:

```erb
<%= render FlatPack::TextArea::Component.new(
  name: "article[body]",
  label: "Body",
  rich_text: true,
  rich_text_options: {
    preset: :content,
    toolbar: %w[
      bold italic underline sep1
      h1 h2 h3 sep2
      bulletList orderedList sep3
      blockquote link image sep4
      undo redo
    ],
    bubble_menu: true,
    format: :html,
    uploads: { url: rich_text_upload_image_url }
  }
) %>
```

The `image` tool must be present in the custom toolbar array (or use `toolbar: :full`). The `:content` preset already loads the TipTap `Image` extension; no extra preset change is needed.

### How the popover works

When `uploads.url` is set the image popover renders two sections:

```
┌─────────────────────────────────┐
│ [ Image URL input ] [ Insert ]  │  ← paste any URL
│ ─── or upload a file ───        │
│ [ Choose file … ]               │  ← triggers upload, inserts on success
└─────────────────────────────────┘
```

- Selecting a file triggers an immediate `POST` with `Content-Type: multipart/form-data` and the `X-CSRF-Token` header.
- On a `201` response the editor receives `{ url }` and calls `editor.setImage({ src: url })`.
- On error, a message is shown inline in the popover without disrupting the editor.

### Sanitizing stored HTML

Always sanitize HTML output before rendering it back to users:

```erb
<%# In your show view: %>
<div class="prose">
  <%= FlatPack::RichTextSanitizer.sanitize(@article.body).html_safe %>
</div>
```

`FlatPack::RichTextSanitizer` strips all tags and attributes not on its allowlist. `<img src="...">` tags rendered by TipTap are preserved.

## Grouping fields
Use [Fieldset](fieldset.md) when several controls share one name, such as an address or a set of preferences. The title is a `<legend>` inside a `<fieldset>`. Each control keeps its own `label`. `SectionTitle` stays a document heading.

## Accessibility
- Label-to-control association is provided when `label` is passed (`for`/`id` linkage).
- Error state adds `aria-invalid` and `aria-describedby` for controls that receive `error`. Invalid borders and helper text use `--color-error` (danger red), not `--color-warning`. Character-count thresholds still use `--color-warning-border`.
- Native controls are used for checkbox/radio/select/input/textarea semantics.
- RadioGroup names the group with a `<legend>` inside the `<fieldset>` for every variant. `hide_label: true` keeps that legend and marks it `sr-only`. Help text and the error stay outside the fieldset. The fieldset `aria-describedby` points at them when they are present. Each radio keeps the same `aria-describedby` and `aria-invalid`.
- RadioGroup `variant: :swatches` keeps a native radio per colour. The option `label` is the accessible name (visually hidden) and the default tooltip copy.
- `SearchInput` keeps a single clear control by using the component clear button and suppressing browser-native search clear icons.
- Password show/hide is `aria-pressed` with “Show password” / “Hide password”. The two icons crossfade on `--duration-fast` in a fixed box; they do not snap `hidden`.
- Searchable select trigger exposes `aria-haspopup` and toggles `aria-expanded`.
- Searchable Select, Combobox, and the FlatPack date picker open and close like Popover: opacity plus a few pixels of offset on `--duration-base`. Stimulus uses `playOverlayEnter` / `playOverlayExit`, so `hidden` is applied after the exit duration.
- `flat-pack--nested-multiselect` uses native checkbox semantics and applies the browser indeterminate state to partially selected parents.
- `Switch` puts `role="switch"` on the checkbox. The browser exposes checked from that input, so the state stays current after a click. The track and thumb are `aria-hidden`. The track background is `--switch-track-background-color`, and `peer-checked` paints `--switch-track-checked-background-color`.

## Dependencies
- Core install: `rails generate flat_pack:install`
- Stimulus controllers used by input components:
  - `flat-pack--tooltip` (`RadioGroup` when `variant: :swatches` and tooltips are on)
  - `flat-pack--password-input` (`PasswordInput`)
  - `flat-pack--search-input` (`SearchInput`)
  - `flat-pack--text-area` (`TextArea` plain mode)
  - `flat-pack--tiptap` (`TextArea` when `rich_text: true`)
  - `flat-pack--select` (`Select` when `searchable: true`)
  - `flat-pack--nested-multiselect` (hierarchical checkbox groups)
  - `flat-pack--date-input` (`DateInput`)
  - `flat-pack--file-input` (`FileInput`)
- Related component dependency:
  - `flat-pack--range-input` (`RangeInput`; documented in `docs/components/range-input.md`)

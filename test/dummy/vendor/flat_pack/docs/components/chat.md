# Chat Components

## Purpose
Provide composable chat group UI building blocks for panels, message rendering, composer controls, and inbox rows.

## When to use
Use Chat components when building chat group interfaces with message history, typing states, attachments, and send flows.
When `MessageRecord` rows are rendered inside `MessageList`, consecutive rows from the same sender are grouped automatically on the client so callers do not need to pre-wrap adjacent records in `MessageGroup`.

## Class
- Primary: `FlatPack::Chat::Panel::Component`
- Related classes: `FlatPack::Chat::Layout::Component`, `FlatPack::Chat::Header::Component`, `FlatPack::Chat::MessageList::Component`, `FlatPack::Chat::MessageRecord::Component`, `FlatPack::Chat::Composer::Component`, `FlatPack::Chat::Textarea::Component`, `FlatPack::Chat::SendButton::Component`, `FlatPack::Chat::Attachment::Component`, `FlatPack::Chat::LinkCard::Component`, `FlatPack::Chat::Images::Component`, `FlatPack::Chat::ImageDeck::Component`, `FlatPack::Chat::InboxRow::Component`, `FlatPack::Chat::TypingIndicator::Component`

## Props
Core container props:

| name | type | default | required | description |
|---|---|---|---|---|
| `FlatPack::Chat::Layout::Component#variant` | Symbol | `:single` | no | Layout mode: `:single`, `:split`; invalid values raise `ArgumentError`. |
| `FlatPack::Chat::Layout::Component#split_breakpoint` | Symbol | `:sm` | no | Width at which `:split` stops stacking and becomes two columns: `:sm` (640px), `:md` (768px), `:lg` (1024px); invalid values raise `ArgumentError`. |
| `FlatPack::Chat::Layout::Component#sidebar_width` | String | `"clamp(12rem, 30%, 16rem)"` | no | CSS grid track for the sidebar column. Accepts a length, `auto`, `min-content`, `max-content`, a CSS variable, or `minmax()` / `clamp()` / `fit-content()`; anything else raises `ArgumentError`. |
| `FlatPack::Chat::Layout::Component#height` | Symbol | `:full` | no | Frame height token: `:full` (`h-full`, today's look), `:sm` (`20rem`), `:md` (`32rem`), `:lg` (`min(40rem, calc(100dvh - 16rem))`), `:viewport` (`h-dvh`). Unknown names raise `ArgumentError`. This is a token kwarg, not a raw HTML `height` attribute; use `style:` or a CSS class for a custom length. |
| `FlatPack::Chat::Layout::Component#min_height` | Symbol | `nil` | no | Optional floor using the same tokens as `height:`. Omit it and the root keeps `min-h-0`. |
| `FlatPack::Chat::Panel::Component` | n/a | n/a | n/a | Slot-only container (no custom props). |

High-use interaction props:

| name | type | default | required | description |
|---|---|---|---|---|
| `FlatPack::Chat::Header::Component#title` | String | `nil` | yes | Header title text. The title column is `min-w-0 flex-1`, so it fills the space between the back control and the right actions. The text is `truncate`: one line, then an ellipsis. The right slot is `shrink-0` and stays at the end. |
| `FlatPack::Chat::Header::Component#avatar_mode` | Symbol | `:auto` | no | Avatar mode: `:auto`, `:person`, `:group`. |
| `FlatPack::Chat::MessageList::Component#stick_to_bottom` | Boolean | `true` | no | Auto-stick to latest message behavior. |
| `FlatPack::Chat::MessageList::Component#history_url` | String | `nil` | no | Endpoint for older-message loading. |
| `FlatPack::Chat::MessageList::Component#history_has_more` | Boolean | `false` | no | Enables history loader when true. |
| `FlatPack::Chat::MessageRecord::Component#record` | Object | `nil` | no | Message-like record source for body/sender/state/timestamp/attachments. |
| `FlatPack::Chat::MessageRecord::Component#state` | Symbol | inferred / `:sent` | no | Message state: `:sent`, `:sending`, `:failed`, `:read`. |
| `FlatPack::Chat::MessageRecord::Component#direction` | Symbol | inferred | no | `:incoming` or `:outgoing`. |
| `FlatPack::Chat::Images::Component#carousel` | Hash | n/a | yes | Carousel-compatible hash; passed through to `FlatPack::Carousel::Component` after slide normalization. |
| `FlatPack::Chat::Composer::Component` | n/a | n/a | n/a | Slot-driven; defaults to chat textarea + send button when slots are omitted. |
| `FlatPack::Chat::Textarea::Component#name` | String | `"message[body]"` | no | Textarea field name. |
| `FlatPack::Chat::Textarea::Component#autogrow` | Boolean | `true` | no | Auto-resize behavior. |
| `FlatPack::Chat::Textarea::Component#submit_on_enter` | Boolean | `true` | no | Enter-to-submit behavior. |
| `FlatPack::Chat::SendButton::Component#loading` | Boolean | `false` | no | Shows sending/loading state. |
| `FlatPack::Chat::Attachment::Component#name` | String | `nil` | yes | Attachment label; blank raises `ArgumentError`. |
| `FlatPack::Chat::Attachment::Component#type` | Symbol | `:file` | no | Attachment type: `:file`, `:image`; invalid values raise `ArgumentError`. |
| `FlatPack::Chat::LinkCard::Component#title` | String | n/a | yes | One-line title. Blank raises `ArgumentError`. |
| `FlatPack::Chat::LinkCard::Component#href` | String | `nil` | no | Page URL. Omit or blank for the unavailable state. |
| `FlatPack::Chat::LinkCard::Component#description` | String | `nil` | no | Optional summary. Clamped to two lines. |
| `FlatPack::Chat::LinkCard::Component#meta` | String | `nil` | no | Small type label from the host (`Support`, `Press`). When `href:` is missing and `meta:` is omitted, the label is `flatpack.chat.link_card.unavailable`. |
| `FlatPack::Chat::LinkCard::Component#icon` | String or Symbol | `nil` | no | Optional Heroicon name. |
| `FlatPack::Chat::LinkCard::Component#direction` | Symbol | `:incoming` | no | `:incoming` or `:outgoing`. Sets self-alignment and max width the same way as sent and received bubbles. Invalid names raise `ArgumentError`. |
| `FlatPack::Chat::InboxRow::Component#chat_group_name` | String | none | yes | Conversation name. |
| `FlatPack::Chat::InboxRow::Component#unread_count` | Integer | `0` | no | Unread count. Positive values render a primary badge with tabular nums. Rows do not clip trailing chrome (`overflow-hidden` is not set). |
| `FlatPack::Chat::SentMessage::Component#reveal_timestamp` | Boolean | `false` | no | When true, keeps `timestamp:` in the DOM and shows it on hover, tap, or focus. At rest the time takes no layout. Adds `tabindex="0"` and `flat-pack--chat-timestamp-reveal` unless `reveal_actions:` is also on. |
| `FlatPack::Chat::ReceivedMessage::Component#reveal_timestamp` | Boolean | `false` | no | Same as sent. Incoming alignment. |
| `FlatPack::Chat::MessageMeta::Component#reveal_timestamp` | Boolean | `false` | no | Adds `fp-chat-timestamp` to the time span so a parent `.fp-chat-timestamp-reveal` can clip it. Pass `reveal_timestamp: true` on the message as well so hover and focus target the bubble. |
| `FlatPack::Chat::SentAt::Component#timestamp` | Time, DateTime, or String | n/a | yes | Default last-message status copy. Renders `flatpack.chat.sent_at` with `flatpack.chat.timestamp_format`. |

## Slots
- `Layout`: `sidebar`, `panel`.
- `Panel`: `header`, `right_header`, `right_header_mobile`, `messages`, `composer`. `right_header` and `right_header_mobile` are optional. When either is present the header bar is a row: `flex items-center`. `header` is `fp-chat-panel-header min-w-0 flex-1` and stays a block, so caller content still fills that part and truncates. Each right part is `shrink-0 w-min items-center justify-end`. The row's `items-center` lines the title block up with the actions. Omit both right slots and the header markup stays a single wrapper with `fp-chat-panel-header` and `min-w-0`. An inline edit in either header stays on one line and ends in an ellipsis. The header and the inline edit can shrink (`min-width: 0`). While you edit, that line scrolls sideways. Inline edits in the messages, the composer, and the right-hand parts still wrap. This does not depend on `data-flat-pack-chat-panel-part`. The plain header does not set that attribute. The bar does not add padding. A parent can restyle the parts with `data-flat-pack-chat-panel-part="header"`, `data-flat-pack-chat-panel-part="right-header"`, and `data-flat-pack-chat-panel-part="right-header-mobile"`. A right part with no `header` also has `ml-auto`. Because the part is `w-min` and does not shrink, its content must not wrap: use `whitespace-nowrap`, icon buttons, and badges. Use `right_header` for actions beside the panel `header` slot. Use `Chat::Header`'s `right` slot for actions inside that header, next to its title. `right_header_mobile` is the compact set below the chat `sm` breakpoint (640px, the same cutoff as `Chat::Layout`'s default `split_breakpoint`). Below `sm` the mobile part is shown and `right_header` is hidden when both are passed. At `sm` and up, `right_header` is shown and the mobile part is hidden. Pass only `right_header` and it stays visible at every width. Pass only `right_header_mobile` and it shows below `sm`; with no `header` the bar hides at `sm` and up (`sm:hidden`). Both parts render into the DOM and CSS hides one, so do not repeat ids or Stimulus targets across the two slots. Pair `right_header` with `right_header_mobile` when the desktop set has four or more actions, or a long-text badge. The swap follows the viewport (`sm` = 640px), not the panel's container width. A narrow panel on a wide viewport, including a `Chat::Layout` split column, still shows the desktop set.
- `Header`: `left_meta`, `right`.
- `MessageGroup`: `avatar`, `messages`, optional `status` under the last message. Omit `status` and the group markup is unchanged. Put `Chat::SentAt` there for "Sent 2:30 PM", or your own seen-avatars. Flatpack does not decide read vs unread. Put `Chat::LinkCard` in a `message` slot, on its own or after a text bubble. Do not put the card inside a sent or received bubble.
- `ReceivedMessage`/`SentMessage`: `attachments`, `media_attachments`, `meta` (and `actions` for sent).
- `Composer`: `left`, `center` (`textarea` alias), `right` (`actions` alias), `attachments`.
- `TypingIndicator`: optional `avatar`.

## Variants
- Layout: `:single`, `:split`.
- Directional messages: incoming/outgoing across message group and message components.
- Message state: `:sent`, `:sending`, `:failed`, `:read`.
- Attachment type: `:file`, `:image`.

## Example
```erb
<%= render FlatPack::Chat::Panel::Component.new do |panel| %>
  <% panel.header do %>
    <%= render FlatPack::Chat::Header::Component.new(title: "Design chat group", subtitle: "14 members") %>
  <% end %>

  <% panel.messages do %>
    <%= render FlatPack::Chat::MessageList::Component.new(stick_to_bottom: true) do %>
      <%= render FlatPack::Chat::MessageRecord::Component.new(
        body: "Can we ship this by Friday?",
        sender_name: "Mina",
        direction: :incoming,
        state: :sent,
        timestamp: Time.current
      ) %>
    <% end %>
  <% end %>

  <% panel.composer do %>
    <%= render FlatPack::Chat::Composer::Component.new %>
  <% end %>
<% end %>
```

Actions that should stay on the right of a long title use `right_header`. The panel does not pad that bar. The right part is `w-min`, so that content must not wrap.

```erb
<%= render FlatPack::Chat::Panel::Component.new do |panel| %>
  <% panel.header do %>
    <div class="flex min-w-0 items-center p-4">
      <p class="min-w-0 truncate text-sm font-semibold">Riverside studio quarterly launch planning with Alicia, Mina, and the full design chat group</p>
    </div>
  <% end %>

  <% panel.right_header do %>
    <div class="flex items-center gap-2 whitespace-nowrap p-4">
      <%= render FlatPack::Button::Component.new(icon: "search", icon_only: true, style: :ghost, size: :sm, title: "Search", aria: { label: "Search conversation" }) %>
      <%= render FlatPack::Button::Component.new(icon: "bookmark", icon_only: true, style: :ghost, size: :sm, title: "Save", aria: { label: "Save conversation" }) %>
      <%= render FlatPack::Button::Component.new(icon: "bell", icon_only: true, style: :ghost, size: :sm, title: "Mute", aria: { label: "Mute conversation" }) %>
      <%= render FlatPack::Button::Component.new(icon: "dots", icon_only: true, style: :ghost, size: :sm, title: "More", aria: { label: "More conversation actions" }) %>
      <%= render FlatPack::Badge::Component.new(text: "4 new", style: :primary, size: :sm) %>
    </div>
  <% end %>

  <% panel.right_header_mobile do %>
    <div class="flex items-center gap-2 whitespace-nowrap p-4">
      <%= render FlatPack::Button::Component.new(icon: "dots", icon_only: true, style: :ghost, size: :sm, title: "More", aria: { label: "More conversation actions on a small screen" }) %>
    </div>
  <% end %>
<% end %>
```

Four or more actions, or a long-text badge, belong in that pair. The swap follows the viewport, not the panel width, so a narrow split column on a wide screen still shows `right_header`. Give the two slots different controls; both stay in the DOM.

Hide times until hover, tap, or keyboard focus. The time string stays in the tree for screen readers.

```erb
<%= render FlatPack::Chat::SentMessage::Component.new(
  timestamp: Time.zone.parse("2026-11-10 14:30"),
  reveal_timestamp: true
) do %>
  Ready when you are.
<% end %>
```

A group can show delivery copy under the last bubble. Swap that slot for avatars when the host knows the message is read.

```erb
<%= render FlatPack::Chat::MessageGroup::Component.new(direction: :outgoing, show_avatar: false) do |group| %>
  <% group.message do %>
    <%= render FlatPack::Chat::SentMessage::Component.new(
      timestamp: Time.zone.parse("2026-11-10 14:30"),
      reveal_timestamp: true
    ) do %>
      Ready when you are.
    <% end %>
  <% end %>
  <% group.status do %>
    <%= render FlatPack::Chat::SentAt::Component.new(timestamp: Time.zone.parse("2026-11-10 14:30")) %>
  <% end %>
<% end %>
```

Place `Chat::DateDivider` yourself when a conversation needs a time break. The kit does not infer gaps.

A link card sits in the thread as its own message, not inside a bubble.

```erb
<%= render FlatPack::Chat::MessageGroup::Component.new(direction: :incoming) do |group| %>
  <% group.message do %>
    <%= render FlatPack::Chat::ReceivedMessage::Component.new do %>
      Here is the help page if you get stuck.
    <% end %>
  <% end %>
  <% group.message do %>
    <%= render FlatPack::Chat::LinkCard::Component.new(
      title: "Help centre",
      href: "/help",
      description: "Guides and answers.",
      meta: "Support",
      icon: :lifebuoy
    ) %>
  <% end %>
<% end %>
```

Omit `href:` for a muted, non-interactive card. The fallback label is `Unavailable`.

## Accessibility
- Message list jump button includes explicit `aria-label`. Its shadow is `--chat-jump-button-shadow` (the Tailwind `shadow-lg` utility, not `--shadow-lg`). Keyboard focus uses the browser outline in `--focus-outline-color` (`#101010` on light themes, `--surface-content-color` on dark), mapped through `--button-focus-ring-color` on `.fp-chat-jump`.
- Date dividers render `role="separator"` with labels.
- Outgoing/incoming reveal-actions surfaces are keyboard focusable (`role="button"`, `tabindex="0"`).
- `reveal_timestamp:` wrappers are `tabindex="0"` so `:focus-within` can show the time. They are not `role="button"`. The time is never `display: none`, `visibility: hidden`, or `aria-hidden`. At rest it is clipped to zero height so it does not open a gap between bubbles. Showing it on hover, tap, or focus grows the row and shifts later messages.
- Reveal trays fade with `transition-opacity duration-[var(--duration-fast)]` so `prefers-reduced-motion` token collapse applies. Do not use Tailwind `duration-150` on those trays. Timestamp reveal uses the same duration and easing tokens.
- Send button sets contextual `aria-label` (`"Send message"` / `"Sending..."`).
- `right_header` and `right_header_mobile` do not name their controls. Icon buttons there need `title` and `aria-label`. Do not reuse the same `id` or Stimulus target on both slots; both are in the DOM.
- `Chat::LinkCard` with `href:` is one `<a>`. That anchor is the only focusable node. Do not set `aria-label`. The accessible name is the title and meta in the link text. Focus uses `--color-ring`. Without `href:`, the card is a `div` with no `tabindex`.

## Dependencies
- FlatPack install generator setup (`rails generate flat_pack:install`).
- Stimulus controllers: `flat-pack--chat-scroll`, `flat-pack--chat-grouping`, `flat-pack--chat-textarea`, `flat-pack--chat-message-actions`, `flat-pack--chat-timestamp-reveal`, `flat-pack--chat-image-deck`.
- Message history loading uses `FlatPack::PaginationInfinite::Component` when configured.

---

## Architecture Reference

### Stimulus Controllers

#### `chat_scroll_controller.js`

- **Location**: `app/javascript/flat_pack/controllers/chat_scroll_controller.js`
- **Targets**: `messages`, `jumpButtonContainer`
- **Values**: `stickToBottom`
- **Actions**: `checkScroll()`, `jump()`, `newMessageAdded()`
- **Features**: Auto-scrolls to bottom, shows/hides jump button, smooth scrolling

#### `chat_layout_controller.js`

- **Location**: `app/javascript/flat_pack/controllers/chat_layout_controller.js`
- **Targets**: `sidebar`, `panel`
- **Values**: `breakpoint` (Number, default `640`) — set by `Chat::Layout` from `split_breakpoint`
- **Actions**: `openPanel()`, `showPanel()`, `showSidebar()`
- **Features**: Below the breakpoint a `:split` layout shows one column at a time; picking a conversation opens the panel and scrolls it to the latest message, and Back returns to the list. At and above the breakpoint both columns stay visible.

### Design Patterns

#### BaseComponent Inheritance

All components inherit from `FlatPack::BaseComponent`:

- Use `system_arguments` for HTML attributes
- Use `merge_attributes` for attribute merging
- Use `classes()` method with TailwindMerge

#### Constant-Based Styling

Tailwind classes are defined as frozen constants with inline comments for Tailwind CSS scanning. Explicit class literals ensure proper CSS generation.

#### Validation

Required props are validated; enums are validated with descriptive `ArgumentError` messages.

### Key Behaviours

- **Bubble text** — Plain text is escaped. html_safe content is trimmed and rendered, so a link added after one escape stays a link and an apostrophe stays escaped once.
- **Message bubbles** — Incoming uses `--chat-message-incoming-background-color` (`--surface-muted-background-color`) and `--surface-content-color`. Outgoing uses `--chat-message-outgoing-background-color` (`--surface-hover-background-color` on the default palette, `#f0f0f0`) and the same foreground. Dark and ocean set their own outgoing fill so the bubbles stay apart. Corner radius is `--chat-message-radius` (`--radius-md` on charcoal). Inner padding is `--chat-message-padding-x` (`1rem`) and `--chat-message-padding-y` (`0.5rem`). Rounded remaps those three. Timestamps and read receipts use `--surface-muted-content-color` under the bubble. Attachment icons use the attachment tokens on the attachment card. Links inside a bubble inherit the bubble text colour.
- **Message states** — Opacity changes for `:sending`, error indicators for `:failed`, read receipts for `:read`.
- **Auto-growing textarea** — Expands as the user types up to a max height. `TextArea` `variant: :chat` shares `--chat-composer-radius` with the composer shell. On the rounded theme one line stays a pill. Taller text marks the shell with `data-flat-pack-chat-multiline`, which sets that radius to `--radius-xl` and the field's block padding to `1rem`. One line clears the flag. Other themes keep the shell radius. The controls row stays `items-center` on one line. Once the text is taller than one line it becomes `items-end`, so the leading and trailing controls sit on the last line. In a panel the composer is `shrink-0` under a `flex-1` message list, so a fixed-height column grows the field upward.
- **Smart scrolling** — Auto-scrolls to bottom; shows a jump button when scrolled up. The message list hides its bar with `--pane-scrollbar-width`. It is a region named "Messages" and sits in the tab order, so a list with no links still scrolls from the keyboard. The fade uses `--pane-scroll-fade-size`.
- **Avatar integration** — Seamless use of `FlatPack::Avatar::Component` and `FlatPack::AvatarGroup::Component`.
- **Attachments** — File attachments with icons, image attachments with thumbnails, download/view links.
- **Link cards** — A page reference in the thread. Max width matches bubbles (`max-w-[75%] sm:max-w-[500px]`). Radius and padding alias `--chat-message-*` through `--chat-link-card-*`. `--chat-link-card-gap` (default `--space-2`) is important top margin on the wrapper so a card sits 8px below a bubble while `MessageGroup` `space-y-1` stays 4px for bubble-to-bubble. Surface and border use `--surface-*`. Rounded follows the chat-message tokens. There is no thumbnail.
- **Inbox rows** — Name, preview, time, and unread count. Unread uses the primary badge. The row does not clip the count against its corner radius.
- **Panel header titles** — An inline edit in the plain header or the split header title stays on one line and ends in an ellipsis. Both areas use `fp-chat-panel-header` and `min-width: 0`. Editing scrolls the line sideways. Inline edits outside that header still wrap.

### Integration Points

| Integration | Notes |
|-------------|-------|
| Avatar | Used in message groups |
| AvatarGroup | Used in chat headers |
| BaseComponent | All components inherit from it |
| CSS variables | Bubble fills are `--chat-message-incoming-*` and `--chat-message-outgoing-*`. Shape is `--chat-message-radius`, `--chat-message-padding-x`, and `--chat-message-padding-y`. Link cards alias those through `--chat-link-card-radius`, `--chat-link-card-padding-x`, and `--chat-link-card-padding-y`, add `--chat-link-card-gap` (`var(--space-2)`), and paint `--surface-*`. Outgoing follows the hover surface and foreground text. Also uses `--transition-*` (aliases of `--duration-*`) and `--radius-*`; named themes inherit via `data-theme` |

### Source Files

**Components**
- `app/components/flat_pack/chat/layout/component.rb`
- `app/components/flat_pack/chat/panel/component.rb`
- `app/components/flat_pack/chat/message_list/component.rb`
- `app/components/flat_pack/chat/date_divider/component.rb`
- `app/components/flat_pack/chat/message_group/component.rb`
- `app/components/flat_pack/chat/message/component.rb`
- `app/components/flat_pack/chat/message_meta/component.rb`
- `app/components/flat_pack/chat/sent_at/component.rb`
- `app/components/flat_pack/chat/composer/component.rb`
- `app/components/flat_pack/chat/typing_indicator/component.rb`
- `app/components/flat_pack/chat/attachment/component.rb`
- `app/components/flat_pack/chat/link_card/component.rb`

**Tests**
- `test/components/flat_pack/chat/message_component_test.rb`
- `test/components/flat_pack/chat/message_group_component_test.rb`
- `test/components/flat_pack/chat/composer_component_test.rb`
- `test/components/flat_pack/chat/message_list_component_test.rb`

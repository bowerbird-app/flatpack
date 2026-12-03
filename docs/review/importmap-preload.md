# Importmap modulepreload

Measured on the Rails 8 dummy with `GET /`, `GET /demo/charts`, and `GET /demo/forms/text_area`. Counts are `<link rel="modulepreload">` tags in the response.

| Page | Before | After | Heavy before | Heavy after |
| --- | --- | --- | --- | --- |
| `/` | 62 | 21 | 41 | 0 |
| `/demo/charts` | 62 | 21 | 41 | 0 |
| `/demo/forms/text_area` | 62 | 21 | 41 | 0 |

Heavy means the href contains `apexcharts`, `lowlight`, or `@tiptap`. The inline import map still names `apexcharts`, `lowlight`, and `@tiptap/core` after the change. `/demo/charts` still renders `flat-pack--chart`. `/demo/forms/text_area` still renders `flat-pack--tiptap`.

Extension pins append `?deps=@tiptap/core@#{TIPTAP_VERSION},@tiptap/pm@#{TIPTAP_VERSION}`. The `@tiptap/core` pin appends `?deps=@tiptap/pm@#{TIPTAP_VERSION}` so it re-exports the same `core.mjs` those extensions import. `preload: false` is unchanged, so the modulepreload counts above stay the same. Flatpack does not pin `@tiptap/pm`. Marking that package external would 404, because the package root is not published.

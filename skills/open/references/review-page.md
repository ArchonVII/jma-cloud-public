# Review page

For findings, proposed changes, mockups or questions the owner judges point by
point. Copy [review-page.html](review-page.html), fill in the JSON block at its
top and change nothing else. A question with one or two choices is asked the
usual way, without a page.

## Rows

One point per row, never several bundled. Rows keep the order given.

| Field | Holds |
| --- | --- |
| `id` | Lowercase letters, digits and hyphens. Never reuse or renumber one: saved answers hang on it. |
| `problem` | What is wrong, short, in the owner's words for things. |
| `change` | Exactly what Agree does. If nothing should change, "No change:" and why. |
| `suggested` | `Agree` or `Disagree`. |
| `group` | The tab it sits on, such as Fixes, Mockups or Questions. |
| `before`, `after` | Pictures of the running product, one scenario per picture, as files beside the page. |
| `scenario` | What the pictures show, and the window size. |
| `why`, `checked` | The reason, and how the point was checked, or that it was not. |

`id`, `problem`, `change` and `suggested` are required; a red line on the page
names a row that lacks one. A question is a row too: the question is the
`problem`, the recommended answer the `change`. At the top level, `id` names
the review, `summary` holds the score and the first fixes, and `method` how the
review was done. In the JSON write each `<` as `\u003c`.

## Publish and read the answers

- As a Claude artifact: publish it with its pictures and declare the `db`
  capability. Answers are saved in the collection `answers`, one document per
  row `id`, with `verdict`, `note` and `change`; the document `general` is the
  note that belongs to no row.
- Anywhere else, or without `db`, answers stay in the owner's browser. The page
  says so, and Copy answers gives them as text to paste back.
- Changing a row's `change` clears its verdict and keeps its comment. Add
  follow-up rows to the same page, not to a new one.
- Build only the rows marked agree. A comment outranks the verdict beside it.

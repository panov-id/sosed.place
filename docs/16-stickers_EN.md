# Screen 16 — Stickers

## Purpose

A small fixed set of standard stickers for expressing a reaction without words: a tap sends one. They work **in a conversation and at a table**, and they are part of the alpha (the owner's decision of 2026-10-13).

**There is nothing to administer, buy or upload.** The set is the same for everyone and it is fixed; there is no catalogue editor, no payments and no pictures of one's own.

**In a conversation and at a table — clarified 2026-08-30.** It was first recorded as "in a conversation only"; a table is not a conversation, and the question would have surfaced in code. At a table the stickers are the same and follow the same rules, but **the node sees them**: a table has no end-to-end encryption by construction (screen 19). There are still no stickers in the feed.

**Not in the feed — settled 2026-08-27.** The feed is text and image attachments are unavailable (screen 4). A sticker in place of a phrase would be an image in the feed — an exception to a rule that holds precisely because it has none. The cost is accepted: the feed stays dry to look at, and the feed is the first thing a newcomer sees.

## Logic

- **A tap sends it.** Next to the input field of a conversation (and of a table's lines) sits a button that opens the set; tapping a sticker sends it at once, with no second confirmation. A sticker is a reaction of its own rather than a decoration, so it is picked where a reply is written; there is no section of stickers elsewhere in the app.
- **One sticker per line, and instead of text** (settled 2026-08-26): a sticker is a reply of its own, not a decoration on a phrase. Regular messages stay text-only.
- **The node does not see which sticker was sent in a conversation — settled 2026-08-27.** The client puts the sticker's identifier **inside the ciphertext**, under the same conversation key as the text. Otherwise the sticker would travel as a plain field, and the node would know a piece of the content of a two-person conversation, while §8.13 holds exactly the opposite. At a table nothing is encrypted: the node sees the sticker as it sees the lines and the board (screen 19), and the screen says so.
- **The set is loaded in advance, at app start, as a whole, and never at the moment of sending or receiving** (clarified 2026-09-14 after the review panel). The load of a picture is visible on the network by itself: a request made when a sticker is sent or delivered would give away the choice as well as an open field does.
- **Every sticker has a name — decided 2026-08-29.** A short word sits beside the image: "waving", "asleep", "brought coffee". One decision closes two failures at once.
  **The terminal.** `depth` is a text client, and "one sticker, instead of text" makes a line it cannot render at all. It prints `[waving]` — not an image and not a blank, but what the person meant.
  **The screen reader.** A sticker is a **whole line**, and a line without a single word reads as empty space. The name is its text alternative, and it is the same text the terminal prints.
  **The name travels with the set, not in the line:** inside the ciphertext stays the identifier only. The names are ours, so they need no moderation queue, and they are translated into every storefront language (machine translation first, a native speaker improving it later — `xor.ad/docs/accessibility-and-i18n_EN.md`).
- **At a table: at most six a minute** (2026-09-16), and a sticker needs no moderation queue there either: the images are ours and a user cannot send their own.
- **A sticker disappears with the conversation**, like everything else: it is part of a line, and lines live only on the devices (§8.8).
- **A sticker can be reported** (decided 2026-09-03): the form gains the kind `sticker` beside `feed_message`, `offer`, `table_line`, `chat` and `other`, and the snapshot carries **only** the identifier and the name of the sticker, both of which are public anyway. No line of a conversation goes into it: a conversation is encrypted on the devices, and there is nothing to take.

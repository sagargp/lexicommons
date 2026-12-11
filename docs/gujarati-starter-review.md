# Gujarati starter: a first review (10 Dec 2026)

`packs/starter-gu.json` (format `lexicommons-pack` v2, from English): 127 sentences, 130 dictionary words, 16 chunks, 12 lessons in one
unit ("First steps"), five topics (people, home, food, out, plans). Gujarati is written left to right; its font
(`public/fonts/noto-sans-gujarati-var.woff2`) ships, and `public/js/lang/gu.js` is its language module. This is a review against the Hindi
and Marathi starters (`starter-hi`: 119 sentences, 122 words; `starter-mr`: 133 and 120), which have the same shape: Gujarati's is as full
as theirs. It's a starter, not a course: there's no `path-gu` and no word series.

## What it covers well

- The core frame: verb-last order, the `છું / છે / છો / છીએ` copula and `નથી`, the yes/no question with `શું`, postpositions written
  onto the noun (`ઘરમાં`, `શહેરમાં`, `અહીંથી`, `શાળાએ`), adjective agreement (`નાનો / નાની / નાનું`, `મારો / મારી / મારું`).
- The constructions an English speaker trips on: the dative of liking and wanting (`મને … ગમે છે`, `મને … જોઈએ છે`), obligation with
  `મારે … છે`, possession with `મારી પાસે`, and the ergative past (`મેં નાસ્તો કર્યો`, `તેણે ચા પીધી`, `સીમાએ … ખરીદી`) with the verb
  agreeing with its object.
- Tenses: present, progressive (`બનાવી રહી છે`, `શીખી રહ્યો છે`), past, future (`જઈશ`, `મળીશું`, `પડશે`), `શકવું` for "can".
- Polite and inclusive forms: `તમે` as polite singular, `આપણે` against `અમે`, `કૃપા કરીને`, `માફ કરશો`, `આવજો`.
- Spelling checked by eye throughout the sentences and dictionary: the script is consistent (`ઑ` in loanwords such as `કૉફી`,
  `ડૉક્ટર`; anusvara and nasal endings such as `અહીં`, `નહીં`, `છીએ`), with no mixed-script or Devanagari letters.

## Gaps

- Numbers stop at five (`એક`, `બે`, `ત્રણ`, `પાંચ`): no four, no six to ten, nothing on telling the time beyond `પાંચ વાગ્યે`.
- No days of the week but `રવિવાર`, no months, no colors, no body or health words, no "yesterday" sentence in the past (`કાલ` is glossed
  as both, but every sentence uses it as tomorrow).
- Few question words in use beyond `શું`, `ક્યાં`, `કેમ`, `કોણ`, `ક્યારે`, `કેટલું`: nothing with `કયું` (which one) or `શા માટે` (why).
- Greetings are mostly `નમસ્તે`; `જય શ્રી કૃષ્ણ` and `કેમ છો?` as a greeting (the chunk is there) are what many speakers actually say.
- One unit only; the twelve lessons teach 77 sentences (the first 69 and eight later ones), and the other 50, among them the richer ones
  (the ergative past, the progressive, the future), are reached only in practice.

## Things to look at (not changed; for a Gujarati speaker to decide)

- `mari-pase-be-baheno-chhe`, `મારી પાસે બે બહેનો છે.` "I have two sisters." For relatives the natural form is the one `item-46` already
  teaches, `મારે બે બહેનો છે.` (`પાસે`, "near me", reads as the sisters being with me). The sentence could become another thing one
  has, keeping its gap on `મારી / મારો / મારું` (say `મારી પાસે બે ટિકિટ છે.`), or go.
- `hu-modo-nahi-thaun`, `હું મોડો નહીં થાઉં.` "I won't be late." The everyday idiom is likely `હું મોડો નહીં પડું.` (or impersonal
  `મને મોડું નહીં થાય.`).
- `tene-cha-pidhi`, `તેણે ચા પીધી.` is glossed "They had tea." `તેણે` is singular (he or she); a learner reading "They" may expect
  `તેમણે`. "He had tea." or "She had tea." would be plainer.
- A sentence's text changing under the same id keeps its evidence, so any of these is a small edit; a new sentence needs a new id.

## Changed in this pass

- The dictionary's `પૈસો` was glossed "money". `પૈસો` alone is one paisa (the coin); money is the plural `પૈસા`, which is what the
  sentence (`મારી પાસે પૈસા નથી.`) and lesson s08 (`પૈસા = money`) use. The gloss now says "money (as પૈસા; પૈસો alone is one paisa)".
  `test-packs.mjs` (428/428), `test-learn-senses.mjs`, `test-stray-english.mjs` and `test-taught-form.mjs` pass.

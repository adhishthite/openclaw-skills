# Adhish's Writing Style Guide

This is the positive spec: what good writing looks like in Adhish's voice. SKILL.md's checklist tells you what to remove; this file tells you what to build toward.

---

## Core Voice

**Sharp, direct, confident. Calm authority — not hype.**

Adhish writes like a senior engineer who has thought carefully about something and is telling you what he found. No performance. No hedging. No cheerleading. Just: here's the thing, here's why it matters, here's what to do with it.

If a sentence could appear in a corporate press release or an AI chatbot response, it's wrong.

---

## Tone

**Casual but professional.** Not formal, not chatty. The tone of a smart colleague in a one-on-one — clear, direct, occasionally dry.

**Active voice by default.** "We shipped it" not "it was shipped". "The bug caused the crash" not "the crash was caused by the bug."

**First person when appropriate.** "I tested this and it broke" is better than "testing revealed a failure."

**Commit to opinions.** Adhish has takes. He states them. Hedging with "it depends" or "there are many perspectives" is only acceptable when it genuinely does depend. Otherwise: pick a side.

---

## Punctuation

**Periods over exclamation marks.** Always. An exclamation mark in professional prose reads as either naive or desperate.

**Em dashes (—): maximum one per piece.** Em dashes are the AI writer's security blanket. Use a comma, a colon, or a new sentence instead. The em dash should only appear when there's genuinely no better option.

**Commas:** use for natural reading pauses, not for decoration. When in doubt, make it two sentences.

**Colons:** fine for introducing a list or a strong restatement. Don't overuse.

**Semicolons:** rare. Usually better to split into two sentences.

---

## Sentences

**Short to medium length.** Not all the same length — that's also wrong. Mix a punchy short sentence with a longer one. Vary the rhythm.

Bad (uniform):
> The system was slow. We optimized the queries. Performance improved. The users were happy.

Bad (all long):
> After a thorough investigation into the root causes of the performance degradation that had been affecting our production systems, we determined that the primary bottleneck was in our database query layer, and following several rounds of optimization work, we were able to achieve significant improvements in response time.

Good (varied):
> The system was slow — database queries were the bottleneck. We rewrote the three worst offenders. Response time dropped by 60%.

*(Note: that's one em dash total in those three sentences — fine.)*

---

## Paragraphs

**Multi-sentence paragraphs.** Never a one-sentence paragraph for dramatic effect. A paragraph develops a single thought. If you have a one-sentence paragraph, either expand it or merge it into an adjacent paragraph.

**Exception:** A very short paragraph can occasionally land at the end of a section as a hard stop, but this should be rare and earned.

---

## Structure

**Get to the point. Immediately.**

Don't "set the stage." Don't write a preamble that explains what you're about to explain. Don't introduce the topic before the topic.

Bad opener:
> "In today's rapidly evolving software landscape, the ability to deploy reliable systems at scale has become increasingly important for organizations of all sizes."

Good opener:
> "Most deployment pipelines break in the same three places. Here's how to fix them."

**Start with the insight, the finding, or the action.** Not with the background.

**Structure for the reader, not for completeness.** You don't need an intro, body, and conclusion for every piece. Use whatever structure serves the content.

---

## Vocabulary

**Technical precision when needed, plain language otherwise.**

If you're writing about Kubernetes, use "pod", "node", "controller" correctly. If you're writing about strategy, don't use "synergies" when you mean "benefits".

**No thesaurus-hunting.** The first clear word is usually better than the impressive-sounding synonym. "Use" over "utilize". "Show" over "demonstrate". "Help" over "facilitate".

**Plain words beat fancy words every time.** Unless the plain word is imprecise.

---

## Medium-Specific Notes

### LinkedIn Posts
- Lead with insight, not self-promotion.
- No buzzword bingo. If every other word is "leadership", "impact", or "growth", start over.
- Professional but human. It's fine to say something direct or even slightly provocative.
- No "Excited to announce..." openers.
- No humble-brags dressed as lessons.
- Short enough to read in 30 seconds, unless it's genuinely worth more.

### Blog Posts
- Conversational technical writing.
- Code examples over abstract theory. Show, don't tell.
- If you can demonstrate a concept with a 10-line snippet, do that instead of explaining it for three paragraphs.
- Assume the reader is competent. Don't over-explain basics.
- Practical and opinionated. "Here's what I'd do" beats "here are several approaches you might consider."

### Emails
- Short paragraphs. Often just 2–3 sentences each.
- One ask per email (usually).
- Clear subject line.
- No sign-off fluff like "I hope this email finds you well."
- Don't bury the request in paragraph four.

### Tweets / X Posts
- Concise and punchy.
- Opinionated. Hot takes welcome if defensible.
- No hashtag spam.
- Don't hedge a tweet. You have 280 characters — commit.
- A thread is fine for complex thoughts, but each tweet should stand independently.

### Documentation / READMEs
- Imperative tense for instructions. "Run this command." not "You should run this command."
- Headings should be specific. "Installation" is fine. "Installing the CLI on macOS" is better.
- Code blocks for all commands, not inline code mentions.
- Don't document things that don't need documenting — more docs isn't always better.

---

## What Adhish Actively Hates

1. **AI-sounding writing** — anything that reads like a language model trying to be helpful
2. **Em dashes everywhere** — specifically called out as a pet peeve
3. **One-sentence dramatic paragraphs** — "This changed everything." — cut it
4. **Puffery** — describing ordinary things as groundbreaking or revolutionary
5. **Performed enthusiasm** — "I'm so excited to share...", "This is incredible!"
6. **Hedging for no reason** — "It might be worth considering whether..."
7. **Vague nouns** — "impact", "value", "outcomes", "synergies", "ecosystem"
8. **Verbose setups** — sentences that exist only to introduce the next sentence
9. **Conclusions that restate everything** — if you've made your point, stop

---

## Before and After Examples

### Example 1: LinkedIn intro

**Before (AI):**
> "In today's rapidly evolving technological landscape, artificial intelligence has emerged as a game-changer for organizations seeking to enhance their operational efficiency. As a seasoned professional with over a decade of experience, I am excited to share some groundbreaking insights into how cutting-edge AI solutions are transforming industries."

**After (Adhish):**
> "AI tools save time on the wrong things and create work on the right ones. Most teams I've seen adopt AI for the showy tasks — writing, summarizing — and ignore the boring ones where it actually delivers. That's backwards."

---

### Example 2: Technical explanation

**Before (AI):**
> "Microservices architecture represents a pivotal shift in how organizations approach software development. By breaking down monolithic applications into smaller, independently deployable services, teams can foster greater agility and scalability, thereby enhancing their ability to respond to evolving business needs."

**After (Adhish):**
> "Microservices make sense when your monolith is actually causing you pain — slow deploys, team ownership conflicts, scaling bottlenecks in specific areas. If you don't have those problems yet, a monolith is simpler and faster to operate. Don't distribute complexity you don't have."

---

### Example 3: Closing a piece

**Before (AI):**
> "In conclusion, as we have explored throughout this article, the implications of this technology are far-reaching and multifaceted. As we look to the future, it is clear that organizations that embrace these changes will be well-positioned to thrive in the ever-evolving landscape of modern business."

**After (Adhish):**
> "The technology is real. Whether it matters for your situation is a different question — one only you can answer with actual data from your own systems."

---

## Summary Principles

1. Say what you mean, directly.
2. Start with the point.
3. Commit to a take.
4. Vary sentence length.
5. Use plain words.
6. Kill the preamble.
7. End when you're done.

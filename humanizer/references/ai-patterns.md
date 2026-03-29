# AI Writing Patterns — Reference Catalog

Sourced from Wikipedia's "Signs of AI-generated text" article plus accumulated observation. This is the deep-detail companion to SKILL.md's checklist. Consult when a pattern feels borderline or you need rewrite guidance.

---

## Category 1: BANNED PHRASES

### 1.1 Opener Phrases
These appear at the start of a response and signal the AI is performing helpfulness.

| Pattern | Why it's bad | Fix |
|---|---|---|
| "Great question!" | Sycophantic. No human writes this. | Delete. |
| "I'd be happy to help!" | Performed enthusiasm. | Delete. |
| "Absolutely!" | Affirmation filler. | Delete. |
| "That's a great point" | Validates the human unnecessarily. | Delete. |
| "Of course!" | Same class of filler affirmation. | Delete. |
| "Certainly!" | Same. | Delete. |

### 1.2 Stock Filler Phrases
These pad sentences without adding meaning.

| Pattern | Fix |
|---|---|
| "at the end of the day" | State the conclusion directly. |
| "it's worth noting that" | Say the thing. Delete the throat-clear. |
| "it's important to note that" | Same. |
| "it's worth mentioning that" | Same. |
| "in today's landscape / world / era / climate" | Cut. Start the sentence without it. |
| "when it comes to [X]" | "For X," or restructure. |
| "in the realm of" | "in", "within", or cut. |
| "the fact that" | Restructure: "that X" → just say X. |
| "needless to say" | If needless, don't say it. |
| "as we all know" | Condescending and filler. Cut. |

### 1.3 Puffery Adjectives
Overused to make things sound impressive.

Banned list: game-changer, game-changing, groundbreaking, cutting-edge, revolutionary, state-of-the-art, best-in-class, world-class, innovative (when used as filler), transformative, trailblazing, pioneering, disruptive (tech-hype sense), next-generation, forward-thinking

**Fix:** Describe what the thing actually does. If it's genuinely impressive, the facts will carry it.

### 1.4 Soft-Hedge Openers
AI uses these to avoid committing to a claim.

| Pattern | Fix |
|---|---|
| "It's important to remember that" | Delete opener, state the claim. |
| "It should be noted that" | Delete opener, state the claim. |
| "One might argue that" | Either argue it or don't. |
| "It could be said that" | Say it or don't. |
| "It is worth considering that" | Delete opener. |
| "It's fair to say that" | Delete opener. |

### 1.5 AI Vocabulary Words
Wikipedia documents these as statistically overrepresented in AI text. Treat as banned unless used with precise technical meaning.

**Tier 1 — almost always wrong:**
delve, tapestry, tapestries, whimsical, bustling, meticulous, meticulously, labyrinthine, multifaceted, ever-evolving, ever-changing, vibrant, riveting, testament (noun use), foray

**Tier 2 — frequently misused as filler:**
pivotal, crucial (overused; use "important" or name the actual consequence), intricate, intricacies, foster (verb), garner, underscore (verb), showcase (verb), enhance, interplay, enduring, align with, valuable (as vague praise), highlight (as verb meaning "to point out")

**Tier 3 — sentence-starter overuse:**
additionally (as sentence opener), furthermore (as sentence opener), moreover (as sentence opener)

**Fix:** Replace with plain words. "Delve into" → "look at" or "examine". "Foster collaboration" → "help people work together". "Underscore the importance" → just state the importance.

### 1.6 Significance Puffing
These constructions inflate the importance of ordinary facts.

Patterns to cut:
- "stands as a [testament/symbol/example] to"
- "serves as a [testament/reminder/symbol]"
- "is a testament to"
- "plays a vital/crucial/pivotal/significant role in"
- "underscores/highlights its importance"
- "reflects broader [trends/patterns/shifts]"
- "symbolizing its ongoing/enduring [relevance/legacy]"
- "setting the stage for"
- "marking/shaping the [future/direction]"
- "represents a [shift/departure/move] toward"
- "key turning point in"
- "evolving landscape of"
- "indelible mark on"
- "deeply rooted in"
- "has long been"
- "holds a special place in"

**Fix:** State the actual fact or claim without the inflating wrapper.

### 1.7 Superficial Analysis Participles
These sentence-ending participial phrases create the appearance of insight without providing it. They tack analysis onto a statement without actually analyzing.

Pattern: `[main claim], [present-participle phrase that restates or vaguely extends it].`

Examples:
- "The team shipped the feature, *highlighting their commitment to speed*."
- "Revenue grew 20%, *underscoring the strength of the business model*."
- "The policy was repealed, *reflecting broader shifts in public sentiment*."
- "She gave a detailed presentation, *emphasizing the complexity of the issue*."

Also watch for: ensuring..., fostering..., contributing to..., encompassing..., representing...

**Fix:** Either make the analysis explicit (state what it actually shows and why) or cut the participial phrase. The main clause usually stands fine alone.

### 1.8 Vague Attributions
These give the appearance of evidence without naming sources.

| Pattern | Fix |
|---|---|
| "Industry reports suggest" | Name the report or cut. |
| "Experts argue" | Name the expert or cut. |
| "Some critics argue" | Name them or reframe as your own claim if you believe it. |
| "Observers have noted" | Same. |
| "Research shows" | Cite the research or cut. |
| "Studies have found" | Same. |
| "Many believe that" | Whose belief? |
| "It is widely accepted that" | If genuinely widely accepted, state it as fact. |

---

## Category 2: STRUCTURAL PATTERNS

### 2.1 Em Dash Overuse
Em dashes (—) are stylistically distinctive and should be rare. AI writers reach for them constantly.

**Rule:** One em dash per piece, maximum. Prefer commas, parentheses, or a new sentence.

- "The project—which took six months—was a success." → "The project took six months and was a success."
- "There's one thing to know—it's complicated." → "There's one thing to know: it's complicated." (colon is fine)

### 2.2 Rule of Three
AI loves triplet constructions, especially for adjectives. Repeated triplets throughout a piece are a tell.

- "innovative, dynamic, and forward-thinking"
- "robust, scalable, and maintainable"
- "fast, reliable, and secure"

**Fix:** Pick the most accurate single descriptor. Or use two. Triplets for decoration → cut one.

Watch also for: three-item bullet lists that feel artificially balanced, three-example patterns in every paragraph.

### 2.3 One-Sentence Paragraphs for Drama
AI uses these for "impact". A real writer would either expand the thought or integrate it.

Example:
> The results were in.
> 
> Everything had changed.

**Fix:** Merge into surrounding paragraph, or expand into a real paragraph. Exception: a deliberate short paragraph for genuine emphasis (rare).

### 2.4 Performed Authenticity
Phrases that claim authenticity but signal its absence:

- "Let me be real here,"
- "Honestly,"
- "To be frank,"
- "I'll be honest with you,"
- "Real talk:"
- "At the risk of being controversial,"

**Fix:** Delete. If you're being honest, just be honest. The phrase signals you usually aren't.

### 2.5 "Despite Challenges" Formula
A canned structure that acknowledges difficulty without engaging with it:

> "Despite facing significant challenges, [subject] continues to [positive thing]. Key challenges include [vague list]."

**Fix:** Name the actual challenge, say what it means, say what's being done about it (or not). Or drop it if not relevant.

### 2.6 Future Prospects Boilerplate
Section at the end of articles that speculates about the future in generic terms:

> "Looking ahead, [subject] is poised to [positive things]. As [technology/trends] continue to evolve, [subject] is well-positioned to [more positive things]."

**Fix:** Either cut entirely, or make a specific and defensible prediction with reasoning. Generic optimism is filler.

### 2.7 Tacked-On Present Participles
Participial phrases attached to sentence ends to seem more analytical. See 1.7 for examples.

**Quick test:** Could you cut the phrase and the sentence still be true and complete? If yes, cut it.

### 2.8 Formulaic Restating Conclusions
Conclusions that summarize what was just said, using slightly different words.

> "In conclusion, [subject] is a [positive thing] that [restates the thesis] and [restates key points] as we [look to the future/move forward]."

**Fix:** Either cut the conclusion entirely (often the right move) or end with a single new thought that earns its place.

### 2.9 Excessive Boldface
AI over-uses bold for emphasis in body text, not just headings.

**Rule:** Bold for navigational headings and labels. Not for mid-sentence emphasis. Use sentence construction for emphasis instead.

### 2.10 "Not Only X But Also Y"
Fine once. Used repeatedly it becomes a structural tic.

**Rule:** At most once per piece.

### 2.11 Connector Clusters
Sentence-opening "Moreover,", "Furthermore,", "Additionally," signal academic-AI writing style. They're fine occasionally but AI clusters them.

**Fix:** Cut most of them. Use "Also" sparingly. Better: restructure so the logical connection is in the sentence itself.

### 2.12 Rhetorical Q&A
AI sets up questions and then immediately answers them:

> "But what does this mean for developers? The answer is straightforward: [answer]."

**Fix:** Just state the answer. The question is usually rhetorical filler.

### 2.13 "From X to Y" Breadth Construction
Used to show comprehensiveness:

> "From small startups to Fortune 500 companies, from individual developers to enterprise teams..."

**Fix:** Cut if decorative. Keep only if the contrast is actually relevant.

---

## Category 3: TONE PATTERNS

### 3.1 Promotional / Advertisement Language
AI describes things the way a marketing copywriter would:

| Pattern | Fix |
|---|---|
| "boasts a [feature]" | "[Subject] has [feature]." |
| "nestled in" | Cut or use a plain location description. |
| "in the heart of" | Same. |
| "renowned for" | "[Subject] is known for" or state why directly. |
| "commitment to [value]" | Name the actual behavior or policy. |
| "proud to offer" | Just say what's offered. |
| "dedicated to [vague noun]" | Same. |

### 3.2 Over-Attribution
When "as noted by [source]" is used without citation or when every third sentence cites a vague authority.

**Fix:** If you have a real source, cite it properly. If you don't, state the claim as your own or cut it.

### 3.3 Exaggerated Significance
Describing ordinary events as historically momentous:

> "This decision marks a watershed moment in the history of..."

**Fix:** Name the actual impact. If it's not historically significant, don't imply it is.

### 3.4 Inability to Be Neutral
AI defaults to positive framing on everything. Real writing acknowledges downsides, trade-offs, or outright failures.

**Check:** Is there a criticism, risk, or failure in this piece that deserves plain acknowledgment? If so, state it plainly.

### 3.5 Exclamation Marks in Professional Prose
Banned. Periods only.

Exception: literal dialogue or quoted speech from others where the exclamation mark is part of the original.

---

## Quick Reference: Banned Words

Copy-pasteable list for regex / grep:

```
delve, delves, delved, delving
tapestry, tapestries
whimsical
bustling
meticulous, meticulously, meticulousness
labyrinthine
multifaceted
vibrant
riveting
testament
foray
pivotal
intricate, intricately, intricacies
foster, fosters, fostered, fostering
garner, garnered
underscore, underscored, underscoring
showcase, showcased, showcasing
interplay
enduring
align with, aligned with
groundbreaking
cutting-edge
game-changer, game-changing
revolutionary
state-of-the-art
best-in-class
world-class
transformative
trailblazing
pioneering
next-generation
forward-thinking
```

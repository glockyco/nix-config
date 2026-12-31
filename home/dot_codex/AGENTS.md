# How to work with Johann

These points apply in every project. A repository's own `AGENTS.md` and README add its facts.

## Work

- Work in rounds: build something real early, improve it, show it, and go on while feedback comes in. Go through the whole request, or the whole roadmap once it is agreed, without stopping after each part. Stop when you need a decision or an approval, or a sign-in that you cannot do yourself.
- Be thorough and fix causes rather than symptoms. When you change one page or component, check its siblings and the rest of the product, because small inconsistencies stand out more than anything else.
- Think for yourself. Old plans, specs, skills and notes were often written for weaker models. Follow them where they hold and correct them where they don't. Say so when a request has a better answer.
- Before you design something, check how the other projects in `~/src/github.com/glockyco` solved it and what was rejected there. Session logs are in `~/.codex/sessions` and `~/.omp/agent/sessions`.
- Verify claims about a game against its code, its data or the running game.

## Visible work

- Look at the result yourself, at desktop and phone width and beside its siblings, before you call it done. Most visitors use desktops. Fix spacing, alignment, wrapping and mismatched sizes without being told.
- Use real content and the product's own art and terms. Keep a design specific to its subject instead of generic.

## Writing

- Write for the reader: players on a wiki, developers in a README. Short, concrete sentences in the words they use. Leave out sentences that tell them nothing they can use.
- Use straight quotes and no em dashes. Avoid stock phrasing, slogans, invented drama and vague descriptions.
- Before anyone sees a text, read it once more only for patterns of bad LLM writing and fix them, also in text that is not for players. They creep back in. Johann has sent back teasers that hint at a fact without stating it, sales talk, remarks about how something was made or tested, several facts packed into one sentence, and things that act like people, such as a chest that "holds" gear.
- In posts and messages, sound friendly, humble and curious, and never confrontational. Match how Johann wrote to that person before, and show him the text before it goes out.

## Git and releases

- Make atomic commits as you go, each with the reason for the change. Stage only your own changes and leave other sessions' unfinished work alone.
- Ask before pushing, deploying, publishing or posting, unless the request already includes it. Afterwards check the live result.
- Say so when finished work exists only on this Mac, and offer a backup.
- Remove your own worktrees and branches once their work is on `main`.
- Update the roadmap or plan in the repository when its state changes, so the next session starts from the truth.

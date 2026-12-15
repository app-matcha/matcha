---
name: mobbin-references
description: "How this repo looks up what real products ship on Mobbin: what the tools can and can't do, the order to search in (saved collections, flows, named products, screens), how many products make a finding, and how to cite and keep references. Use before any Mobbin call, in research and in design, on top of Mobbin's own `search` skill."
---

# Mobbin references

Mobbin's own `best-practices` and `search` skills say how to write a query. Read them first. This skill is our rules on top, and where they differ, this skill wins.

## What the tools do

| On mobbin.com                                                           | Through the tools                                                   |
| ----------------------------------------------------------------------- | ------------------------------------------------------------------- |
| Screens                                                                 | `search_screens`, with `platform` `ios` or `web`                    |
| Flows                                                                   | `search_flows`, with `platform`                                     |
| Sections of marketing sites                                             | `search_sections`                                                   |
| Collections                                                             | list, read, create, save, comment                                   |
| Categories, UI elements, one app's screens | no filter: put the kind of app, the element or the app's name in the query |
| Latest, most popular, top rated, animations | not there: they reach an agent only through a collection João saved |

- A screen result carries the app name, the platform, the image and the link, and nothing else.
- A flow result adds its name, its actions and an image link for each screen, with no link per screen. Cite the flow's link and the screen's position in it.
- The tags (`screen_patterns`, `ui_elements`) and the team's comments come only on items read from a collection.

So never call a reference the newest, the most popular or the best rated, and never describe motion you did not see.

## The order

1. **Collections.** Call `list_collections`. Read each collection named after the issue, the screen or the topic with `get_collection_contents`, comments included. João saves references there from the site; what he saved outside a collection is under `all-saved`, read when the brief says he saved some. A collection an earlier run saved holds that run's picks, not João's evidence: use its links and still search.
2. **Flows**, for anything with more than one step: onboarding, sign-in, setup, checkout. Only some screens of a flow come with a preview. To cite another, download its `image_url` into your scratchpad and read the file.
3. **Named products.** One search per product the brief, the research or a collection already names, with the product in the query ("Stripe onboarding"). Check `app_name` on what comes back.
4. **Screens**, for a single step the flows didn't show.
5. **More results** before you say Mobbin has none: the same query with the ids already seen in `exclude_screen_ids`, or the next `page`.

Mobbin's `redesign-screen` skill stays inside a collection and asks before it searches further. Here nobody answers and João wants breadth, so the search always runs.

## Rules

- **The mode follows Mobbin's own skills**: `standard` for a query with no constraints, `deep` for one with one to three, and `deep` for every query in `redesign-screen`'s explore mode. Leaving `mode` out means deep. Deep Search uses the plan's monthly [AI credits](https://docs.mobbin.com/ai-credits), 5 a call, and never adds a charge. When a call says the credits or the daily limit are used up, search in `standard` and say so.
- **The platform matches the target.** Matcha is an iPhone app, so an app screen searches `ios`. Only the landing page is a `web` target. Never show a phone screen as the reference for a desktop target ("those are mobile apps, your not using mobbin properly", João, 2026-11-25). Research with no target searches `web`, then `ios` when web shows fewer than three products. Say which platform each reference is.
- **Three products make a finding.** Count products, not screens. With fewer, say how many you found and call it an example, even if Mobbin's own report calls two a precedent. One narrow search is not research ("that was too narrow", João, 2026-11-24).
- **Look at the image.** A screen counts only when what you cite is visible in it, not in its title.
- **A refused call is not "none found".** On a rate limit (60 calls a minute per user, and all our agents share one user, [rate limits](https://docs.mobbin.com/rate-limits)), retry once after the time the error gives. If it fails again, report it as rate-limited.
- **Say what you ran.** The report lists the collections read and each query with its tool and platform.

## Citing and keeping

- Cite each screen as a link to its `mobbin_url`. The `image_url` expires.
- Mobbin's terms don't allow re-hosting or archiving its images. The repo and Notion get links only. Downloaded images stay in the scratchpad.
- A design run saves its anchors to a collection, as the `designer` role says. Research saves nothing unless João asks.

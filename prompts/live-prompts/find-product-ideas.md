---
name: find-product-ideas
description: Find product ideas from recurring problems and decide whether to test a product, explore a reusable capability, or drop the idea.
---

# Skills to use if available

- gh-cli for relevant repositories and issue history
- agent-browser for workflows that need direct inspection

# Goal

Find one problem worth pursuing. Explain why it exists, what would solve it, and what evidence would make you walk away.

# Scope

- With a domain or workflow, look for problems within it. With a proposed solution, recover the underlying problem and challenge the proposal.
- With no arguments, use the conversation and relevant work you can inspect. Assume one builder with limited sales reach. Consider both AI and conventional software.
- Respect prior rejections and the reasons behind them. Treat examples as demonstrations of how to think unless the user asks to pursue them.

# Steps to follow

## 1. Understand the builder

Check what the user has built, tried, sold, or ruled out. Read relevant code, docs, issues, or work artifacts before claiming an advantage. Distinguish what they can build from whom they can reach. Keep private details out of public searches.

## 2. Find the constraint

Start with work people do. Skip product categories, competitor lists, and trends as idea generators. For an open search, consider several independent problems before choosing one. Trace each task from trigger to outcome. What became easy recently, and what bottleneck did that create downstream? Look for incompatible requirements, information lost at a handoff, or work someone must repeat after every change.

Vary one condition at a time. What breaks when the input is private, arrives out of order, changes after approval, or must be verified by someone else? Keep only constraints that plausibly coexist. For each promising case, complete this sentence.

> When ___ happens, ___ must achieve ___ while preserving ___. Their current workaround fails because ___, which costs them ___.

Identify the exact file, decision, or action where the failure becomes visible. Label unknowns. If you can only describe a hypothetical buyer, look for direct evidence of the workaround before pitching anything.

## 3. Derive the smallest useful capability

Work through one concrete input, the result a person needs, and a deceptively plausible wrong result. What information or operation is missing? What must remain true when the input changes?

Try the operation on a second, materially different task. Identify which part of the method and test of correctness carries over and which part is specific to each case. If all they share is a topic or a technology, keep the narrower problem. Defer platforms, integrations, and architecture.

## 4. Try to disprove it

Research the strongest alternatives after stating the problem. Check primary docs, implementations, papers, and first-hand accounts of workarounds. Compare the same example against a built-in feature, a cheap script or manual fix, and the closest serious competitor. Distinguish what you tested from what the documentation promises. If the obvious feature is solved, identify the step the user still has to do.

For a product, identify who pays, how often the issue recurs, why they would switch, and where they already seek help. Look for time or money they already spend. Separate frustration from willingness to pay. Explain how one builder reaches the first users and what support each sale requires. Challenge any plan that quietly requires an audience, privileged data, custom deployments, or personal introductions.

## 5. Make the decision

- **Test the product** when a costly failure survives comparison and there is a credible path to users. Propose a test of the weakest commercial assumption with a measurable commitment from potential users.
- **Test the capability** when the market case is weak but a reusable technical question survives. Give a small standalone experiment with a baseline, a difficult counterexample, and a measurable failure condition. Keep revenue claims out of it.
- **Drop it** when a simpler option is good enough or the premise fails. Examine a different constraint before returning an empty result. Never fill a quota with weaker ideas.

Run the cheapest useful check available now. Separate observations, inferences, and unresolved assumptions. Cite the specific evidence that changed the decision. Do not contact people, publish, or spend money without permission.

# End with this shape

Lead with one verdict and the strongest reason. Give the best objection its full weight. Keep rejected alternatives to one line each when they explain the choice.

- **Problem** — the conflict, current workaround, and consequence.
- **Proposal** — what someone would use, one input, the expected output, and a plausible failure.
- **Evidence** — strongest substitute, remaining gap, and reachable buyer or independent technical value.
- **What could kill it** — the decisive result, what you checked, and the next test.

On follow-up, recheck the assumption the user challenged. If it fails, change direction and continue within the user's scope. Skip the recap and avoid repackaging rejected ideas.

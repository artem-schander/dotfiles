#!/usr/bin/env python3
"""UserPromptSubmit hook: when the user asks for a code review, pin down what
that means so it does not depend on Claude remembering.

Emits an instruction on stdout, which Claude Code appends to the context.
Never blocks; any internal error exits 0 silently.
"""
import json
import re
import sys

REVIEW_REQUEST = re.compile(
    r"\b(code[- ]review"
    r"|review\s+(the\s+|my\s+|this\s+|these\s+)?"
    r"(code|changes|change|diff|implementation|work|branch|files?)\b"
    r"|review\s+(this|it)\b"
    r"(?!\s+(doc|docs|documentation|readme|spec|plan|text|article|email|message)))",
    re.IGNORECASE,
)

INSTRUCTION = (
    "The user asked for a code review. First invoke the skill "
    "cityoffer-review:review (the team's review standard, "
    "ai-agent-plugins/claude/cityoffer-review-skill) and follow it in full: "
    "intent and scope first, passes, severity "
    "Blocker/Major/Minor, evidence gate, report format. The project's own "
    "CLAUDE.md/AGENTS.md rules apply on top of it and win where more specific.\n"
    "Then run BOTH passes as input to that review, in this order, and do not "
    "substitute one for the other:\n"
    "  1. /code-review  — correctness, reuse, efficiency.\n"
    "  2. ponytail-review — over-engineering: what to delete, speculative "
    "abstraction, reinvented stdlib.\n"
    "Grade every finding from both passes and your own reading by "
    "the skill's section 4, drop what fails the evidence gate (section 5), "
    "and report in the format of section 8. If a pass returns nothing, say so "
    "explicitly rather than omitting it."
)


def main():
    try:
        data = json.load(sys.stdin)
    except Exception:
        return 0
    if REVIEW_REQUEST.search(data.get("prompt") or ""):
        print(INSTRUCTION)
    return 0


sys.exit(main())

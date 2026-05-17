# Workflow Automation in Production

The first version of every workflow works. The tenth is where things break.

Credentials get hardcoded. Error handling gets skipped because the happy path works. Logging disappears because it was never added in the first place. At five workflows, that's manageable. At thirty-three, it's a reliability problem.

Before building more, I built the audit framework.

Sixty points, two phases, thirteen categories. Phase 1 runs on raw workflow JSON before any execution — no triggering required. Phase 2 verifies runtime behavior: last ten executions checked, database writes confirmed, webhook callable. A workflow that silently completes but writes nothing to the database passes Phase 1. It fails Phase 2, Category C. That distinction matters.

Four failure patterns are documented because they happened in production. All fixed. All in the anti-patterns list now — including the one where a full API update silently strips credentials from every node with no error, no warning, no indication anything changed. The only signal was workflows stopping to authenticate. It's in the pre-update checklist permanently.

33 production workflows. The audit runs regularly on all of them.

**This is the governance standard I apply to every automation engagement.** Not because governance is interesting — because a workflow that can't be verified is a liability, not an asset.

## What's Here

- 60-point two-phase audit framework (Phase 1: static JSON; Phase 2: runtime)
- 13 audit categories with pass/fail criteria
- 4 documented failure patterns with fixes
- Anti-patterns list updated from production failures
- n8n-MCP integration for design-time validation

## Built With

n8n · n8n-MCP · Claude (Anthropic) · Supabase

## Author

Jordan Waxman — [jordanwaxman.com](https://jordanwaxman.com) · [LinkedIn](https://www.linkedin.com/in/waxmanjordan/)

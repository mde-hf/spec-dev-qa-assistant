---
name: /plugin-usage
argument-hint: 'PLUGIN_NAME [--daily|--weekly|--monthly]'
description: Track test files created by Claude plugins across organization via GitHub
mode: single-agent
---

# Plugin Usage Tracker - Test File Creation

## Purpose
Track **how many TEST FILES** were created by the `/generate-tests` plugin from [claude-plugins-marketplace](https://github.com/hellofresh/claude-plugins-marketplace) across your organization.

**Tracks TEST FILE OUTPUT** (150 test files created), **NOT command invocations** (768 times run).

**Example**: `/plugin-usage generate-tests` shows:
- How many developers created test files with Claude
- Who specifically (GitHub usernames: alice, bob, carol)
- How many test files were created (e.g., 189 files)
- Which repositories had tests added
- Trends over time

## Usage

```bash
/plugin-usage PLUGIN_NAME
/plugin-usage generate-tests
/plugin-usage create-spec --weekly
/plugin-usage implement-spec --monthly
```

## Overview

This command answers **organization-wide questions about TEST FILES CREATED**:
- ❓ **How many TEST FILES** were created with Claude this week/month?
- ❓ **Who specifically** created them? (GitHub users: alice, bob, carol)
- ❓ **How many files** vs how many times command was run?
- ❓ **Which repositories** had Claude-generated tests added?
- ❓ **Is test creation growing** across teams?
- ❓ **Total unique developers** and total test files created?

**Key Tracking Method:**
- ✅ Scans GitHub for merged PRs with test files
- ✅ Counts actual FILES created (e.g., 189 test files)
- ✅ Identifies Claude-generated via markers in commits
- ❌ NOT counting command invocations (e.g., 768 runs)
- ❌ NOT local-only data

## Workflow

### PHASE 1: Parse Command

User says:
- `/plugin-usage generate-tests`
- `/plugin-usage generate-tests --daily`
- `/plugin-usage generate-tests --weekly`
- `/plugin-usage generate-tests --monthly`

Extract:
- Plugin name: `generate-tests`
- Period: `daily` (default) / `weekly` / `monthly`

### PHASE 2: Check Setup

**IMPORTANT**: Before first use, verify organization-wide tracking is configured:

```bash
# Check if shared storage is accessible
ls /shared/claude-sessions/

# Or check environment variable
echo $CLAUDE_SHARED_SESSIONS
```

If NOT configured, see `ORG-SETUP.md` for setup instructions.

### PHASE 3: Run Analysis

Execute the org-wide tracking script:

```bash
bash ~/.claude/commands/plugin-usage/scripts/track-users-org.sh \
  PLUGIN_NAME \
  PERIOD \
  DATA_SOURCE
```

The script will:
1. Detect shared session storage (or warn if local-only)
2. Scan all teammates' session files
3. Extract user identities (email/name from git config)
4. Count unique PEOPLE (not projects) per day/week/month
5. Generate report with real user details

### PHASE 4: Display Results

Show the output in a formatted way with **REAL USER NAMES**.

**Example output for daily (Organization-Wide):**

```
👥 Tracking Plugin Usage Across Organization: generate-tests
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Period: daily

📂 Data source: /shared/claude-sessions
🔍 Scanning session files...
✅ Scanned 24 user directories
✅ Found 12 users who used generate-tests

📅 Daily User Count & Usage:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  2026-04-30:  1 users,   2 uses
    👤 Users: alice@hellofresh.com
  2026-05-13:  1 users,   1 uses
    👤 Users: bob@hellofresh.com
  2026-05-20:  3 users,   8 uses
    👤 Users: alice@hellofresh.com, bob@hellofresh.com, carol@hellofresh.com
  2026-05-21:  4 users,  12 uses
    👤 Users: alice@hellofresh.com, bob@hellofresh.com, dave@hellofresh.com, eve@hellofresh.com
  2026-05-22:  3 users,   7 uses
    👤 Users: bob@hellofresh.com, carol@hellofresh.com, dave@hellofresh.com
  2026-05-23:  2 users,   4 uses
    👤 Users: alice@hellofresh.com, eve@hellofresh.com
  2026-05-28:  5 users,  15 uses
    👤 Users: alice@hellofresh.com, bob@hellofresh.com, carol@hellofresh.com, dave@hellofresh.com, frank@hellofresh.com
  2026-05-29:  6 users,  18 uses
    👤 Users: alice@hellofresh.com, bob@hellofresh.com, carol@hellofresh.com, dave@hellofresh.com, eve@hellofresh.com, grace@hellofresh.com
  2026-05-30:  4 users,  10 uses
    👤 Users: bob@hellofresh.com, dave@hellofresh.com, frank@hellofresh.com, grace@hellofresh.com
  2026-06-01:  3 users,   6 uses
    👤 Users: alice@hellofresh.com, carol@hellofresh.com, eve@hellofresh.com
  2026-06-02:  8 users,  25 uses
    👤 Users: alice@hellofresh.com, bob@hellofresh.com, carol@hellofresh.com, dave@hellofresh.com, eve@hellofresh.com, frank@hellofresh.com, grace@hellofresh.com, henry@hellofresh.com

📊 Summary:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Total unique users: 12
  Total uses: 108
  Date range: 2026-04-30 to 2026-06-02
  Active days: 11

✅ Done!
```

**Example output for weekly:**

```
📅 Weekly User Count & Usage:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Week 2026-04-W5:  1 users,   2 uses
    👤 Users: user-alice
  Week 2026-05-W2:  1 users,   1 uses
    👤 Users: user-bob
  Week 2026-05-W3:  5 users,  22 uses
    👤 Users: user-alice, user-bob, user-carol, user-dave, user-eve
  Week 2026-05-W4:  7 users,  35 uses
    👤 Users: user-alice, user-bob, user-carol, user-dave, user-eve, user-frank, user-grace
  Week 2026-05-W5:  9 users,  28 uses
    👤 Users: user-alice, user-bob, user-carol, user-dave, user-eve, user-frank, user-grace, user-henry, user-ivan
  Week 2026-06-W1: 10 users,  20 uses
    👤 Users: user-alice, user-bob, user-carol, user-dave, user-eve, user-frank, user-grace, user-henry, user-ivan, user-jane

📊 Summary:
  Total unique users: 12
  Total uses: 108
  Growth: Week 1 → Week 6: +900%
```

**Example output for monthly:**

```
📅 Monthly User Count & Usage:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  2026-04:  1 users,   2 uses
    👤 Users: user-alice
  2026-05: 10 users,  86 uses
    👤 Users: user-alice, user-bob, user-carol, user-dave, user-eve, user-frank, user-grace, user-henry, user-ivan, user-jane
  2026-06: 12 users,  20 uses
    👤 Users: user-alice, user-bob, user-carol, user-dave, user-eve, user-frank, user-grace, user-henry, user-ivan, user-jane, user-kevin, user-lisa

📊 Summary:
  Total unique users: 12
  Total uses: 108
  Growth: +1100% in 2 months
```

### PHASE 4: Offer Next Actions

Use `AskUserQuestion`:

```json
{
  "questions": [{
    "question": "What would you like to do next?",
    "header": "Next Action",
    "multiSelect": false,
    "options": [
      {
        "label": "Change time period",
        "description": "View daily/weekly/monthly breakdown"
      },
      {
        "label": "Analyze another plugin",
        "description": "Check usage for different plugin"
      },
      {
        "label": "Done",
        "description": "Exit"
      }
    ]
  }]
}
```

## Key Metrics Explained

### Unique Users Per Day
**What it means**: How many DIFFERENT people used the plugin on that specific day

**Example**:
- June 1: 3 users (Alice, Bob, Carol)
- June 2: 8 users (Alice, Bob, Carol, Dave, Eve, Frank, Grace, Henry)

**Note**: Same person using it 10 times = still counts as 1 user

### Usage Count Per Day
**What it means**: Total number of times the plugin was used on that day

**Example**:
- June 1: 3 users, 15 uses (3 people used it 15 times total)
  - Alice: 10 times, Bob: 3 times, Carol: 2 times = 15 uses

### Total Unique Users
**What it means**: Total number of DIFFERENT people who have ever used the plugin

### Total Uses
**What it means**: Total number of times the plugin was used across all time

**Example**: If 12 different people used it across all time = 12 unique users

### Active Days
**What it means**: Number of days where at least 1 person used the plugin

### Growth Rate
**What it means**: Change in user count between periods

**Example**: Week 1 (1 user) → Week 6 (10 users) = +900% growth

## Where Data Comes From

### Organization Setup (Ideal)

All team members' Claude Code sessions are in:
```
/shared/claude-sessions/
├── user-alice/.claude/projects/
├── user-bob/.claude/projects/
├── user-carol/.claude/projects/
└── ...
```

When someone runs `/generate-tests`, it's logged in their session file.

### Fallback (Current)

Without shared sessions, the command scans:
- Your local sessions: `~/.claude/projects/`
- Shows your usage only

**To enable org-wide tracking:**
1. Set up shared session storage
2. Configure Claude Code to write sessions there
3. Or use the export/aggregate system

## Setting Up Org-Wide Tracking

### Option 1: Shared NFS Mount

```bash
# On each developer machine
# Configure Claude Code to write sessions to shared location
~/.claude/config.json:
{
  "sessionsPath": "/shared/claude-sessions/$USER"
}
```

### Option 2: Session Sync Script

```bash
# Each developer runs periodically
rsync -av ~/.claude/projects/ /shared/claude-sessions/$USER/
```

### Option 3: Export/Aggregate System

Use the existing `/analytics-export` system:
1. Users export: `/analytics-export`
2. Admin aggregates: `/analytics-aggregate`
3. This command reads from aggregated data

## Examples

### Check Today's Usage
```bash
/plugin-usage generate-tests --daily
```

Shows who used it each day

### Check Weekly Trends
```bash
/plugin-usage generate-tests --weekly
```

Shows users per week (great for tracking adoption)

### Check Monthly Overview
```bash
/plugin-usage generate-tests --monthly
```

Shows high-level monthly adoption

### Compare Two Plugins
```bash
/plugin-usage generate-tests
/plugin-usage create-spec
```

Compare adoption rates

## Troubleshooting

### "No usage data found"

**Causes**:
- Plugin hasn't been used
- Plugin name incorrect
- Sessions not in expected location

**Solutions**:
- Check plugin name spelling
- Verify sessions directory
- Run `/analytics-export --setup` first

### "Only seeing my own data"

**Cause**: Shared sessions not configured

**Solution**: Set up org-wide session sharing (see above)

### "Count seems low"

**Cause**: Only counts sessions where plugin actually ran

**Solution**: This is correct - shows real usage, not intentions

## Insights from Data

### Growing Adoption
```
Week 1: 2 users
Week 2: 4 users
Week 3: 8 users
Week 4: 15 users
```
✅ Plugin gaining traction!

### Stagnant Adoption
```
Week 1: 3 users
Week 2: 3 users
Week 3: 4 users
Week 4: 3 users
```
⚠️  Need training or promotion

### One-Time Spike
```
Day 1: 15 users (demo day)
Day 2: 2 users
Day 3: 1 user
```
⚠️  Initial interest but no retention

### Steady Usage
```
Every day: 5-7 users consistently
```
✅ Core user base established

## Integration with Other Commands

### Full Workflow

1. **Track usage**: `/plugin-usage generate-tests`
2. **Compare plugins**: `/plugin-usage create-spec`
3. **Identify adoption gaps**: See which teams haven't tried it
4. **Target training**: Focus on low-adoption squads

## Benefits

### For Product Owners
- 📊 **Adoption metrics** - Track plugin usage across teams
- 📈 **Growth trends** - See week-over-week growth
- 👥 **User identification** - Know exactly who's using what
- 🎯 **Training targets** - Identify teams needing support

### For Team Leads
- 🔍 **Team insights** - See which projects are engaged
- 🏆 **Adoption tracking** - Monitor rollout success
- 📉 **Usage patterns** - Identify heavy vs light users
- 💡 **Data-driven decisions** - Prioritize plugin improvements

### For Developers
- 🤝 **Peer learning** - See what others are using
- 🚀 **Discover tools** - Find popular plugins
- 📊 **Validate impact** - See if your plugins are used

## Notes

- Counts **unique users per period** (same person = 1 user)
- Based on actual command runs in session logs
- Requires access to users' session files
- Real-time data (no caching)
- Privacy: Shows user/project identifiers, not command details

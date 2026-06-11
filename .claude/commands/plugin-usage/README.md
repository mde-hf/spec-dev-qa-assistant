# Plugin Usage Tracker - Organization-Wide

> Track REAL TEAMMATES using plugins from claude-plugins-marketplace across HelloFresh

## 🎯 What It Does

**Plugin Usage Tracker** helps you understand plugin adoption by tracking **REAL PEOPLE**, not project folders:

- 👥 **How many TEAMMATES** used a plugin (alice@hellofresh.com, bob@hellofresh.com)
- 📊 **Who specifically** used it (real names/emails, NOT project folders)
- 🔢 **How many times** it was used across the organization
- 📅 **Daily, weekly, or monthly** breakdowns
- 📈 **Adoption trends** over time

**Key Feature**: Tracks actual people (Alice, Bob, Carol), not "-Users-sku-Desktop-project1" folders!

## ⚠️ IMPORTANT: First-Time Setup

**Before using this command**, you MUST configure organization-wide tracking:

See **[ORG-SETUP.md](./ORG-SETUP.md)** for complete setup instructions.

**Quick check**: Do you see other teammates' data?

```bash
ls /shared/claude-sessions/
# Should show: alice@hellofresh.com/, bob@hellofresh.com/, etc.
```

If not, follow the setup guide first!

## 🚀 Quick Start (After Setup)

```bash
# Daily report (default)
/plugin-usage generate-tests

# Weekly breakdown
/plugin-usage generate-tests --weekly

# Monthly overview
/plugin-usage generate-tests --monthly
```

## 📊 Example Output (Organization-Wide)

```
👥 Tracking Plugin Usage Across Organization: generate-tests
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Period: daily

📂 Data source: /shared/claude-sessions
✅ Scanned 24 user directories
✅ Found 12 users who used generate-tests

📅 Daily User Count & Usage:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  2026-06-11:  8 users,  45 uses
    👤 Users: alice@hellofresh.com, bob@hellofresh.com, carol@hellofresh.com, 
              dave@hellofresh.com, eve@hellofresh.com, frank@hellofresh.com,
              grace@hellofresh.com, henry@hellofresh.com

📊 Summary:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Total unique users: 12 real teammates ✅
  Total uses: 716
  Date range: 2026-05-13 to 2026-06-11
  Active days: 14
```

**Notice**: Real email addresses (alice@hellofresh.com), NOT project folders!

## 🎯 Key Features

### User Adoption Tracking
- ✅ Count unique users per day/week/month
- ✅ See who specifically used the plugin
- ✅ Track total usage counts
- ✅ Identify adoption patterns

### Trend Analysis
- ✅ Week-over-week growth
- ✅ Monthly adoption rates
- ✅ Active vs inactive periods
- ✅ Usage distribution

### Team Insights
- ✅ Cross-project visibility
- ✅ Heavy vs light users
- ✅ Adoption gaps
- ✅ Training opportunities

## 📋 What It Tracks

**Tracks both users AND usage:**
- ✅ How many different people used a plugin
- ✅ **Who specifically** used the plugin (shows user/project identifiers)
- ✅ How many times it was used in total
- ✅ User counts + usage counts per day/week/month

**Example:**
- Alice uses plugin 10x on Monday
- Bob uses plugin 5x on Monday
- **Report shows**: 
  ```
  Monday: 2 users, 15 uses
    👤 Users: Alice, Bob
  ```
  - Shows both count (2 people) and names (Alice, Bob)

## 📂 Data Source

Scans **shared session storage** to count REAL TEAMMATES across the organization.

### Required: Organization-Wide Setup

This command REQUIRES shared session storage to work properly:

```bash
# Shared storage structure:
/shared/claude-sessions/
├── alice@hellofresh.com/projects/    ← Alice's sessions
├── bob@hellofresh.com/projects/      ← Bob's sessions
├── carol@hellofresh.com/projects/    ← Carol's sessions
└── dave@hellofresh.com/projects/     ← Dave's sessions
```

### Setup Guide

**See [ORG-SETUP.md](./ORG-SETUP.md) for complete instructions** on:
- Shared network storage setup
- Cloud storage setup (S3, GCS)
- User sync configuration
- Privacy & security considerations

### Local-Only Fallback

If shared storage is NOT configured:
- ⚠️ Command will warn you
- ❌ Will only show YOUR usage (not useful for org tracking)
- ✅ Pushes you to set up proper org-wide tracking

## 💡 Use Cases

### Product Owners
- Track plugin rollout success
- Measure adoption rates
- Identify training needs
- Justify plugin investments

### Team Leads
- Monitor team engagement
- Compare squad adoption
- Find champions and laggards
- Plan training sessions

### Developers
- Discover popular tools
- Learn from peers
- Validate plugin impact
- Share success stories

## 📊 Metrics Explained

### Unique Users
How many **different people** used the plugin in the time period.
- Same person using it 10 times = 1 user

### Usage Count
How many **times** the plugin was used in total.
- 3 users making 15 uses = high engagement

### Growth Rate
Change in user count between periods.
- Week 1 (2 users) → Week 4 (10 users) = +400%

### Active Days
Number of days with at least 1 user.
- 14 active days in 30 days = 47% activity rate

## 🔍 Insights from Data

### 📈 Growing Adoption
```
Week 1: 2 users
Week 2: 4 users
Week 3: 8 users
Week 4: 15 users
```
✅ Plugin gaining traction! Keep promoting.

### 📉 Stagnant Adoption
```
Week 1: 3 users
Week 2: 3 users
Week 3: 4 users
Week 4: 3 users
```
⚠️ Need training, demos, or better docs.

### 🎯 One-Time Spike
```
Day 1: 15 users (demo day)
Day 2: 2 users
Day 3: 1 user
```
⚠️ Initial interest but poor retention. Why?

### ✅ Steady Usage
```
Every day: 5-7 users consistently
```
✅ Core user base established. Plugin is valuable.

## 🛠️ Troubleshooting

### "No usage data found"

**Causes:**
- Plugin hasn't been used
- Plugin name spelled incorrectly
- Sessions not in expected location

**Solutions:**
- Verify plugin name: `/plugin-usage <exact-name>`
- Check sessions: `ls ~/.claude/projects/`
- Try different plugin: `/plugin-usage verify-ac`

### "Only seeing my own data"

**Cause:** Shared sessions not configured

**Solution:** Set up org-wide tracking (see Data Source section)

### "Count seems low"

**Cause:** Only counts actual plugin executions

**Solution:** This is correct - shows real usage, not install counts

## 🎯 Best Practices

### Weekly Reviews
```bash
/plugin-usage generate-tests --weekly
```
Track week-over-week growth and identify trends.

### Compare Plugins
```bash
/plugin-usage generate-tests
/plugin-usage create-spec
/plugin-usage verify-ac
```
See which plugins are most valuable to teams.

### Identify Champions
Look for heavy users and ask them to:
- Share tips with others
- Create tutorials
- Mentor new users

### Target Training
Find teams with low adoption and:
- Schedule demos
- Share success stories
- Offer 1-on-1 support

## 📦 Installation

Already included if you have spec-dev-qa-assistant installed!

```bash
cd ~/your-project
cp -r ~/spec-dev-qa-assistant/.claude .
```

Restart Claude Code and you're ready to go.

## 🔗 Integration

Works alongside other spec-dev-qa-assistant commands:
- `/generate-e2e-tests` - Track test generation adoption
- `/verify-ac` - Monitor AC verification usage
- `/create-spec` - See specification workflow adoption
- `/dev-risk-analysis` - Combine with developer metrics

## 📚 Related Commands

- `/ac-quality-trends` - Track quality metrics over time
- `/dev-risk-analysis` - Analyze developer risk scores
- `/setup-qa-assistant` - Configure dependencies

## 💡 Tips

1. **Run weekly** - Track trends consistently
2. **Share reports** - Celebrate adoption wins
3. **Identify gaps** - Find teams needing help
4. **Compare plugins** - Focus on high-impact tools
5. **Set goals** - "10 users by end of sprint"

## 🎉 Success Stories

> "We went from 2 to 15 weekly users in one month by tracking adoption and running targeted demos for low-usage teams."
> — Product Owner

> "Seeing who else was using the plugin helped us find best practices and share tips across squads."
> — Developer

> "The weekly reports helped us justify investing more time in plugin development."
> — Engineering Manager

---

**Questions?** Check the main command file or ask in your team chat!

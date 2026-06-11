# Organization-Wide Plugin Usage Tracking Setup

> How to track REAL USERS (teammates) across your organization

## 🎯 Goal

Track which **actual people** (Alice, Bob, Carol, etc.) are using plugins from the [claude-plugins-marketplace](https://github.com/hellofresh/claude-plugins-marketplace) repo across your entire organization.

**NOT tracking**: Project folders, local usage, or single-user metrics
**TRACKING**: Real teammates, org-wide adoption, cross-team usage

---

## 📋 Prerequisites

- HelloFresh organization access
- Shared network storage or cloud storage setup
- Permission to access teammates' anonymized session data
- Git configured with user.name and user.email

---

## 🏗️ Setup Options

### Option 1: Shared Network Storage (Recommended)

**Best for**: Organizations with shared file servers

#### Step 1: Create Shared Directory

```bash
# On shared file server (requires admin access)
sudo mkdir -p /shared/claude-sessions
sudo chmod 755 /shared/claude-sessions
```

#### Step 2: Each Developer Configures Sync

Each team member runs:

```bash
# Create sync script
cat > ~/.claude/sync-sessions.sh << 'EOF'
#!/bin/bash
# Sync my Claude sessions to shared storage
USER_ID=$(git config user.email)
DEST_DIR="/shared/claude-sessions/$USER_ID"

mkdir -p "$DEST_DIR"
rsync -av --delete \
  ~/.claude/projects/ \
  "$DEST_DIR/projects/"
EOF

chmod +x ~/.claude/sync-sessions.sh

# Add to cron (runs every hour)
crontab -e
# Add line:
0 * * * * ~/.claude/sync-sessions.sh
```

#### Step 3: Verify Setup

```bash
ls /shared/claude-sessions/
# Should show:
# alice@hellofresh.com/
# bob@hellofresh.com/
# carol@hellofresh.com/
```

---

### Option 2: Cloud Storage (S3, GCS, Azure)

**Best for**: Remote/distributed teams, cloud-native organizations

#### Step 1: Create Cloud Bucket

```bash
# AWS S3 example
aws s3 mb s3://hellofresh-claude-analytics
aws s3api put-bucket-policy --bucket hellofresh-claude-analytics \
  --policy file://bucket-policy.json
```

#### Step 2: Each Developer Syncs to Cloud

```bash
# Install AWS CLI
brew install awscli

# Configure credentials
aws configure

# Create sync script
cat > ~/.claude/sync-to-cloud.sh << 'EOF'
#!/bin/bash
USER_ID=$(git config user.email)
aws s3 sync ~/.claude/projects/ \
  s3://hellofresh-claude-analytics/$USER_ID/projects/ \
  --exclude "*.log" --exclude "*.tmp"
EOF

chmod +x ~/.claude/sync-to-cloud.sh

# Run periodically
crontab -e
# Add:
0 */2 * * * ~/.claude/sync-to-cloud.sh
```

#### Step 3: Mount Cloud Storage Locally

```bash
# Install s3fs
brew install s3fs-fuse

# Mount bucket
mkdir -p /mnt/claude-analytics
s3fs hellofresh-claude-analytics /mnt/claude-analytics \
  -o iam_role=auto -o allow_other
```

---

### Option 3: Aggregated Analytics Platform

**Best for**: Enterprises with existing analytics infrastructure

#### Step 1: Export Individual Sessions

Each developer runs:

```bash
/plugin-usage-export --output ~/analytics-export.json
```

#### Step 2: Admin Aggregates Data

Admin collects exports:

```bash
# Collect from all developers
scp alice@laptop:~/analytics-export.json /tmp/alice.json
scp bob@laptop:~/analytics-export.json /tmp/bob.json

# Aggregate
/plugin-usage-aggregate \
  --input /tmp/*.json \
  --output /shared/analytics/aggregated.json
```

#### Step 3: Query Aggregated Data

```bash
/plugin-usage generate-tests --source aggregated
```

---

## 🔧 Configuration

### Environment Variables

```bash
# Set shared sessions location
export CLAUDE_SHARED_SESSIONS="/shared/claude-sessions"

# Or cloud storage
export CLAUDE_SHARED_SESSIONS="/mnt/claude-analytics"

# Add to ~/.zshrc or ~/.bashrc
echo 'export CLAUDE_SHARED_SESSIONS="/shared/claude-sessions"' >> ~/.zshrc
```

### User Identity Configuration

The command identifies users in this priority order:

1. **Git email** (recommended): `git config user.email`
2. **Git name**: `git config user.name`
3. **Directory name**: `/shared/claude-sessions/alice/`
4. **Fallback**: Hostname or username

**Ensure all developers have git configured:**

```bash
git config --global user.name "Alice Smith"
git config --global user.email "alice@hellofresh.com"
```

---

## 🧪 Testing Setup

### Test 1: Verify Shared Storage Access

```bash
# Can you see other users' directories?
ls -la /shared/claude-sessions/

# Expected output:
drwxr-xr-x  alice@hellofresh.com
drwxr-xr-x  bob@hellofresh.com
drwxr-xr-x  carol@hellofresh.com
```

### Test 2: Run Plugin Usage Command

```bash
/plugin-usage generate-tests --daily

# Expected output:
📂 Data source: /shared/claude-sessions
✅ Scanned 15 user directories
✅ Found 8 users who used generate-tests

📅 Daily User Count & Usage:
  2026-06-10:  5 users,  23 uses
    👤 Users: alice@hellofresh.com, bob@hellofresh.com, carol@hellofresh.com, ...
```

### Test 3: Verify Real User Names

Check that you see **real people**, not project folders:

```bash
# Good (real users):
👤 Users: alice@hellofresh.com, bob@hellofresh.com

# Bad (project folders):
👤 Users: -Users-alice-Desktop-project1, -Users-bob-Desktop-project2
```

---

## 📊 Usage After Setup

Once configured, use the command org-wide:

```bash
# Track any marketplace plugin
/plugin-usage generate-tests
/plugin-usage create-spec
/plugin-usage verify-ac

# Different time periods
/plugin-usage generate-tests --daily
/plugin-usage generate-tests --weekly
/plugin-usage generate-tests --monthly

# Specify data source manually
/plugin-usage generate-tests --daily /shared/claude-sessions
```

---

## 🔒 Privacy & Security

### Data Minimization

The command only extracts:
- ✅ Plugin name mentions
- ✅ Timestamps (when plugin was used)
- ✅ User identifier (email/name)

**NOT extracted**:
- ❌ Conversation content
- ❌ Code snippets
- ❌ File contents
- ❌ Personal data beyond identifier

### Access Control

```bash
# Shared storage should be read-only for tracking
chmod 755 /shared/claude-sessions              # Directory: readable by all
chmod 644 /shared/claude-sessions/*/*/*.jsonl  # Files: read-only
```

### GDPR Compliance

- Users should be informed about usage tracking
- Data should be anonymized if required
- Provide opt-out mechanism if needed
- Set retention policy (e.g., 90 days)

Example opt-out:

```bash
# User can opt out by excluding their data
touch ~/.claude/DO_NOT_TRACK

# Sync script respects this flag
if [ ! -f ~/.claude/DO_NOT_TRACK ]; then
  rsync -av ~/.claude/projects/ /shared/claude-sessions/$USER_ID/
fi
```

---

## 🐛 Troubleshooting

### Issue: "Only seeing my own data"

**Cause**: Shared storage not configured

**Solution**:
```bash
# Check environment variable
echo $CLAUDE_SHARED_SESSIONS

# Verify shared directory exists
ls -la /shared/claude-sessions/

# Set correct path
export CLAUDE_SHARED_SESSIONS="/shared/claude-sessions"
```

### Issue: "Seeing project names instead of user names"

**Cause**: User identity extraction failed

**Solution**:
```bash
# Ensure git is configured
git config --global user.email "your-email@hellofresh.com"
git config --global user.name "Your Name"

# Or create .user-identity file
echo "alice@hellofresh.com" > ~/.claude/.user-identity
```

### Issue: "No usage data found"

**Cause**: Sessions haven't synced yet

**Solution**:
```bash
# Manually trigger sync
~/.claude/sync-sessions.sh

# Verify files exist in shared storage
ls /shared/claude-sessions/$(git config user.email)/projects/
```

### Issue: "Permission denied accessing shared storage"

**Cause**: Incorrect permissions

**Solution**:
```bash
# Admin needs to fix permissions
sudo chmod -R 755 /shared/claude-sessions
sudo chown -R shared-group:shared-group /shared/claude-sessions
```

---

## 📈 Expected Results

After setup, you should see:

```
👥 Tracking Plugin Usage Across Organization: generate-tests
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Period: weekly

📂 Data source: /shared/claude-sessions
✅ Scanned 24 user directories
✅ Found 12 users who used generate-tests

📅 Weekly User Count & Usage:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Week 2026-06-W1: 12 users, 145 uses
    👤 Users: alice@hellofresh.com, bob@hellofresh.com, carol@hellofresh.com,
              dave@hellofresh.com, eve@hellofresh.com, frank@hellofresh.com,
              grace@hellofresh.com, henry@hellofresh.com, ivan@hellofresh.com,
              jane@hellofresh.com, kevin@hellofresh.com, lisa@hellofresh.com

📊 Summary:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Total unique users: 12 real people ✅
  Total uses: 145
  Date range: 2026-06-03 to 2026-06-10
  Active days: 5
```

**Key indicator of success**: You see **email addresses or real names**, not project folder paths!

---

## 🎯 Next Steps

1. ✅ Choose setup option (Shared Storage recommended)
2. ✅ Configure sync for all developers
3. ✅ Set environment variables
4. ✅ Test with a known plugin
5. ✅ Verify real user names appear
6. ✅ Set up periodic tracking (weekly reports)

**Questions?** Contact your DevOps team or check internal HelloFresh docs.

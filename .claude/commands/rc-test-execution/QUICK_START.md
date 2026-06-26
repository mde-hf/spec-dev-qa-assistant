# Quick Start Guide

## For First-Time Users

### 1. Install jq (one-time setup)
```bash
brew install jq
```

### 2. Set up JIRA credentials (one-time setup)
```bash
# Create API token at: https://id.atlassian.com/manage-profile/security/api-tokens

# Add to shell profile
echo 'export JIRA_EMAIL="your.name@hellofresh.com"' >> ~/.zshrc
echo 'export JIRA_API_TOKEN="your-token-here"' >> ~/.zshrc
source ~/.zshrc
```

### 3. Run the script
```bash
cd /Users/sku/Desktop/RC_Test
./create_rc_execution.sh
```

### 4. Answer prompts
```
Squad name: Recipe Engagement
Platform: iOS
Build number: 23.20
Proceed? yes
```

### 5. Link tests manually
1. Open the URL provided
2. Click "Add Tests" in Xray
3. Navigate to folder shown in ticket
4. Select all tests
5. Click "Add"

## Via Claude Code

```bash
/create-rc-execution
```

## Common Squads

- Cart
- Act  
- Inspire
- Recipe Engagement
- Client Platform
- Consumer Acceleration
- Share Squad
- Missions
- Rewards
- Customer Profile
- Menu Discovery

## Troubleshooting

**"jq not found"**  
→ `brew install jq`

**"Authentication failed"**  
→ Check token at https://id.atlassian.com/manage-profile/security/api-tokens

**"No access to WACQA"**  
→ Request access from QA team lead

## Example Output

```
✅ SUCCESS

  Test Execution: WACQA-633
  URL: https://hellofresh.atlassian.net/browse/WACQA-633
```

## Need Help?

See README.md for full documentation.

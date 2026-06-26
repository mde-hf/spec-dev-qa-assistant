# RC Test Execution Automation

> Automate RC (Release Candidate) Test Execution creation and cloning with automatic Xray test linking for weekly mobile testing cycles.

[![Version](https://img.shields.io/badge/version-2.0.0-blue.svg)](https://github.com/hellofresh/claude-plugins-marketplace)
[![HelloFresh](https://img.shields.io/badge/HelloFresh-QA%20Automation-orange.svg)](https://hellofresh.com)

## Overview

This plugin provides two powerful skills to streamline weekly RC testing workflows:

- **`/create-rc-execution`** - Create new Test Executions with automatic test discovery and linking
- **`/clone-rc-execution`** - Clone existing Test Executions with all tests for the next cycle

### Key Features

✅ **Fully Automated Test Linking** - No manual test selection required  
✅ **Metadata Extraction** - Automatically parses squad, platform, and build information  
✅ **JIRA Integration** - Uses standard JIRA API v3 (no complex Xray setup needed)  
✅ **Time Saving** - ~6 minutes saved per RC test cycle  
✅ **Error Prevention** - Consistent test linking without human error  
✅ **Label Management** - Automatically copies and updates labels  

## Quick Start

See [QUICK_START.md](./QUICK_START.md) for immediate usage.

### Prerequisites

1. JIRA account with WACQA project access
2. JIRA API token
3. `jq` installed (`brew install jq`)

### Installation

```bash
claude plugins install rc-test-execution@hellofresh-claude-plugins
```

### Basic Usage

**Create:**
```bash
/create-rc-execution
```

**Clone:**
```bash
/clone-rc-execution
```

## Documentation

- [Quick Start Guide](./QUICK_START.md) - Fast reference
- [Skills Documentation](./skills/) - Detailed skill docs
- Plugin scripts: `create_rc_execution.sh`, `clone_rc_execution.sh`

## Support

- **Email:** qa-team@hellofresh.com
- **Slack:** #qa-automation

## Version

**2.0.0** - Production Ready

---

Made with ❤️ by HelloFresh QA Automation Team

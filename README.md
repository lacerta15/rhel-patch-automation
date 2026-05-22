# rhel-patch-automation
Orchestrated patching for RHEL/Rocky/CentOS with pre/post checks and rollback.

## Usage
```bash
./scripts/patch_check.sh             # List available updates
./scripts/patch_apply.sh             # Apply patches (with snapshot)
./scripts/patch_rollback.sh          # Rollback via snapshot or yum history
./scripts/patch_report.py            # Generate patching report
```

# Backups Directory

This directory stores backup copies of VSCode configurations that are automatically ignored by git.

## Directory Structure

```
backups/
├── exports/          # Exported configurations with timestamps
├── installs/         # Backups created before installation
├── originals/        # Original configurations before any changes
└── archives/         # Compressed backup archives
```

## Backup Types

- **Export Backups**: Created when exporting current configuration
- **Install Backups**: Created before installing new configuration
- **Original Backups**: Preserve original state before any modifications
- **Archive Backups**: Compressed versions for long-term storage

## Usage

The backup system is automatically used by the export and install scripts. You can also manually manage backups using:

```bash
# Create a backup
make backup

# List backups
make list-backups

# Restore from backup
make restore-backup
```

## Security Note

⚠️ **Important**: Backup files may contain sensitive information from your VSCode settings. This directory is ignored by git to prevent accidental sharing of personal configuration data.

## Cleanup

Backups are retained indefinitely by default. You can clean old backups using:

```bash
# Clean backups older than 30 days
make clean-old-backups

# Clean all backups (use with caution)
make clean-all-backups
```

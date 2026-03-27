# Port Killer

A utility to kill processes listening on specified ports. Supports single ports, multiple ports, port ranges, and combinations of all three.

## Quick Start

### For Windows Users (Recommended)

Use the batch file for the easiest experience:

```cmd
kill-ports.bat 5173
```

Or for multiple ports/ranges:

```cmd
kill-ports.bat 5173,5174,5175
kill-ports.bat 5173-5176
kill-ports.bat 5173-5176,5180-5185,5190
```

### For PowerShell Users

You can also use the PowerShell script directly:

```powershell
.\Kill-Ports.ps1 -Ports 5173
```

## Features

✅ Kill processes by single port or multiple ports
✅ Support for port ranges (e.g., 5173-5176)
✅ Combine multiple ports and ranges
✅ Handles Windows execution policy automatically
✅ User-friendly prompts before killing processes
✅ Detailed summary of actions taken

## Installation

### Windows (No Installation Needed)

The scripts work out of the box! The batch file automatically handles all security requirements.

### Optional: Add to PATH for Global Access

To run `kill-ports` from any directory:

**PowerShell (as Administrator):**

```powershell
# Set the path to your port-killer directory
$PortKillerPath = "C:\Users\YourUsername\Desktop\Projects\my-tools\port-killer"

# Add to PATH
$CurrentPath = [Environment]::GetEnvironmentVariable("Path", "User")
if ($CurrentPath -notlike "*$PortKillerPath*") {
    [Environment]::SetEnvironmentVariable("Path", "$CurrentPath;$PortKillerPath", "User")
    Write-Host "Port Killer directory added to PATH. Restart your terminal."
}
```

After adding to PATH, you can run:

```cmd
kill-ports.bat 5173
```

From any directory.

## Usage Examples

### Kill a single port

```cmd
kill-ports.bat 5173
```

### Kill multiple specific ports

```cmd
kill-ports.bat 5173,5174,5175
```

### Kill a range of ports

```cmd
kill-ports.bat 5173-5176
```

### Kill multiple ranges

```cmd
kill-ports.bat 5173-5176,5180-5185
```

## How It Works

### What the Batch File Does

1. **Locates the script** - Finds `Kill-Ports.ps1` in the same directory
2. **Unblocks the script** - Removes Windows "downloaded from internet" restrictions
3. **Sets execution policy** - Uses `-ExecutionPolicy Bypass` for this execution
4. **Executes the script** - Runs the PowerShell script with your parameters
5. **Error handling** - Reports any issues that occur

### Why You Need This

Windows PowerShell has multiple security layers:

- **Execution Policy** - Prevents scripts from running by default
- **Unblock Attribute** - Files downloaded from the internet are automatically blocked
- **User Permissions** - Some operations require proper permissions

The batch file handles all of this automatically, so you don't have to!

## Troubleshooting

### "Access Denied" Error

If you get an access denied error, the process might require administrator privileges.

**Solution:** Run the batch file as Administrator

1. Right-click `kill-ports.bat`
2. Select "Run as administrator"
3. Click "Yes" when prompted

### "Script not found" Error

Make sure you're running the batch file from the correct directory, or the script files might be missing.

**Solution:** 
- Verify `Kill-Ports.ps1` exists in the same folder as `kill-ports.bat`
- Run the batch file from its own directory

### PowerShell: "The term 'kill-ports' is not recognized"

You need to use the full path or `./kill-ports.bat` instead.

**Solutions:**
1. Use the full path: `C:\path\to\port-killer\kill-ports.bat 5173`
2. Use relative path: `.\kill-ports.bat 5173`
3. Add the directory to PATH (see Installation section above)

### Port Already in Use After Killing

Sometimes a port might not free up immediately.

**Solutions:**
1. Wait a few seconds and try again
2. Run the command again
3. Check for child processes: `netstat -ano | findstr :5173`

## Direct PowerShell Script Usage

If you prefer to use the PowerShell script directly:

### First Time Setup

```powershell
# Unblock the script
Unblock-File -Path .\Kill-Ports.ps1

# Run the script
.\Kill-Ports.ps1 -Ports 5173
```

### Subsequent Runs

```powershell
# Just run it directly
.\Kill-Ports.ps1 -Ports 5173
```

## Common Use Cases

### Kill development server on port 3000

```cmd
kill-ports.bat 3000
```

### Kill multiple dev servers

```cmd
kill-ports.bat 3000,5173,8080
```

### Clean up all ports in a range

```cmd
kill-ports.bat 5000-5100
```

## Security Notes

✅ **Safe** - The batch file only:
- Unblocks the PowerShell script file
- Uses `-ExecutionPolicy Bypass` for this execution only
- Does NOT change system-wide execution policy
- Does NOT modify system files
- Only kills processes YOU specify

⚠️ **Permission Note** - Killing processes may require administrator rights depending on who owns the process.

## Files Included

- `kill-ports.bat` - Batch file wrapper (handles security setup)
- `Kill-Ports.ps1` - PowerShell script (does the actual work)
- `README.md` - This file

## Support

If you encounter issues:

1. Check the Troubleshooting section above
2. Ensure you have administrator rights if needed
3. Verify the port number is correct
4. Check that the files haven't been moved or deleted

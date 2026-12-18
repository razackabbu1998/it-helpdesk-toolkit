# IT Helpdesk Toolkit

Small, read-only scripts and checklists for everyday IT helpdesk work on Windows and Linux. They collect the information a support ticket needs and walk through common problems step by step.

None of the scripts change settings, delete files or install anything. They only read and report.

## What's inside

| File | What it does |
| --- | --- |
| `windows/Get-SystemReport.ps1` | Health report for one PC: model, serial number, Windows version, uptime, memory, disk space, IP addresses and recent errors. Warns about low disk space and long uptime. |
| `windows/Test-NetworkHealth.ps1` | Five-step network check (adapter, IP address, gateway, DNS, website) for "no internet" tickets. The first failed step shows where the problem is. |
| `windows/Get-LabInventory.ps1` | Hardware inventory of many PCs from a list of names into one CSV file, marking offline PCs. Built with computer-lab audits in mind. |
| `linux/system-check.sh` | Health report for a Linux machine: OS, uptime, load, memory, disk space, top processes, addresses and failed services. |
| `linux/net-check.sh` | Step-by-step network check for Linux, from IP address to HTTPS. |
| `docs/troubleshooting-checklist.md` | First steps for no internet, slow PC, printer, account lockout and Outlook problems. |
| `docs/ticket-template.md` | A simple template for writing up a ticket. |

## How to use

### Windows (PowerShell 5.1 or later)

```powershell
# Allow local scripts for this window only
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass

.\windows\Get-SystemReport.ps1 -OutFile "$env:USERPROFILE\Desktop\report.txt"
.\windows\Test-NetworkHealth.ps1
.\windows\Get-LabInventory.ps1 -ComputerList .\lab-pcs.txt -OutFile .\inventory.csv
```

`Get-LabInventory.ps1` needs admin rights on the target PCs and remote management (WinRM) turned on.

### Linux

```bash
chmod +x linux/*.sh
./linux/system-check.sh > report.txt
./linux/net-check.sh
```

## Licence

MIT. See [LICENSE](LICENSE).

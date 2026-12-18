# Helpdesk troubleshooting checklist

First questions for every ticket:

1. What exactly happens, and what did you expect to happen?
2. When did it start, and did anything change just before (update, new software, moved desk)?
3. Is it only you, or other people too?
4. Can you show me or send a screenshot of the error message?

## No internet

1. Run `windows\Test-NetworkHealth.ps1` (or `linux/net-check.sh`). The first failed step shows where to look.
2. Cable plugged in and link light on, or Wi-Fi turned on and connected to the right network.
3. IP address starts with 169.254: DHCP failed. Run `ipconfig /release` then `ipconfig /renew`.
4. Gateway answers but websites do not: run `ipconfig /flushdns` and check the DNS server setting.
5. Other PCs on the same switch also fail: it is the network, not the PC. Escalate to the network team.

## PC is slow

1. Run `windows\Get-SystemReport.ps1` and check uptime, free memory and free disk space.
2. Not restarted for weeks: restart it.
3. Disk under 10% free: empty Downloads and the Recycle Bin, and run Disk Cleanup.
4. Open Task Manager and sort by CPU and Memory to find the program using the most.
5. Check for pending Windows updates.

## Printer does not print

1. Printer is on, has paper and shows no error on its screen.
2. Correct printer is selected and it is not set to "Use printer offline".
3. Clear the queue: open the print queue, cancel all documents, restart the "Print Spooler" service.
4. Print a test page from the printer itself to tell a printer fault from a PC fault.

## Cannot sign in or account locked

1. Check Caps Lock and the keyboard language.
2. Confirm the user's identity following company policy before any reset.
3. Unlock the account or reset the password in the admin tool, and ask the user to set a new one at next sign-in.
4. Repeated lockouts: look for an old password saved on a phone or mapped drive.

## Email (Outlook) problems

1. Check webmail. If webmail works, the problem is on the PC.
2. Outlook says disconnected: check the internet connection, then restart Outlook.
3. Mailbox full: archive or delete large old emails.
4. Outlook crashes on start: start it in safe mode with `outlook.exe /safe` and disable add-ins.

## Before closing a ticket

- Confirm with the user that the problem is solved.
- Write down the cause and the fix in the ticket so the next person can solve it faster.

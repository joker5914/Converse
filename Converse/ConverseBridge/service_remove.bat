@echo off
nssm stop ConverseBridge
nssm remove ConverseBridge confirm
echo Service removed.
pause

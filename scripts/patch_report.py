#!/usr/bin/env python3
"""Generate patch compliance report from yum/dnf history."""
import subprocess, json, re, os
from datetime import datetime

def get_history():
    try:
        out = subprocess.check_output(['yum','history','list'], text=True, stderr=subprocess.DEVNULL)
    except:
        try: out = subprocess.check_output(['dnf','history','list'], text=True, stderr=subprocess.DEVNULL)
        except: return []
    entries = []
    for line in out.splitlines():
        m = re.match(r'\s*(\d+)\s+\S.*?(\d{4}-\d{2}-\d{2})\s+.*?(Update|Install|Erase)', line)
        if m: entries.append({'id':m.group(1),'date':m.group(2),'action':m.group(3)})
    return entries

def main():
    host = os.uname().nodename
    history = get_history()
    print(f"\n=== Patch Report — {host} — {datetime.now():%Y-%m-%d} ===")
    print(f"{'ID':<6} {'Date':<12} {'Action'}")
    print("-"*35)
    for e in history[:20]:
        print(f"  {e['id']:<4} {e['date']:<12} {e['action']}")
    print(f"\nTotal transactions shown: {len(history)}")
    updates = [e for e in history if e['action']=='Update']
    print(f"Updates applied: {len(updates)}")

if __name__ == '__main__': main()

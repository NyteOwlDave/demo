
# list-ssids.py
# Eero Optimum : 173.217.77.46

import subprocess

def list_ssids():
    # -t: terse (machine-readable, colon-separated)
    # -f SSID: only output the SSID field
    # --rescan yes: force a fresh scan of nearby networks
    cmd = ["nmcli", "-t", "-f", "SSID", "dev", "wifi", "list", "--rescan", "yes"]
    
    result = subprocess.run(cmd, capture_output=True, text=True, check=True)
    
    # Filter out empty lines (hidden networks) and deduplicate while preserving order
    ssids = []
    for line in result.stdout.splitlines():
        ssid = line.strip()
        if ssid and ssid not in ssids:
            ssids.append(ssid)
            
    return ssids

if __name__ == "__main__":
    for ssid in list_ssids():
        print(ssid)


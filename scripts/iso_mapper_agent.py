import json
import os
import subprocess
import shutil
from datetime import datetime

# Config via Environment Variables
REPO_URL = os.getenv("REPO_URL") 
GITHUB_TOKEN = os.getenv("GITHUB_TOKEN")
PROWLER_JSON_PATH = "prowler-output.json" 
DOCS_PATH = "docs/compliance/findings"
CLONE_DIR = "temp_compliance_repo"

def run_git_command(command):
    subprocess.run(command, shell=True, check=True)

def map_to_github():
    # 1. Clean up and Clone
    if os.path.exists(CLONE_DIR):
        shutil.rmtree(CLONE_DIR)
    
    auth_url = REPO_URL.replace("https://", f"https://x-access-token:{GITHUB_TOKEN}@")
    run_git_command(f"git clone {auth_url} {CLONE_DIR}")
    
    # 2. Extract Prowler Evidence (Technical Compliance Review - Control 18.2.3)
    # We use 'exec' to cat the internal file instead of 'logs' to ensure clean JSON
    print("Extracting Prowler JSON evidence...")
    cmd = "kubectl exec -n prowler-ns $(kubectl get pods -n prowler-ns -l job-name=prowler -o jsonpath='{.items[0].metadata.name}') -- cat /output/prowler-output.json"
    result = subprocess.run(cmd, shell=True, capture_output=True, text=True)
    
    if not result.stdout.strip():
        print("ERROR: No JSON data received from pod. Check if Prowler job finished.")
        return

    with open(PROWLER_JSON_PATH, 'w') as f:
        f.write(result.stdout)

    # 3. Process Findings
    os.chdir(CLONE_DIR)
    os.makedirs(DOCS_PATH, exist_ok=True)
    
    with open(f"../{PROWLER_JSON_PATH}", 'r') as f:
        data = json.load(f)

    fail_count = 0
    for finding in data:
        if finding.get('status') == 'FAIL':
            fail_count += 1
            check_id = finding.get('check_id')
            file_path = os.path.join(DOCS_PATH, f"{check_id}.md")
            with open(file_path, 'w') as f:
                f.write(f"# {check_id}\n\n**Status:** FAIL\n**Detected:** {datetime.now()}\n\nAutomated ISO Finding via Agentic AI...")

    print(f"Processed {fail_count} failures.")

    # 4. Push to GitHub (Control 12.4.1 Audit Trail)
    run_git_command("git config user.name 'ISO-Compliance-Agent'")
    run_git_command("git config user.email 'agent@iso27001-stack.local'")
    run_git_command("git add .")
    run_git_command(f"git commit -m 'Automated Compliance Update: {datetime.now().strftime('%Y-%m-%d')}'")
    run_git_command("git push origin master")

if __name__ == "__main__":
    map_to_github()
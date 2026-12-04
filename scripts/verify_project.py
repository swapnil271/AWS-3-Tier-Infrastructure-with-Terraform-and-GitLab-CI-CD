import argparse
import io
import shutil
import subprocess
import sys
import tokenize
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ENVIRONMENTS = ("dev", "staging", "prod")
MODULES = (
    "vpc",
    "security",
    "alb",
    "acm",
    "route53",
    "rds",
    "iam",
    "ec2",
    "monitoring",
)
ENV_FILES = (
    "main.tf",
    "variables.tf",
    "outputs.tf",
    "terraform.tf",
    "terraform.tfvars",
    "README.md",
)
MODULE_FILES = ("main.tf", "variables.tf", "outputs.tf", "README.md")
ROOT_FILES = (
    "README.md",
    ".gitlab-ci.yml",
    ".gitignore",
    "bootstrap/main.tf",
    "bootstrap/variables.tf",
    "bootstrap/outputs.tf",
    "bootstrap/terraform.tf",
    "bootstrap/README.md",
    "scripts/verify_project.py",
    "scripts/README.md",
    "modules/ec2/templates/user_data.sh.tftpl",
    "modules/ec2/templates/cloudwatch-agent.json.tftpl",
)
README_SECTIONS = (
    "```mermaid",
    "## Architecture",
    "## How to run",
    "## CI/CD",
    "## Disaster recovery",
    "## Cost",
    "## Interview",
)


class Report:
    def __init__(self):
        self.passed = 0
        self.failed = []

    def check(self, name, ok, detail=""):
        if ok:
            self.passed += 1
            print(f"PASS  {name}")
        else:
            self.failed.append(name)
            print(f"FAIL  {name}  {detail}".rstrip())

    def skip(self, name, reason):
        print(f"SKIP  {name}  ({reason})")


def terraform_comment_lines(text):
    found = []
    stack = ["code"]
    line = 1
    i = 0
    size = len(text)
    while i < size:
        char = text[i]
        mode = stack[-1]
        if char == "\n":
            line += 1
        if mode == "string":
            if char == "\\":
                i += 2
                continue
            if text.startswith("$${", i) or text.startswith("%%{", i):
                i += 3
                continue
            if text.startswith("${", i) or text.startswith("%{", i):
                stack.append("interp")
                i += 2
                continue
            if char == '"':
                stack.pop()
            i += 1
            continue
        if char == '"':
            stack.append("string")
            i += 1
            continue
        if mode in ("interp", "brace"):
            if char == "{":
                stack.append("brace")
            elif char == "}":
                stack.pop()
            i += 1
            continue
        if char == "#" or text.startswith("//", i) or text.startswith("/*", i):
            found.append(line)
        i += 1
    return found


def python_comment_lines(text):
    found = []
    reader = io.StringIO(text).readline
    for token in tokenize.generate_tokens(reader):
        if token.type == tokenize.COMMENT:
            found.append(token.start[0])
    return found


def check_structure(report):
    for relative in ROOT_FILES:
        report.check(f"file exists: {relative}", (ROOT / relative).is_file())
    for module in MODULES:
        for name in MODULE_FILES:
            path = ROOT / "modules" / module / name
            report.check(f"file exists: modules/{module}/{name}", path.is_file())
    for env in ENVIRONMENTS:
        for name in ENV_FILES:
            path = ROOT / "environments" / env / name
            report.check(f"file exists: environments/{env}/{name}", path.is_file())
        tests = list((ROOT / "environments" / env / "tests").glob("*.tftest.hcl"))
        report.check(f"tests present: environments/{env}/tests", len(tests) > 0)


def check_no_comments(report):
    terraform_files = sorted(ROOT.rglob("*.tf"))
    terraform_files += sorted(ROOT.rglob("*.tftest.hcl"))
    terraform_files += sorted(ROOT.rglob("*.tfvars"))
    terraform_files = [p for p in terraform_files if ".terraform" not in p.parts]
    python_files = sorted(ROOT.rglob("*.py"))
    for path in terraform_files:
        lines = terraform_comment_lines(path.read_text())
        relative = path.relative_to(ROOT)
        report.check(f"no comments: {relative}", not lines, f"lines {lines}")
    for path in python_files:
        lines = python_comment_lines(path.read_text())
        relative = path.relative_to(ROOT)
        report.check(f"no comments: {relative}", not lines, f"lines {lines}")


def check_readme(report):
    text = (ROOT / "README.md").read_text()
    for section in README_SECTIONS:
        report.check(f"root README contains: {section}", section in text)
    for module in MODULES:
        path = ROOT / "modules" / module / "README.md"
        if path.is_file():
            report.check(f"module README has flowchart: {module}", "```mermaid" in path.read_text())


def check_consistency(report):
    reference = {}
    for name in ("main.tf", "variables.tf", "outputs.tf"):
        reference[name] = (ROOT / "environments" / "dev" / name).read_text()
    for env in ("staging", "prod"):
        for name, content in reference.items():
            other = (ROOT / "environments" / env / name).read_text()
            report.check(f"environments/{env}/{name} matches dev", other == content)
    for env in ENVIRONMENTS:
        text = (ROOT / "environments" / env / "terraform.tf").read_text()
        report.check(f"state key for {env}", f'"{env}/terraform.tfstate"' in text)


def check_security_rules(report):
    rds = (ROOT / "modules" / "rds" / "main.tf").read_text()
    report.check("rds storage encrypted", "storage_encrypted                   = true" in rds)
    report.check("rds not public", "publicly_accessible                 = false" in rds)
    report.check("rds password in Secrets Manager", "manage_master_user_password         = true" in rds)
    ec2 = (ROOT / "modules" / "ec2" / "main.tf").read_text()
    report.check("ec2 root volume encrypted", "encrypted             = true" in ec2)
    report.check("ec2 IMDSv2 required", 'http_tokens                 = "required"' in ec2)
    security = (ROOT / "modules" / "security" / "main.tf").read_text()
    report.check("db ingress only from app security group", "db_from_app" in security)
    for env in ENVIRONMENTS:
        main = (ROOT / "environments" / env / "main.tf").read_text()
        report.check(f"no hardcoded password in {env}", "password" not in main.lower())


def find_tool():
    for name in ("terraform", "tofu"):
        path = shutil.which(name)
        if path:
            return path
    return None


def run(command, cwd):
    result = subprocess.run(command, cwd=cwd, capture_output=True, text=True)
    return result.returncode, (result.stdout + result.stderr).strip()


def check_tool(report, tool):
    code, output = run([tool, "fmt", "-check", "-recursive"], ROOT)
    report.check("fmt -check -recursive", code == 0, output[-300:])
    stacks = [ROOT / "bootstrap"] + [ROOT / "environments" / e for e in ENVIRONMENTS]
    for stack in stacks:
        label = stack.relative_to(ROOT)
        code, output = run([tool, "init", "-backend=false", "-input=false"], stack)
        report.check(f"init {label}", code == 0, output[-300:])
        if code != 0:
            continue
        code, output = run([tool, "validate"], stack)
        report.check(f"validate {label}", code == 0, output[-300:])
    for env in ENVIRONMENTS:
        stack = ROOT / "environments" / env
        code, output = run([tool, "test"], stack)
        report.check(f"test environments/{env}", code == 0, output[-600:])


def main():
    parser = argparse.ArgumentParser(description="Verify the Terraform DevOps project")
    parser.add_argument("--skip-tools", action="store_true", help="skip terraform or tofu checks")
    args = parser.parse_args()

    report = Report()
    check_structure(report)
    check_no_comments(report)
    check_readme(report)
    check_consistency(report)
    check_security_rules(report)

    tool = None if args.skip_tools else find_tool()
    if tool:
        check_tool(report, tool)
    elif args.skip_tools:
        report.skip("terraform checks", "--skip-tools given")
    else:
        report.skip("terraform checks", "neither terraform nor tofu found in PATH")

    print()
    print(f"passed: {report.passed}  failed: {len(report.failed)}")
    if report.failed:
        print("failed checks:")
        for name in report.failed:
            print(f"  - {name}")
        return 1
    print("ALL CHECKS PASSED")
    return 0


if __name__ == "__main__":
    sys.exit(main())

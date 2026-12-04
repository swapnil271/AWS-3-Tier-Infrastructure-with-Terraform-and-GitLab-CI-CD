# scripts

## verify_project.py

Checks the whole repository in one command.

```bash
python scripts/verify_project.py
python scripts/verify_project.py --skip-tools
```

## Flow

```mermaid
flowchart TD
    A["Start"] --> B["Required files exist"]
    B --> C["No comments in Terraform and Python files"]
    C --> D["READMEs have flowcharts and sections"]
    D --> E["dev, staging, prod code is identical"]
    E --> F["Security settings present"]
    F --> G{"terraform or tofu installed?"}
    G -->|"Yes"| H["fmt, init, validate, test"]
    G -->|"No"| I["Skip tool checks"]
    H --> J["Print result and exit code"]
    I --> J
```

Exit code is 0 when every check passes and 1 when any check fails.

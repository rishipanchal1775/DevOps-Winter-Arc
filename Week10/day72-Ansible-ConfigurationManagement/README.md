# Day 72 — Ansible & Configuration Management
## Agentless Automation, Idempotency & Playbooks

**DevOps Winter Arc | Week 10 | Day 72**

---

# 1. Introduction to Ansible

Day 72 was my first hands-on experience with Ansible. The main objective of this assignment was to understand how configuration management works and how we can automate server configuration using Ansible.

Before this practical, most of my understanding of DevOps automation was around tools such as Docker, Kubernetes, and Terraform. This lab introduced me to another important part of DevOps: **Configuration Management**.

Ansible helps DevOps engineers automate repetitive server administration tasks, such as:

- Installing software packages.
- Creating directories and files.
- Managing users and permissions.
- Configuring applications.
- Managing services.
- Deploying application configurations.
- Maintaining consistent configurations across multiple servers.

Instead of manually logging into every server and performing the same operations, we can write automation instructions once and let Ansible execute them.

## 1.1 What is Ansible?

Ansible is an open-source automation and configuration management tool.

It allows us to automate infrastructure configuration, application deployment, server administration, and repetitive IT operations.

Ansible uses simple YAML files called **Playbooks** to describe the desired configuration of a system.

For example, imagine that we have 10 Linux servers and need to:

1. Install Nginx on every server.
2. Create an application directory.
3. Configure an Nginx configuration file.
4. Start the Nginx service.
5. Ensure the service remains enabled.

Doing these tasks manually on all 10 servers would take time and could introduce human errors.

With Ansible, we can write a playbook once and execute it against all 10 servers.

Ansible performs the tasks automatically.

## 1.2 Why do we use Ansible?

The main reasons DevOps teams use Ansible are:

**1. Automation**

It automates repetitive administrative and configuration tasks.

**2. Consistency**

It helps maintain the same configuration across multiple servers.

**3. Agentless architecture**

Ansible generally does not require an Ansible agent to be installed on every Linux managed server. It commonly uses SSH for remote execution.

**4. Idempotency**

Ansible modules are designed to maintain the requested state without making unnecessary changes on repeated executions.

**5. Simplicity**

Ansible playbooks use YAML, which is relatively easy to read and understand.

**6. Application deployment**

It can automate application configuration and deployment workflows.

**7. Security**

Ansible Vault provides encryption for sensitive information such as passwords and tokens.

## 1.3 Where is Ansible used in real-world DevOps?

Examples include:

- Installing and configuring Nginx or Apache.
- Configuring Linux servers.
- Installing Docker and other dependencies.
- Deploying applications.
- Creating application configuration files.
- Managing service restarts.
- Performing OS hardening.
- Configuring multiple cloud instances.
- Automating CI/CD deployment steps.

For example, when a company launches 50 new application servers, Ansible can help configure them consistently instead of requiring an engineer to configure each server manually.

---

# 2. Understanding Configuration Management

Configuration Management is the process of maintaining systems in a desired, consistent, and predictable configuration.

Consider a company with multiple servers:

| Server | Required configuration |
|---|---|
| Server 1 | Nginx installed |
| Server 2 | Nginx installed |
| Server 3 | Nginx installed |
| Server 4 | Nginx installed |

If we configure each server manually, we may accidentally use different package versions, permissions, or configuration settings.

Configuration Management solves this problem by defining the desired configuration in code and applying it consistently.

Ansible is one of the tools used for this purpose.

## 2.1 Configuration Management vs Infrastructure Provisioning

These two concepts are related but different.

**Infrastructure Provisioning**

Infrastructure provisioning means creating infrastructure resources.

Examples:

- Creating an AWS EC2 instance.
- Creating a VPC.
- Creating subnets.
- Creating an RDS database.
- Creating security groups.

Terraform is commonly used for infrastructure provisioning.

**Configuration Management**

Configuration management means configuring the infrastructure after it exists.

Examples:

- Installing Nginx on an EC2 instance.
- Creating application directories.
- Configuring application ports.
- Managing Linux users.
- Deploying application configuration files.

Ansible is commonly used for configuration management.

## 2.2 Ansible vs Terraform vs Packer

| Tool | Primary purpose | Example |
|---|---|---|
| Terraform | Infrastructure provisioning | Create EC2, VPC, EKS, RDS |
| Ansible | Configuration management | Install packages, configure servers, deploy applications |
| Packer | Immutable machine image building | Create preconfigured AMIs and VM images |

### Terraform

Terraform creates and manages infrastructure resources.

It is declarative and maintains state using `terraform.tfstate`.

### Ansible

Ansible configures operating systems and applications.

It is agentless in common SSH-based Linux workflows and uses modules and playbooks to achieve the desired state.

### Packer

Packer builds machine images containing predefined software and configuration.

For example, Packer can create a golden AMI with required packages and security configurations already installed.

### How can all three work together?

A possible production workflow:

1. Packer builds a preconfigured machine image.
2. Terraform provisions EC2 instances using that image.
3. Ansible performs additional configuration and application deployment when required.

In modern cloud-native environments, teams may run Ansible inside Packer during image creation to produce hardened golden images rather than repeatedly modifying live production servers.

---

# 3. Understanding Ansible Architecture

Ansible follows an agentless architecture for common Linux automation.

There are two important components:

## 3.1 Control Node

The Control Node is the machine where Ansible is installed and from which we execute commands and playbooks.

In this assignment, my local machine acts as the Control Node.

We execute commands such as:

```bash
ansible --version
ansible -i inventory.ini local_servers -m ping
ansible-playbook -i inventory.ini site.yml
```

## 3.2 Managed Node

A Managed Node is the machine that Ansible configures.

In a production environment, managed nodes may be remote Linux servers or Windows systems.

In this assignment, `localhost` is the Managed Node.

## 3.3 How does Ansible communicate?

For Linux managed servers, Ansible commonly uses SSH.

The general workflow is:

1. Ansible runs on the Control Node.
2. It reads the inventory.
3. It identifies the target machines.
4. It connects to remote Linux systems using SSH.
5. It executes the required tasks.
6. It collects the results.
7. It reports success, failure, and changes.

For Windows systems, Ansible commonly uses WinRM or other supported connection methods.

### What does agentless mean?

Agentless means that Ansible does not normally require a continuously running Ansible agent on every managed Linux server.

It uses existing connection mechanisms, such as SSH, to execute automation.

**Important:** Agentless does not mean that no software or access is required. The Control Node needs Ansible, and managed systems need appropriate connectivity, authentication, and execution dependencies.

---

# 4. Important Ansible Terminology

Before understanding the practical, it is important to know the core Ansible building blocks.

## 4.1 Inventory

An inventory contains the list of hosts that Ansible manages.

It can also organize hosts into groups and define connection variables.

Example:

```ini
[webservers]
server1 ansible_host=192.168.1.10
server2 ansible_host=192.168.1.11
```

Here:

- `webservers` is an inventory group.
- `server1` and `server2` are inventory hostnames.
- `ansible_host` specifies the address to connect to.

Our assignment uses a local inventory.

## 4.2 Playbook

A Playbook is a YAML file that defines the automation tasks Ansible should perform.

Example:

```yaml
---
- name: Configure web server
  hosts: webservers

  tasks:
    - name: Install Nginx
      ansible.builtin.package:
        name: nginx
        state: present
```

The playbook describes the desired configuration.

## 4.3 Play

A Play connects a set of hosts with the tasks that should be executed on them.

For example:

```yaml
- name: Configure application servers
  hosts: webservers
```

This play targets the `webservers` group.

## 4.4 Task

A Task is an individual operation inside a playbook.

Examples:

- Install a package.
- Create a directory.
- Copy a file.
- Start a service.
- Generate a configuration file.

## 4.5 Module

A Module is the component Ansible uses to perform an operation.

Some common modules:

| Module | Purpose |
|---|---|
| `ansible.builtin.ping` | Test Ansible connectivity |
| `ansible.builtin.file` | Manage files, directories and permissions |
| `ansible.builtin.copy` | Copy files |
| `ansible.builtin.template` | Generate files from Jinja2 templates |
| `ansible.builtin.package` | Manage packages |
| `ansible.builtin.service` | Manage services |
| `ansible.builtin.debug` | Display messages and variable values |
| `ansible.builtin.setup` | Gather system facts |

## 4.6 Variables

Variables allow us to reuse values instead of hardcoding them in multiple places.

Example:

```yaml
vars:
  app_name: winter-arc-api
  app_env: dev
  app_port: 8080
```

These variables can be referenced elsewhere:

```yaml
msg: "Application {{ app_name }} is running"
```

## 4.7 Facts

Facts are information automatically collected about a managed host.

Examples:

- Operating system.
- Operating system family.
- Hostname.
- IP addresses.
- Memory.
- CPU information.

## 4.8 Templates

Templates are files containing variables and expressions that Ansible processes to generate actual configuration files.

Ansible commonly uses the Jinja2 templating engine.

## 4.9 Handlers

Handlers are special tasks that run only when notified by another task.

They are commonly used for service reloads and restarts.

## 4.10 Roles

Roles organize automation into reusable structures.

They help divide large playbooks into logical components such as tasks, handlers, templates, files, and variables.

---

# 5. Understanding Idempotency

Idempotency was one of the most important concepts demonstrated in Day 72.

Idempotency means that executing the same automation repeatedly results in the same desired state without unnecessary changes.

Consider this example:

We want a directory named:

```text
/opt/myapp
```

The first execution creates the directory.

The second execution checks whether the directory already exists. If it exists with the required configuration, Ansible does not recreate it.

Therefore:

- First run: Changed.
- Second run: No change.
- Third run: No change.

This is idempotency.

## 5.1 Why is idempotency important?

It makes automation predictable and safe.

Without idempotency, repeatedly executing automation might:

- Create duplicate entries.
- Append the same configuration repeatedly.
- Restart services unnecessarily.
- Overwrite files unnecessarily.
- Cause inconsistent server configurations.

Ansible's state-aware modules help prevent these problems.

## 5.2 Why can shell scripts fail to be idempotent?

Consider:

```bash
echo "Application started" >> app.log
```

Every time this command runs, it appends another line.

If executed five times, the same message will appear five times.

This is not idempotent.

Ansible's file and template modules compare the current state with the requested state and avoid unnecessary modifications.

Shell and command tasks can be made idempotent using conditions and checks, but they are not automatically idempotent.

---

# 6. Day 72 Practical Lab

## Objective

Create a local Ansible configuration management project using:

- Inventory.
- Playbook.
- Variables.
- Facts.
- Jinja2 templates.
- Handlers.
- Idempotency verification.

The practical runs against localhost.

No AWS infrastructure or cloud charges are required.

## 6.1 Prerequisites

My environment uses a Linux terminal.

First, check whether Ansible is installed:

```bash
ansible --version
```

If it is not installed, install it on Ubuntu/Debian:

```bash
sudo apt update
sudo apt install ansible -y
```

Verify:

```bash
ansible --version
```

This confirms that Ansible is installed and available from the terminal.

## 6.2 Create the project directory

Navigate to the Week 10 directory:

```bash
cd ~/DevOps-Winter-Arc/Week10
```

Create the project directory and templates folder:

```bash
mkdir -p day72-ansible-basics/templates
```

Enter the project:

```bash
cd day72-ansible-basics
```

Check the current location:

```bash
pwd
```

Expected path:

```text
~/DevOps-Winter-Arc/Week10/day72-ansible-basics
```

## 6.3 Project directory structure

The assignment requires the following structure:

```text
day72-ansible-basics/
├── inventory.ini
├── site.yml
└── templates/
    └── app.conf.j2
```

Explanation:

| File/Directory | Purpose |
|---|---|
| `inventory.ini` | Defines the managed host |
| `site.yml` | Main Ansible playbook |
| `templates/` | Stores Jinja2 templates |
| `app.conf.j2` | Template for application configuration |

## 6.4 Create inventory.ini

Create the file:

```bash
nano inventory.ini
```

Add:

```ini
[local_servers]
localhost ansible_connection=local
```

Save and exit.

### Explanation

```ini
[local_servers]
```

Creates an inventory group named `local_servers`.

```ini
localhost
```

Identifies the local machine as the managed host.

```ini
ansible_connection=local
```

Tells Ansible to execute tasks locally instead of connecting through SSH.

This is important because the assignment does not require remote servers.

## 6.5 Create the Jinja2 template

Create the template:

```bash
nano templates/app.conf.j2
```

Add:

```jinja2
# Managed by Ansible — do not edit manually
app_name = {{ app_name }}
environment = {{ app_env }}
port = {{ app_port }}
host = {{ inventory_hostname }}
```

Save and exit.

### Explanation

This template contains four dynamic values.

| Template variable | Meaning |
|---|---|
| `{{ app_name }}` | Application name |
| `{{ app_env }}` | Application environment |
| `{{ app_port }}` | Application port |
| `{{ inventory_hostname }}` | Inventory hostname |

Ansible replaces these expressions with their actual values when rendering the template.

For example:

```text
app_name = winter-arc-api
environment = dev
port = 8080
host = localhost
```

The `.j2` extension indicates that this is a Jinja2 template.

## 6.6 Create site.yml

Create the playbook:

```bash
nano site.yml
```

Add the following complete configuration:

```yaml
---
- name: Configure local application workspace
  hosts: local_servers
  gather_facts: true

  vars:
    app_name: winter-arc-api
    app_env: dev
    app_port: 8080
    base_dir: "{{ playbook_dir }}/output"

  tasks:
    - name: Ensure application directories exist
      ansible.builtin.file:
        path: "{{ item }}"
        state: directory
        mode: "0755"
      loop:
        - "{{ base_dir }}/config"
        - "{{ base_dir }}/logs"

    - name: Render application config from Jinja2 template
      ansible.builtin.template:
        src: templates/app.conf.j2
        dest: "{{ base_dir }}/config/app.conf"
        mode: "0644"
      notify: Log config reload

  handlers:
    - name: Log config reload
      ansible.builtin.debug:
        msg: "Configuration changed — triggering service reload handler!"
```

Save and exit.

### Detailed explanation of site.yml

#### A. YAML document start

```yaml
---
```

Indicates the beginning of a YAML document.

#### B. Play name

```yaml
- name: Configure local application workspace
```

Defines a readable name for the play.

#### C. Target hosts

```yaml
hosts: local_servers
```

Tells Ansible to execute the play against the inventory group named `local_servers`.

#### D. Gather facts

```yaml
gather_facts: true
```

Instructs Ansible to collect system information about the managed host before executing tasks.

#### E. Variables

```yaml
vars:
  app_name: winter-arc-api
  app_env: dev
  app_port: 8080
  base_dir: "{{ playbook_dir }}/output"
```

Defines application configuration values.

`playbook_dir` is an Ansible-provided variable containing the directory where the playbook is located.

Therefore, `base_dir` points to the `output` directory inside this project.

#### F. Tasks

```yaml
tasks:
```

Begins the list of operations that Ansible must perform.

#### G. Create application directories

```yaml
- name: Ensure application directories exist
  ansible.builtin.file:
    path: "{{ item }}"
    state: directory
    mode: "0755"
  loop:
    - "{{ base_dir }}/config"
    - "{{ base_dir }}/logs"
```

This task uses the `file` module.

The `state: directory` setting tells Ansible that these paths should exist as directories.

The `mode: "0755"` setting controls permissions.

Permission meaning:

- Owner: Read, write, execute.
- Group: Read and execute.
- Others: Read and execute.

The `loop` runs the operation for two paths:

```text
output/config
output/logs
```

The `item` variable represents the current loop value.

#### H. Render the configuration file

```yaml
- name: Render application config from Jinja2 template
  ansible.builtin.template:
    src: templates/app.conf.j2
    dest: "{{ base_dir }}/config/app.conf"
    mode: "0644"
  notify: Log config reload
```

This task uses the `template` module.

`src` specifies the source Jinja2 template.

`dest` specifies where the generated configuration file should be stored.

`mode: "0644"` means:

- Owner: Read and write.
- Group: Read only.
- Others: Read only.

The `notify` statement tells Ansible to notify the handler when this template task reports a change.

#### I. Handler

```yaml
handlers:
  - name: Log config reload
    ansible.builtin.debug:
      msg: "Configuration changed — triggering service reload handler!"
```

Defines a handler named `Log config reload`.

It displays a message when notified.

**Important:** This assignment demonstrates handler behavior using the debug module. It does not actually reload or restart an application service.

---

# 7. Verify the Project Structure

Run:

```bash
tree
```

If `tree` is not installed:

```bash
sudo apt install tree -y
```

Expected:

```text
.
├── inventory.ini
├── site.yml
└── templates
    └── app.conf.j2
```

Inspect the files:

```bash
cat inventory.ini
cat site.yml
cat templates/app.conf.j2
```

This helps verify that the files were created correctly.

---

# 8. Test Ansible Connectivity with an Ad-Hoc Command

Ansible supports two major ways of executing automation:

1. Ad-hoc commands.
2. Playbooks.

Ad-hoc commands are useful for quick, one-time operations.

Playbooks are better for structured and repeatable automation.

The assignment asks us to test connectivity using:

```bash
ansible -i inventory.ini local_servers -m ping
```

### Understand the command

| Option | Meaning |
|---|---|
| `ansible` | Runs the Ansible ad-hoc command |
| `-i inventory.ini` | Specifies the inventory file |
| `local_servers` | Specifies the target group |
| `-m ping` | Executes the Ansible ping module |

Expected output:

```text
localhost | SUCCESS => {
    "changed": false,
    "ping": "pong"
}
```

### What does this mean?

- `SUCCESS`: Ansible successfully executed the module.
- `changed: false`: No system modification was necessary.
- `ping: pong`: The Ansible ping module worked.

**Note:** Ansible's ping module is not the same as the operating system's ICMP ping command. It tests Ansible's ability to execute a module on the target.

---

# 9. Dry Run with Check Mode and Diff

Before making actual changes, the assignment asks us to perform a dry run.

Execute:

```bash
ansible-playbook -i inventory.ini site.yml --check --diff
```

### What is Check Mode?

Check mode simulates changes instead of applying them.

It helps us understand what Ansible intends to modify before actually executing the playbook.

### What is Diff Mode?

Diff mode displays differences for supported file operations.

For example, when a configuration file needs to be created or modified, it can show the proposed content.

### Why use both?

They provide better visibility before making actual configuration changes.

This is useful in production environments where unexpected modifications can cause downtime.

**Important:** Check mode is a simulation. Some tasks and modules may not predict every real execution result accurately.

---

# 10. First Actual Playbook Execution

Now execute the playbook without check mode:

```bash
ansible-playbook -i inventory.ini site.yml
```

Ansible performs the following operations:

1. Connects to localhost using the local connection.
2. Collects host facts.
3. Creates `output/config`.
4. Creates `output/logs`.
5. Generates `output/config/app.conf`.
6. Notifies the handler because the template changed.
7. Executes the handler.

### Expected result

The assignment expects the first execution to report:

```text
PLAY RECAP
localhost : ok=3 changed=2 unreachable=0 failed=0 skipped=0
```

The handler message should appear:

```text
Configuration changed — triggering service reload handler!
```

### Why does changed equal 2?

The directory task has two loop iterations:

- One creates the configuration directory.
- One creates the logs directory.

The template task also creates a configuration file.

Depending on the Ansible version and output aggregation, the play recap counts successful task results, not simply the number of individual filesystem operations. In this assignment, the expected recap is `changed=2`, with the directory task and template task reporting changes at the task level.

The important functional checks are that both directories exist, the configuration file is generated, and the handler executes.

---

# 11. Verify the Generated Configuration

Inspect the generated file:

```bash
cat output/config/app.conf
```

Expected:

```text
# Managed by Ansible — do not edit manually
app_name = winter-arc-api
environment = dev
port = 8080
host = localhost
```

The template variables have been replaced with their actual values.

Check the directories:

```bash
ls -l output
ls -l output/config
ls -l output/logs
```

This verifies that Ansible created the required directory structure.

---

# 12. Second Playbook Execution — Prove Idempotency

Now execute exactly the same playbook again:

```bash
ansible-playbook -i inventory.ini site.yml
```

### Expected result

```text
PLAY RECAP
localhost : ok=3 changed=0 unreachable=0 failed=0 skipped=0
```

The handler should not execute.

### Why?

Because:

- The directories already exist.
- Their permissions already match the requested configuration.
- The generated configuration file already contains the correct content.
- The template task detects no change.

Therefore, Ansible does not need to modify anything.

This is the practical demonstration of idempotency.

### Comparison

| Execution | Expected changes | Handler |
|---|---:|---|
| First run | 2 | Executes |
| Second run | 0 | Skipped |

**Why is this important in DevOps?**

In production, automation may run regularly through CI/CD pipelines or scheduled jobs.

We do not want a configuration-management tool to restart applications or rewrite files unnecessarily every time it executes.

Idempotency makes repeated automation safer and more predictable.

---

# 13. Override Variables at Runtime

Now the assignment asks us to change the application environment and port without modifying the original playbook.

Execute:

```bash
ansible-playbook -i inventory.ini site.yml -e "app_env=staging app_port=9090"
```

### What is `-e`?

`-e` means extra variables.

It allows us to pass variables at runtime.

The command overrides:

```yaml
app_env: dev
app_port: 8080
```

with:

```text
app_env = staging
app_port = 9090
```

Runtime extra variables have higher precedence than ordinary play-level variables.

### Expected behavior

- Directory task: no changes.
- Template task: configuration changes.
- Handler: executes because the template changed.

Now inspect:

```bash
cat output/config/app.conf
```

Expected:

```text
# Managed by Ansible — do not edit manually
app_name = winter-arc-api
environment = staging
port = 9090
host = localhost
```

This proves that the Jinja2 template responds dynamically to variable changes.

### Why is this useful?

Imagine an application that must run in different environments:

| Environment | Port |
|---|---:|
| Development | 8080 |
| Staging | 9090 |
| Production | 443 |

Instead of creating separate configuration files for every environment, we can reuse one template and provide different variables.

This makes automation easier to maintain.

---

# 14. Ansible Facts — Inspect the Operating System

The assignment asks us to inspect the OS family using an ad-hoc command.

Execute:

```bash
ansible -i inventory.ini local_servers -m setup -a "filter=ansible_os_family"
```

### Explanation

`setup` is the Ansible module used to gather system facts.

The `-a` option passes arguments to the module.

The filter limits the output to the OS family fact.

Possible results include:

```json
{
    "ansible_facts": {
        "ansible_os_family": "Debian"
    }
}
```

The actual output depends on the operating system.

### Why are facts useful?

Facts allow playbooks to make decisions based on the target system.

For example:

- Install packages differently on Debian and Red Hat.
- Use OS-specific configuration paths.
- Configure services according to the operating system.
- Collect host information for automation reports.

The playbook uses:

```yaml
gather_facts: true
```

This automatically collects facts at the beginning of the play.

---

# 15. Understanding Handlers and Notify in Detail

Handlers are special tasks that run only when another task notifies them.

Example from the assignment:

```yaml
- name: Render application config from Jinja2 template
  ansible.builtin.template:
    src: templates/app.conf.j2
    dest: "{{ base_dir }}/config/app.conf"
    mode: "0644"
  notify: Log config reload
```

This task notifies the handler named:

```yaml
handlers:
  - name: Log config reload
    ansible.builtin.debug:
      msg: "Configuration changed — triggering service reload handler!"
```

### How does it work?

**First run:**

The template file is created, so the task reports a change and notifies the handler.

The handler executes.

**Second run:**

The template already matches the requested configuration, so the task reports no change.

The handler is not notified and does not execute.

**Runtime override:**

The environment and port values change, so Ansible generates different file content.

The handler is notified again.

### Real-world example

Suppose an application uses Nginx.

When the Nginx configuration changes, we might want to reload Nginx.

A handler could look like:

```yaml
handlers:
  - name: Reload nginx
    ansible.builtin.service:
      name: nginx
      state: reloaded
```

The configuration task can notify it:

```yaml
notify: Reload nginx
```

This avoids reloading Nginx when the configuration has not changed.

---

# 16. Understanding Ansible Vault

Configuration management often requires sensitive information.

Examples:

- Database passwords.
- API keys.
- Cloud credentials.
- Application secrets.
- Private information used by deployment automation.

Storing these values directly in plain-text files is risky.

Ansible Vault encrypts sensitive variables and files.

### Create an encrypted file

```bash
ansible-vault create secrets.yml
```

Ansible asks for a Vault password and opens an editor.

Example content:

```yaml
db_username: app_user
db_password: example-password
```

The saved file is encrypted.

### Edit an encrypted file

```bash
ansible-vault edit secrets.yml
```

### View an encrypted file

```bash
ansible-vault view secrets.yml
```

### Run a playbook with a Vault password prompt

```bash
ansible-playbook -i inventory.ini site.yml --ask-vault-pass
```

For CI/CD environments, the Vault password should be supplied through an appropriate secure secret-management mechanism.

Never commit plain-text passwords, private SSH keys, sudo passwords, or API tokens to Git.

**Note:** Ansible Vault is part of the Day 72 learning topics. Creating an encrypted file is not required by the assignment's core practical checklist.

---

# 17. Understanding Ansible Roles

As automation projects grow, keeping everything inside one large playbook becomes difficult.

Ansible Roles help organize automation into reusable components.

Example structure:

```text
ansible-project/
├── inventory.ini
├── site.yml
└── roles/
    └── webserver/
        ├── tasks/
        │   └── main.yml
        ├── handlers/
        │   └── main.yml
        ├── templates/
        ├── files/
        ├── defaults/
        └── vars/
```

### Important role directories

| Directory | Purpose |
|---|---|
| `tasks/` | Main automation tasks |
| `handlers/` | Handlers for changes |
| `templates/` | Jinja2 templates |
| `files/` | Static files |
| `defaults/` | Default variables with lower precedence |
| `vars/` | Role variables |

### Why use Roles?

- Reusability.
- Better organization.
- Easier maintenance.
- Separation of responsibilities.
- Sharing automation across projects.

Roles are especially useful in large production automation repositories.

They are a concept covered by the assignment, but creating a role is not required for this practical.

---

# 18. Common Ansible Commands Learned in Day 72

| Command | Purpose |
|---|---|
| `ansible --version` | Check Ansible installation |
| `ansible -i inventory.ini local_servers -m ping` | Test Ansible connectivity |
| `ansible-playbook -i inventory.ini site.yml` | Execute playbook |
| `ansible-playbook -i inventory.ini site.yml --check --diff` | Simulate changes and show supported diffs |
| `ansible-playbook -i inventory.ini site.yml -e "app_env=staging app_port=9090"` | Override variables |
| `ansible -i inventory.ini local_servers -m setup -a "filter=ansible_os_family"` | Inspect OS family |
| `ansible-vault create secrets.yml` | Create an encrypted file |
| `ansible-vault edit secrets.yml` | Edit an encrypted file |
| `ansible-vault view secrets.yml` | View an encrypted file |

---

# 19. Important Differences to Remember

## 19.1 Ansible Ad-Hoc Commands vs Playbooks

| Ad-hoc command | Playbook |
|---|---|
| Used for quick operations | Used for structured automation |
| Usually one command at a time | Contains multiple tasks |
| Useful for testing and administration | Useful for repeatable workflows |
| Executed with `ansible` | Executed with `ansible-playbook` |

## 19.2 Copy Module vs Template Module

**Copy module:**

Copies an existing static file from the control node to the managed node.

**Template module:**

Processes a Jinja2 template, substitutes variables, and generates the destination file.

## 19.3 Task vs Handler

**Task:** Executes as part of the regular task sequence.

**Handler:** Executes only when notified by a task that reports a change.

## 19.4 Inventory vs Playbook

**Inventory:** Defines which hosts Ansible manages.

**Playbook:** Defines what Ansible should do on those hosts.

## 19.5 Mutable vs Immutable Infrastructure

**Mutable infrastructure:**

Existing servers are modified over time.

For example, logging into a server and updating packages or application configuration.

**Immutable infrastructure:**

Instead of repeatedly changing running servers, new preconfigured machine images are built and deployed.

Packer is commonly used to build images for immutable infrastructure workflows.

---

# 20. Troubleshooting

## Problem 1: ansible: command not found

Cause: Ansible is not installed or is not available in the PATH.

Solution on Ubuntu/Debian:

```bash
sudo apt update
sudo apt install ansible -y
```

Verify:

```bash
ansible --version
```

## Problem 2: Inventory file not found

Cause: The command was executed from the wrong directory or the inventory filename is incorrect.

Solution:

```bash
pwd
ls -la
```

Make sure `inventory.ini` exists in the current project directory.

## Problem 3: YAML syntax error

Cause: Incorrect indentation or YAML formatting.

Solution:

```bash
cat site.yml
```

Check indentation carefully.

YAML relies on spaces and indentation. Avoid tabs.

You can also validate the playbook with:

```bash
ansible-playbook -i inventory.ini site.yml --syntax-check
```

## Problem 4: Template not found

Cause: The source template path is incorrect.

Expected path:

```text
templates/app.conf.j2
```

Verify:

```bash
ls -l templates/
```

## Problem 5: Handler does not execute

Possible reasons:

- The template file has not changed.
- The task did not notify the correct handler name.
- The handler name does not match the notification.

Check:

```yaml
notify: Log config reload
```

and:

```yaml
- name: Log config reload
```

The names must match exactly.

## Problem 6: Expected changed count differs

The changed count depends on the task results and actual starting state.

Check whether:

- The output directories already existed.
- The generated file already existed.
- The file content was already correct.
- The directory permissions already matched.

For the assignment, the expected demonstration is a first run with changes and a second run with zero changes. If your actual output differs, investigate the task-level results instead of forcing a particular count.

---

# 21. Day 72 Submission Checklist

The assignment requires the following items:

- [ ] Submit `inventory.ini`.
- [ ] Submit `site.yml`.
- [ ] Submit `templates/app.conf.j2`.
- [ ] Attach first playbook execution output showing the expected changes and handler execution.
- [ ] Attach second playbook execution output showing `changed=0` and handler skipped.
- [ ] Attach generated `output/config/app.conf` after overriding `app_env=staging`.
- [ ] Explain idempotency and why shell scripts may not be idempotent.
- [ ] Explain when Terraform, Ansible, and Packer are used together.

Recommended evidence screenshots:

1. Ansible version.
2. Project directory structure.
3. Successful Ansible ping.
4. Dry-run output.
5. First playbook execution.
6. Second playbook execution.
7. Staging configuration file.
8. Ansible OS family facts.

---

# 22. Interview Questions and Answers

### Q1. What is Ansible?

Ansible is an open-source automation and configuration management tool used to automate infrastructure configuration, application deployment, and repetitive administration tasks.

### Q2. Why is Ansible called agentless?

Because it generally does not require an Ansible agent installed on every managed Linux server. It commonly communicates over SSH.

### Q3. What is the difference between the Control Node and Managed Node?

The Control Node runs Ansible and executes playbooks. Managed Nodes are the machines Ansible configures.

### Q4. What is an Ansible Inventory?

An inventory contains the hosts and groups of hosts that Ansible manages.

### Q5. What is an Ansible Playbook?

A playbook is a YAML file containing automation instructions organized into plays and tasks.

### Q6. What is a Module in Ansible?

A module performs a particular operation, such as creating directories, installing packages, copying files, or managing services.

### Q7. What is Idempotency?

Idempotency means that repeated execution of automation results in the same desired state without unnecessary modifications.

### Q8. What is the difference between a Task and a Handler?

Tasks are part of the normal execution sequence. Handlers run only when notified by tasks that report changes.

### Q9. What is Jinja2?

Jinja2 is a templating engine used by Ansible to generate dynamic configuration files using variables and expressions.

### Q10. What is Ansible Facts?

Facts are automatically collected details about managed systems, including operating system, hostname, IP addresses, and hardware information.

### Q11. What does `gather_facts: true` do?

It instructs Ansible to collect system information from the managed host before running the playbook's tasks.

### Q12. What is the difference between `--check` and `--diff`?

`--check` simulates changes, while `--diff` displays the differences for supported operations.

### Q13. What is Ansible Vault?

Ansible Vault encrypts sensitive information so that passwords, tokens, and other secrets are not stored in plain text.

### Q14. What are Ansible Roles?

Roles are reusable directory structures that organize tasks, handlers, templates, files, and variables.

### Q15. How does Ansible differ from Puppet and Chef?

Ansible commonly uses an agentless architecture with SSH for Linux hosts. Puppet and Chef generally use agent-based architectures.

### Q16. What is the difference between Terraform and Ansible?

Terraform is primarily used to provision infrastructure, while Ansible is primarily used to configure existing infrastructure and deploy applications.

### Q17. What is Packer used for?

Packer builds machine images, such as AMIs and VM images, containing predefined software and configurations.

### Q18. Why should we use handlers?

Handlers help avoid unnecessary service reloads or restarts. They execute only when notified by a task that reports a change.

---

# 23. Cleanup

After collecting the required screenshots and evidence, remove the generated output directory.

Navigate to the project:

```bash
cd ~/DevOps-Winter-Arc/Week10/day72-ansible-basics
```

Remove generated output:

```bash
rm -rf output/
```

Verify:

```bash
ls -la
```

The original project files should remain:

```text
day72-ansible-basics/
├── inventory.ini
├── site.yml
└── templates/
    └── app.conf.j2
```

Only the generated output directory is removed.

No AWS or other cloud resources were created by this lab.

---

# 24. Final Learning Summary

Day 72 was my first practical introduction to Ansible and configuration management.

Through this assignment, I learned:

1. What Ansible is and why DevOps engineers use it.
2. The difference between configuration management and infrastructure provisioning.
3. How Ansible uses a Control Node and Managed Nodes.
4. How to create an inventory file.
5. How to write an Ansible playbook using YAML.
6. The difference between tasks and modules.
7. How to define and override variables.
8. How Ansible gathers system facts.
9. How Jinja2 templates generate dynamic configuration files.
10. How handlers and notifications work.
11. What idempotency means and why it matters.
12. How to test playbooks using check mode and diff mode.
13. How Ansible Vault protects sensitive information.
14. How Ansible Roles organize reusable automation.
15. How Terraform, Ansible, and Packer complement one another.

## Most Important Takeaway

Before this assignment, configuring servers could mean manually connecting to each machine and repeating the same commands.

With Ansible, we define the desired configuration once and automate its execution.

The biggest lesson from Day 72 is that good automation should not only work once; it should also be predictable, repeatable, and safe to execute multiple times.

**Automate once. Converge safely. Repeat without fear.**

---

**Reference:** DevOps Winter Arc — Day 72: Ansible & Configuration Management.  
**Lab environment:** Localhost using `ansible_connection=local`.  
**Cloud cost:** No AWS resources required.

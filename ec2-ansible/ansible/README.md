# Ansible

## Basics

### **Key Terms and Their Usage in Ansible**  

| **Term**            | **Description** | **Usage** |
| ------------------- | --------------- | --------- |
| **Inventory**       | List of target hosts | Defined in `inventory.ini` or dynamic inventory (`AWS, GCP, etc.`) |
| **Playbook**        | YAML file defining tasks | `ansible-playbook playbook.yaml` |
| **Role**            | Collection of tasks, templates, handlers, and defaults | Organized under `roles/` and used in playbooks |
| **Task**            | Individual unit of work | Defined inside a playbook (`- name: Install package`) |
| **Handler**         | Special task triggered by `notify` | `notify: restart service` in a playbook |
| **Variable**        | Stores dynamic values (`vars`, `vars_files`, `extra_vars`) | `{{ my_variable }}` in playbooks |
| **Facts**           | System information automatically gathered | `ansible all -m setup` |
| **Templates**       | Jinja2-based dynamic files | Stored in `templates/` and used with `template:` module |
| **Tag**             | Label tasks for selective execution | `ansible-playbook playbook.yaml --tags "install"` |
| **Become**          | Elevates privilege to `sudo` or another user | `become: yes` in playbooks |
| **Vault**           | Securely encrypt secrets (`passwords, keys`) | `ansible-vault encrypt secrets.yaml` |

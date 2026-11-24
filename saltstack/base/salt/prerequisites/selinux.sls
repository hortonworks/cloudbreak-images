install_selinux_module_dependecies:
  pkg.installed:
    - pkgs:
      - policycoreutils
      - selinux-policy-devel
      - policycoreutils-python-utils

selinux_permissive:
  selinux.mode:
    - name: permissive
    - require:
      - pkg: install_selinux_module_dependecies
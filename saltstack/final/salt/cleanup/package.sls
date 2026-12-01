dnf_cleanup_all:
  cmd.run:
    - name: dnf -y autoremove

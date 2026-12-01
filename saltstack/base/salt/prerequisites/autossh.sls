{% if pillar['OS'] == 'redhat10' %}
get_autossh:
  file.managed:
    - name: /tmp/autossh/autossh-1.4g.tgz
    - source: https://www.harding.motd.ca/autossh/autossh-1.4g.tgz
    - skip_verify: True
    - makedirs: True    

make_autossh:
  cmd.run:
    - name: tar -xf autossh-1.4g.tgz && cd autossh-1.4g && ./configure && make && make install
    - cwd: /tmp/autossh

check_autossh:
  cmd.run:
    - name: autossh -V

cleanup_autossh:
  file.absent:
    - name: /tmp/autossh
{% else %}
install_autossh:
  pkg.installed:
    - name: autossh
{% endif %}

{% set os = salt['environ.get']('OS') %}
{% set required_pg_versions = [] %}
{% if os in ['redhat8', 'redhat9'] %}
{% do required_pg_versions.append('14') %}
{% if os == 'redhat9' or grains['osrelease'] == '8.10' %}
{% do required_pg_versions.append('17') %}
{% endif %}
{% endif %}

# Cloudbreak relies on these binaries being present for embedded databases, see CB-36247
{% for version in required_pg_versions %}
check_postgresql{{ version }}_installed:
{% if salt['file.file_exists']('/usr/pgsql-' ~ version ~ '/bin/psql') %}
  test.succeed_without_changes:
    - name: "PostgreSQL {{ version }} is installed (/usr/pgsql-{{ version }}/bin/psql)"
{% else %}
  test.fail_without_changes:
    - name: "PostgreSQL {{ version }} is missing from the image (/usr/pgsql-{{ version }}/bin/psql not found)"
{% endif %}
{% endfor %}

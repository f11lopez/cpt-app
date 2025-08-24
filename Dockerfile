FROM mcr.microsoft.com/mssql/server:2022-latest

USER root

ENV ACCEPT_EULA=Y
ENV SA_PASSWORD=P@ssword
ENV DEBIAN_FRONTEND=noninteractive

# Secure GPG-based install of Microsoft SQL tools
# Only install mssql-tools
RUN apt-get update && \
    apt-get install -y curl gnupg2 software-properties-common apt-transport-https && \
    mkdir -p /etc/apt/keyrings && \
    curl -sSL https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor > /etc/apt/keyrings/microsoft.gpg && \
    chmod go+r /etc/apt/keyrings/microsoft.gpg && \
    echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/microsoft.gpg] https://packages.microsoft.com/ubuntu/20.04/prod focal main" > /etc/apt/sources.list.d/mssql-release.list && \
    apt-get update && \
    ACCEPT_EULA=Y apt-get install -y --no-install-recommends mssql-tools && \
    ln -s /opt/mssql-tools/bin/sqlcmd /usr/bin/sqlcmd && \
    apt-get clean && rm -rf /var/lib/apt/lists/*


ENV PATH="/opt/mssql-tools/bin:${PATH}"

COPY entrypoint.sh /usr/config/entrypoint.sh
COPY init-db.sql /usr/config/init-db.sql
RUN chmod +x /usr/config/entrypoint.sh

USER mssql

CMD ["/bin/bash", "/usr/config/entrypoint.sh"]

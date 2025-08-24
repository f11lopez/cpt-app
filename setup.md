### Setup instructions

## Assumptions
 - You have [Docker Desktop](https://www.docker.com/products/docker-desktop/) installed.

## Steps
 - Clone this repo.
 - Set the values in the [.evn file](./.env) to free ports if 5555 and 5556 aren't free.
 - Run `docker compose up -d`
 - Give it a few, it's slow...
 - Open browser at `localhost:{{CARE_PORT}}`
 - Using the database tool of your choice connect to:
 ```
 host: localhost
 port: {{SQLSERVER_PORT}}
 database: CPT
 username: SA
 password: P@ssword
 ```
 - if you need to reset the database to its original state you will need to destroy and recreate the sqlserver container
  - run `docker compose down sqlserver`
  - run `docker compose up -d sqlserver`
